module MakeWeightedGraph (Vertex : Map.OrderedType) = struct
  module VertexMap = Map.Make (Vertex)

  type 'a t = {
    adj : 'a VertexMap.t VertexMap.t;
    directed : bool;
  }

  let empty_graph ~directed = { adj = VertexMap.empty; directed }
  let is_empty (graph : 'a t) = VertexMap.is_empty graph.adj

  let add_vertex (vert : Vertex.t) (graph : 'a t) : 'a t =
    match VertexMap.find_opt vert graph.adj with
    | Some _ -> graph
    | None ->
        {
          adj = VertexMap.add vert VertexMap.empty graph.adj;
          directed = graph.directed;
        }

  let add_edge (u : Vertex.t) (v : Vertex.t) (weight : 'a) (graph : 'a t) : 'a t
      =
    let new_g = add_vertex v (add_vertex u graph) in
    (* Building a new set for u with neighbor v and vice versa if not directed *)
    let final_g =
      {
        adj =
          VertexMap.add u
            (VertexMap.add v weight (VertexMap.find u new_g.adj))
            new_g.adj;
        directed = graph.directed;
      }
    in
    if not graph.directed then
      {
        adj =
          VertexMap.add v
            (VertexMap.add u weight (VertexMap.find v final_g.adj))
            final_g.adj;
        directed = graph.directed;
      }
    else
      final_g

  let remove_edge (u : Vertex.t) (v : Vertex.t) (graph : 'a t) : 'a t =
    let map_to_rem = VertexMap.find u graph.adj in
    let new_g =
      {
        adj = VertexMap.add u (VertexMap.remove v map_to_rem) graph.adj;
        directed = graph.directed;
      }
    in
    if not graph.directed then
      let second_map_rem = VertexMap.find v new_g.adj in
      {
        adj = VertexMap.add v (VertexMap.remove u second_map_rem) new_g.adj;
        directed = graph.directed;
      }
    else
      new_g

  let has_edge (u : Vertex.t) (v : Vertex.t) (graph : 'a t) : bool =
    VertexMap.mem u graph.adj && VertexMap.mem v (VertexMap.find u graph.adj)

  (* Return the weight of the edge from u to v *)
  let weight (u : Vertex.t) (v : Vertex.t) (graph : 'a t) : 'a =
    VertexMap.find v (VertexMap.find u graph.adj)

  let neighbors (vertex : Vertex.t) (graph : 'a t) : Vertex.t list =
    VertexMap.fold
      (fun key _ acc -> key :: acc)
      (VertexMap.find vertex graph.adj)
      []

  let verticies (graph : 'a t) : Vertex.t list =
    let map_list = VertexMap.bindings graph.adj in
    (* then just getting the keys *)
    List.map (fun (vert, _) -> vert) map_list

  let contains (vert : Vertex.t) (graph : 'a t) : bool =
    VertexMap.mem vert graph.adj

  let length (graph : 'a t) : int = VertexMap.cardinal graph.adj

  let build_weighted_graph (edges : (Vertex.t * Vertex.t * int) list) : int t =
    let new_g = empty_graph ~directed:false in
    List.fold_left (fun acc (u, v, wt) -> add_edge u v wt acc) new_g edges
end

(* graph mod we will use*)
module StringGrid = struct
  type t = int * int * char

  let compare (r1, c1, _) (r2, c2, _) =
    match Int.compare r1 r2 with
    (* then compare cols*)
    | 0 -> Int.compare c1 c2
    | bad -> bad
end

module GridWeightGraph = struct
  include MakeWeightedGraph (StringGrid)

  (* returns the target as well for AoC*)
  let build_grid_graph (input : string) :
      int t * StringGrid.t list * StringGrid.t list =
    let start_list = ref [] in
    let target_list = ref [] in
    let grid =
      input |> String.trim |> String.split_on_char '\n' |> Array.of_list
    in
    let m = Array.length grid in
    let n = String.length grid.(0) in
    let graph_edges = ref [] in
    let vertex r c = (r, c, grid.(r).[c]) in
    for r = 0 to m - 1 do
      for c = 0 to n - 1 do
        (match grid.(r).[c] with
        | '@' -> start_list := (r, c, '@') :: !start_list
        | 'S' -> target_list := (r, c, 'S') :: !target_list
        | _ -> ());

        let curr = vertex r c in
        (* Basically going from the start out up and right will make every connection *)
        if r + 1 < m && grid.(r + 1).[c] <> '#' then
          graph_edges := (curr, vertex (r + 1) c, 1) :: !graph_edges;
        if c + 1 < n && grid.(r).[c + 1] <> '#' then
          graph_edges := (curr, vertex r (c + 1), 1) :: !graph_edges
      done
    done;
    (build_weighted_graph !graph_edges, !start_list, !target_list)

  let manhattan_dist (r1, c1, _) (r2, c2, _) = abs (r1 - r2) + abs (c1 - c2)
end
