#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

int main(int argc, char *argv[]) {
  if (argc < 2) {
    fprintf(stderr, "ERROR, must pass input\nusage: sol <input>.txt\n");
    return EXIT_FAILURE;
  }
  printf("Loading... %s\n", argv[1]);

  FILE *fd = fopen(argv[1], "r");
  if (!fd) {
    fprintf(stderr, "ERROR READING IN FILE %s", argv[1]);
    return EXIT_FAILURE;
  }

  fseek(fd, 0, SEEK_END);
  uint64_t file_size = ftell(fd);
  rewind(fd);

  // fread

  printf("hello day 5\n");
  return 0;
}
