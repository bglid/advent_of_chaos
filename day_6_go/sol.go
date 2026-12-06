package main

import (
	"bufio"
	"fmt"
	"log"
	"os"
	"slices"
	"strconv"
	"strings"
)

type Coord struct {
	x int
	y int
}

// graph! Imp notes for me :0
// graph struct
type Graph struct {
	adj      map[int][]int
	directed bool
}

func NewGraph(directed bool) *Graph {
	return &Graph{
		adj:      make(map[int][]int),
		directed: directed,
	}
}

// add vertex
func (g *Graph) AddVertex(v int) {
	if _, present := g.adj[v]; !present {
		g.adj[v] = []int{}
	}
}

// add edge
func (g *Graph) AddEdge(u, v int) {
	g.AddVertex(u)
	g.AddVertex(v)

	// check for existing edge
	if slices.Contains(g.adj[u], v) {
		return
	}

	// actually adding edges
	g.adj[u] = append(g.adj[u], v)

	if !g.directed && u != v {
		g.adj[v] = append(g.adj[v], u)
	}
}

// neighbors
func (g *Graph) Neighbors(v int) []int {
	return g.adj[v]
}

// contains
func (g *Graph) Contains(v int) bool {
	_, present := g.adj[v]
	return present
}

// len
func (g *Graph) Length() int {
	return len(g.adj)
}

// degree
func (g *Graph) VertsByDegree(degree int) []int {
	verts := []int{}
	for v, neighbors := range g.adj {
		if len(neighbors) == degree {
			verts = append(verts, v)
		}
	}
	return verts
}

// set data struct! :0 (thanks reddit)
type set[T comparable] map[T]struct{}

func (s set[T]) add(t T) {
	s[t] = struct{}{}
}

func (s set[T]) has(t T) bool {
	_, present := s[t]
	return present
}

// queue data struct too
type Queue []int

func (q *Queue) Enqueue(v int) {
	*q = append(*q, v)
}

func (q *Queue) Dequeue() (int, bool) {
	if len(*q) == 0 {
		return 0, false
	}
	v := (*q)[0]
	*q = (*q)[1:]
	return v, true
}

// BFS
func (g *Graph) BFS(start int) []int {
	// What! Go doesn't have a Set?
	visited := set[int]{}
	// order := []int{} // not doing normal bfs
	// nor a queue... hmmmmmm
	queue := Queue{start}
	widest := []int{}
	layer_count := 0
	visited.add(start)

	for len(queue) > 0 {
		// checking for layer width
		if layer_count == 0 {
			layer_count = len(queue)
			if layer_count > len(widest) {
				widest = slices.Clone(queue)
			}

		}
		vertex, something := queue.Dequeue()
		if something == false {
			break
		}
		layer_count--
		// order = append(order, vertex)

		for _, neighbor := range g.Neighbors(vertex) {
			if !visited.has(neighbor) {
				visited.add(neighbor)
				queue.Enqueue(neighbor)
			}
		}
	}
	return widest
}

func (g *Graph) BFSDistance(start int) map[int]int {
	visited := set[int]{}
	queue := Queue{start}
	visited.add(start)
	distances := map[int]int{start: 0}

	for len(queue) > 0 {
		vertex, something := queue.Dequeue()
		if something == false {
			break
		}
		// order = append(order, vertex)

		for _, neighbor := range g.Neighbors(vertex) {
			if !visited.has(neighbor) {
				visited.add(neighbor)
				queue.Enqueue(neighbor)
				// updating the distance from our starting vert
				distances[neighbor] = distances[vertex] + 1
			}
		}
	}
	return distances
}

// im dying
func Reorient(coord Coord, orientation_opt int) Coord {
	coord_opts := [8]Coord{
		{coord.x, coord.y},
		{-coord.x, coord.y},
		{coord.x, -coord.y},
		{-coord.x, -coord.y},
		{coord.y, coord.x},
		{-coord.y, coord.x},
		{coord.y, -coord.x},
		{-coord.y, -coord.x},
	}
	return coord_opts[orientation_opt]
}

func main() {
	if len(os.Args) < 3 {
		log.Fatal("Usage: go run sol.go <file>.txt <id to find>")
	}
	filepath := os.Args[1]
	id_arg, err := strconv.Atoi(os.Args[2])
	if err != nil {
		log.Fatal("Error reading in the file")
	}

	graph := NewGraph(false)

	data, err := os.Open(filepath)
	if err != nil {
		log.Fatal("Error reading in the file")
	}
	defer data.Close()

	reader := bufio.NewScanner(data)
	idx := 0
	for reader.Scan() {
		idx = idx + 1
		v_str, remainder, _ := strings.Cut(reader.Text(), "-")
		edges_str := strings.Split(remainder, ",")

		// converting to an int
		v, err := strconv.Atoi(v_str)
		if err != nil {
			fmt.Fprintf(os.Stderr, "ERROR  converting to an int")
			panic(err)
		}

		// converting inputs to ints
		for _, s := range edges_str {
			edge, err := strconv.Atoi(s)
			if err != nil {
				fmt.Fprintf(os.Stderr, "ERROR  converting to an int")
				panic(err)
			}
			// adding the edges from v to the edge
			graph.AddEdge(v, edge)
		}

	}

	if err := reader.Err(); err != nil {
		log.Fatal(err)
	}

	corners := graph.VertsByDegree(2)
	if len(corners) < 4 {
		log.Fatal("need four corners")
	}

	// part 1
	order_res1 := graph.BFS(corners[0])
	order_res2 := graph.BFS(corners[1])
	order_res3 := graph.BFS(corners[2])
	order_res4 := graph.BFS(corners[3])

	for _, v := range order_res1 {
		if slices.Contains(order_res2, v) &&
			slices.Contains(order_res3, v) &&
			slices.Contains(order_res4, v) {
			fmt.Printf("Pt.1: Overlap: %d\n", v)
		}
	}

	// part2
	distances1 := graph.BFSDistance(corners[0])
	// grabbing adjacent corner
	adj_corner := corners[1]
	for _, corner := range corners[1:] {
		if distances1[corner] < distances1[adj_corner] {
			adj_corner = corner
		}
	}

	distances2 := graph.BFSDistance(adj_corner)
	width := distances1[adj_corner]

	coords := map[int]Coord{}
	for v := range graph.adj {
		x := (distances1[v] - distances2[v] + width) / 2
		y := distances1[v] - x

		coords[v] = Coord{x: x, y: y}
	}

	id_1 := Coord{x: 47, y: 30}
	id_2 := Coord{x: 29, y: 59}
	id_3 := Coord{x: 56, y: 35}
	// reorienting these coords before I go insane
	for i := range 8 {
		point1 := Reorient(coords[1], i)
		point2 := Reorient(coords[2], i)
		point3 := Reorient(coords[3], i)

		// new dist to update other points to check
		dx := id_1.x - point1.x
		dy := id_1.y - point1.y

		point2.x += dx
		point2.y += dy

		point3.x += dx
		point3.y += dy

		if point2 == id_2 && point3 == id_3 {
			fmt.Printf("------\nHooray!\nId 2 coords: %v\nId 3 coords: %v\n", point2, point3)
			pointx := Reorient(coords[id_arg], i)
			id_x := Coord{x: pointx.x + dx, y: pointx.y + dy}
			fmt.Printf("------\nHooray!\nId %d coords: %v\n-----", id_arg, id_x)
		}
	}
}
