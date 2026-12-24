(** My module/functor for making graphs here. Maps Vertex.t to a Map of
    Vertext.t & 'a (weight)*)
module MakeWeightedGraph (Vertex : Map.OrderedType) : sig
  module VertexMap : Map.S with type key = Vertex.t

  type 'a t = {
    adj : 'a VertexMap.t VertexMap.t;
    directed : bool;
  }
  (** Vertex is the polymorphic type passed in. i.e. [string], maps to map of
      Vertex.t and weight 'a*)

  val empty_graph : directed:bool -> 'a t
  val build_weighted_graph : (Vertex.t * Vertex.t * int) list -> int t
  val add_vertex : Vertex.t -> 'a t -> 'a t
  val add_edge : Vertex.t -> Vertex.t -> 'a -> 'a t -> 'a t
  val remove_edge : Vertex.t -> Vertex.t -> 'a t -> 'a t
  val is_empty : 'a t -> bool
  val contains : Vertex.t -> 'a t -> bool
  val has_edge : Vertex.t -> Vertex.t -> 'a t -> bool
  val weight : Vertex.t -> Vertex.t -> 'a t -> 'a
  val neighbors : Vertex.t -> 'a t -> Vertex.t list
  val verticies : 'a t -> Vertex.t list
  val length : 'a t -> int
end

module StringGrid : sig
  type t = int * int * char

  val compare : t -> t -> int
end

module GridWeightGraph : sig
  include module type of MakeWeightedGraph (StringGrid)

  val build_grid_graph : string -> int t * StringGrid.t list * StringGrid.t list
  val manhattan_dist : StringGrid.t -> StringGrid.t -> int
end
