open Printf
open Sol.Weighted_graph

module PQ2 = Pqueue.MakeMinPoly (struct
  (* priority * distance in queue * Vertex.t *)
  type 'a t = int * int * 'a

  let compare (p1, _, _) (p2, _, _) = Int.compare p1 p2
end)

(* a_star algo that returns the distance * stringgrid list of the path*)
let a_star (start : StringGrid.t) (goal : StringGrid.t)
    (heuristic : StringGrid.t -> StringGrid.t -> int)
    (graph : int GridWeightGraph.t) : int =
  let pq = PQ2.create () in
  PQ2.add pq (heuristic start goal, 0, start);

  let distances = Hashtbl.create (GridWeightGraph.length graph) in
  GridWeightGraph.VertexMap.iter
    (fun key _ -> Hashtbl.add distances key max_int)
    graph.adj;
  Hashtbl.replace distances start 0;
  let predecessors = Hashtbl.create (GridWeightGraph.length graph) in
  let rec rebuild_path pre (predcrs : ('a, 'b) Hashtbl.t)
      (path : StringGrid.t list) =
    if pre = start then
      [ start ]
    else
      let u = Hashtbl.find predcrs pre in
      pre :: rebuild_path u predcrs path
  in

  let rec bfs_loop () =
    match PQ2.pop_min pq with
    (* hack for inf *)
    | None -> (max_int, [])
    | Some (_, dist, u) when u = goal ->
        let path = [] in
        let path = rebuild_path u predecessors path in
        (dist, List.rev path)
    | Some (_, dist, u) when u <> goal ->
        if dist > Hashtbl.find distances u then
          bfs_loop ()
        else (
          List.iter
            (fun v ->
              let new_dist = dist + GridWeightGraph.weight u v graph in
              if new_dist < Hashtbl.find distances v then (
                Hashtbl.replace distances v new_dist;
                Hashtbl.add predecessors v u;
                PQ2.add pq (new_dist + heuristic v goal, new_dist, v)))
            (GridWeightGraph.neighbors u graph);
          bfs_loop ())
    | Some _ -> (max_int, [])
  in
  let path_res = bfs_loop () in
  (fun (dist, _) -> dist) path_res

let rec instruction_runs (start_list : StringGrid.t list)
    (target_list : StringGrid.t list) (graph : int GridWeightGraph.t) : int list
    =
  match (start_list, target_list) with
  | start_h :: s_t, target_h :: t_t ->
      a_star start_h target_h GridWeightGraph.manhattan_dist graph
      :: instruction_runs s_t t_t graph
  | _ -> []

let parse_strings (input : string) : string list =
  Str.split (Str.regexp "\n\n") input

let () =
  Printf.printf "*****Day10*****\n\r";
  let file_in =
    if Array.length Sys.argv >= 2 then
      Sys.argv.(1)
    else
      "sample.txt"
  in
  let contents =
    Stdlib.In_channel.with_open_bin file_in Stdlib.In_channel.input_all
  in
  let grid_list = parse_strings contents in

  let res =
    List.fold_left
      (fun acc grid ->
        let graph, start, target = GridWeightGraph.build_grid_graph grid in
        let grid_res = instruction_runs start target graph in
        let grid_sum = List.fold_left (fun acc x -> x + acc) 0 grid_res in
        printf "Grid sum: %d\n" grid_sum;
        acc * grid_sum)
      1 grid_list
  in
  printf "res? %d" res;

  printf "\n"
