#include <cstddef>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <tuple>
#include <unordered_map>
#include <vector>

#include "graph.hpp"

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
