#include <cstddef>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <fstream>
#include <iostream>
#include <string>
#include <tuple>
#include <unordered_map>
#include <vector>

const char PATTERN[] = "roygbv";

typedef struct {
  std::unordered_map<char, std::unordered_map<char, int>> adj;
} graph_t;

void add_vertex(graph_t *graph, char vertex) {
  // vertex is already added
  if (graph->adj.find(vertex) != graph->adj.end()) {
    return;
  } else {
    graph->adj.insert({vertex, {}});
  }
}

void add_edge(graph_t *graph, char u, char v, int weight) {
  add_vertex(graph, u);
  add_vertex(graph, v);
  graph->adj[u][v] = weight;
}

int weight(graph_t *graph, char u, char v) { return graph->adj[u][v]; }

std::vector<char> neighbors(graph_t *graph, char vertex) {
  std::vector<char> n_vec;
  for (const auto &[key, val] : graph->adj[vertex]) {
    n_vec.push_back(key);
  }
  return n_vec;
}

int build_graph(graph_t *graph,
                const std::vector<std::tuple<char, char, int>> edges) {
  if (graph == NULL) {
    return EXIT_FAILURE;
  }

  for (const auto &[u, v, weight] : edges) {
    add_edge(graph, u, v, weight);
  }
  return EXIT_SUCCESS;
}

// building out the distances with a vec of tuples
std::vector<std::tuple<char, char, int>> build_tuples(const char pattern[]) {
  int distance = 0;
  std::vector<std::tuple<char, char, int>> tuples;
  int n = std::strlen(pattern);
  for (int i = 0; i < n; i++) {
    for (int j = 0; j < n; j++) {
      // wrap around to next
      if (i > j) {
        distance = n + j - i;
      } else {
        distance = j - i;
      }
      if (distance == 0) {
        distance += 6;
      }
      tuples.emplace_back(pattern[i], pattern[j], distance);
    }
  }
  return tuples;
}

int rearrange_string(graph_t *graph, std::string line, std::string *new_line) {
  int comp_max = 0;
  int curr_weight = 0;
  int best_w_idx = 0;
  char current;
  while (!line.empty()) {
    current = new_line->empty() ? 'r' : new_line->back();
    comp_max = 0;
    for (size_t i = 0; i < line.size(); i++) {
      curr_weight = weight(graph, current, line[i]);
      if (curr_weight > comp_max) {
        best_w_idx = i;
        comp_max = curr_weight;
      }
      if (comp_max == 6) {
        break;
      }
    }
    // updating the string vecs
    new_line->push_back(line[best_w_idx]);
    line.erase(best_w_idx, 1);
  }
  return EXIT_SUCCESS;
}

int main(int argc, char *argv[]) {
  if (argc < 2) {
    std::cout << "ERROR! You need to pass in a .txt file\n";
    return EXIT_FAILURE;
  }

  std::ifstream file(argv[1]);
  if (!file.is_open()) {
    return EXIT_FAILURE;
  }

  std::cout << "Success reading in: " << argv[1] << "\n";
  std::vector<std::tuple<char, char, int>> tuples = build_tuples(PATTERN);

  graph_t graph{};
  if (build_graph(&graph, tuples) != EXIT_SUCCESS) {
    return EXIT_FAILURE;
  }

  std::string line;
  std::string new_line;
  if (std::getline(file, line)) {
    rearrange_string(&graph, line, &new_line);
  }

  int acc = 0;
  // ensuring we don't go oob
  for (size_t i = 0; i + 1 < new_line.size(); i++) {
    // need to add jumping to first pos
    if (i == 0) {
      acc += weight(&graph, 'r', new_line[i]);
    }
    acc += weight(&graph, new_line[i], new_line[i + 1]);
  }

  std::cout << "Res: " << acc << "\n";
  return 0;
}
