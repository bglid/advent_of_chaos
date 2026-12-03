#pragma once

#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <tuple>
#include <unordered_map>
#include <vector>

typedef struct {
  std::unordered_map<char, std::unordered_map<char, int>> adj;
} graph_t;

void add_vertex(graph_t *graph, char vertex);

void add_edge(graph_t *graph, char u, char v, int weight);

int weight(graph_t *graph, char u, char v);

std::vector<char> neighbors(graph_t *graph, char vertex);

int build_graph(graph_t *graph,
                const std::vector<std::tuple<char, char, int>> edges);
