#include <inttypes.h>
#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/types.h>

#define COMMAND_SIZE_LIMIT 12
#define INPUT_CAP 512
#define RES_CAP 10000
#define ARENA_CAP RES_CAP

// enum like variants
typedef enum {
  APPEND,
  MULTIPLY,
  DIVIDE,
  REPLACE,
  OCT,
  BKSP,
  ERROR,
} type_t;

// slice type for input
typedef struct {
  const char *data;
  size_t len;
} slice_t;

typedef struct {
  type_t type;
  uint64_t arg1;
  uint64_t arg2;
} command_t;

typedef struct {
  uint64_t res;
} state_t;

typedef struct {
  state_t state;
  size_t depth;
} node_t;

// memory arena struct for the node type
typedef struct {
  node_t nodes[ARENA_CAP]; // arena cap of how many nodes
  size_t offset;
} arena_t;

slice_t lex_slice(const char *data, size_t start, size_t end) {
  // offsetting by data start
  slice_t slice = {.data = data + start, .len = (end - start)};
  return slice;
}

// basically a big f'n if with C, can't do cool pattern matching
command_t parse_token(const slice_t *slice) {
  command_t res = {.type = ERROR};

  char buf[INPUT_CAP];
  if (slice->len >= sizeof(buf)) {
    return res;
  }
  memcpy(buf, slice->data, slice->len);
  buf[slice->len] = '\0';

  // mult
  if (buf[0] == '*') {
    res.type = MULTIPLY;
    res.arg1 = strtoull(buf + 1, NULL, 10);
  }
  // div
  else if (buf[0] == '/') {
    res.type = DIVIDE;
    res.arg1 = strtoull(buf + 1, NULL, 10);
  }
  // only oct
  else if (strcmp(buf, "oct") == 0) {
    res.type = OCT;
  }
  // bksp or replace
  else if (strcmp(buf, "bksp") == 0) {
    res.type = BKSP;
  } else if (slice->len == 4 && buf[1] == '-' && buf[2] == '>') {
    // replace
    res.type = REPLACE;
    res.arg1 = (uint64_t)(slice->data[0] - '0');
    res.arg2 = (uint64_t)(slice->data[3] - '0');
  } else {
    // return APPEND;
    res.type = APPEND;
    res.arg1 = strtoull(buf, NULL, 10);
  }
  return res;
}

state_t apply_command(state_t prev_state, const command_t *command) {
  state_t new_state = prev_state;
  switch (command->type) {
  case (APPEND): {
    uint64_t scale = 10;
    for (size_t n = command->arg1; n >= 10; n /= 10) {
      scale *= 10;
    }
    uint64_t maybe_new = prev_state.res * scale + command->arg1;
    new_state.res = (maybe_new < RES_CAP) ? maybe_new : new_state.res;
  } break;
  case (MULTIPLY): {
    uint64_t maybe_new = prev_state.res * command->arg1;
    new_state.res = (maybe_new < RES_CAP) ? maybe_new : new_state.res;
  } break;
  case (DIVIDE): {
    uint64_t maybe_new = prev_state.res / command->arg1;
    new_state.res = (maybe_new < RES_CAP) ? maybe_new : new_state.res;
  } break;
  case (OCT): {
    char buffer[64];
    snprintf(buffer, sizeof(buffer), "%" PRIo64, prev_state.res);
    uint64_t maybe_new = strtoull(buffer, NULL, 10);
    new_state.res = (maybe_new < RES_CAP) ? maybe_new : new_state.res;
  } break;
  case (BKSP):
    new_state.res = (prev_state.res / 10);
    break;
  case (REPLACE): {
    uint64_t new_num = 0;
    uint64_t multiplier = 1;
    // do while to handle the case where we get a 0->...
    do {
      uint64_t digit = prev_state.res % 10;
      if (digit == command->arg1) {
        digit = command->arg2;
      }
      new_num += digit * multiplier;
      multiplier *= 10;
      prev_state.res /= 10;
    } while (prev_state.res > 0);

    new_state.res = new_num;
  } break;
  case (ERROR):
    break;
  }
  return new_state;
}

node_t *arena_allocate_node(arena_t *arena) {
  if (arena->offset >= ARENA_CAP) {
    fprintf(stderr, "ERROR OUT OF MEMORY AH\n");
    return NULL;
  }

  node_t *node = &arena->nodes[arena->offset++];
  *node = (node_t){0};
  return node;
}

void dfs(const command_t *commands, size_t count, node_t *prev_node,
         arena_t *arena, bool *visited) {
  state_t state = {0};

  for (size_t i = 0; i < count; i++) {
    state = apply_command(prev_node->state, &commands[i]);
    if (visited[state.res]) {
      continue;
    }

    // insert_unique(res_set, state.res);
    visited[state.res] = true;
    node_t *new_node = arena_allocate_node(arena);
    if (new_node == NULL) {
      fprintf(stderr, "Out of MEMORY AH");
      return;
    }
    new_node->state = state;
    new_node->depth = prev_node->depth + 1;
    dfs(commands, count, new_node, arena, visited);
  }
}

// -----------------
int main(int argc, char *argv[]) {
  if (argc < 2) {
    fprintf(stderr, "ERROR, must pass input\nusage: sol <input>.txt\n");
    return EXIT_FAILURE;
  }
  printf("Loading... %s\n", argv[1]);
  // allocating arena
  static arena_t arena = {0};
  static bool visited[RES_CAP] = {0};

  FILE *fd = fopen(argv[1], "r");
  if (!fd) {
    fprintf(stderr, "ERROR READING IN FILE %s", argv[1]);
    return EXIT_FAILURE;
  }

  // fread
  static char input_array[INPUT_CAP];
  size_t read_res = fread(input_array, 1, sizeof(input_array) - 1, fd);

  if (ferror(fd) || !feof(fd)) {
    fclose(fd);
    return EXIT_FAILURE;
  }
  input_array[read_res] = '\0';

  size_t start = 0;
  size_t end = 1;
  command_t command_buf[COMMAND_SIZE_LIMIT];
  size_t command_pointer = 0;

  for (size_t i = 0; i < sizeof(input_array); i++) {
    if (input_array[i] == '[') {
      start = i + 1;
    }
    // triggering a slice
    if (input_array[i] == ']') {
      end = i;
      slice_t slice = lex_slice(input_array, start, end);
      command_buf[command_pointer] = parse_token(&slice);
      command_pointer++;
    }
    if (input_array[i] == '\0') {
      break;
    }
  }

  node_t *node = arena_allocate_node(&arena);
  if (node == NULL) {
    fprintf(stderr, "help me, out of mem");
    return EXIT_FAILURE;
  }
  node->state.res = 0;
  node->depth = 0;
  visited[0] = true;
  dfs(command_buf, command_pointer, node, &arena, visited);

  uint64_t final_res = 0;
  for (size_t i = 0; i < RES_CAP; i++) {
    if (visited[i] == true) {
      final_res += i;
    }
  }

  printf("-----\nFinal res: %" PRIu64 "\n", final_res);
  fclose(fd);
  return EXIT_SUCCESS;
}
