package day06

import "core:container/queue"
import "core:fmt"
import "core:slice"
import "core:strconv"
import "core:strings"

INPUT :: #config(INPUT, "input.txt")

Graph :: distinct map[int][dynamic]int

add_edge :: proc(graph: ^Graph, a, b: int) {
	if a not_in graph { graph[a] = make([dynamic]int) }
	if b not_in graph { graph[b] = make([dynamic]int) }

	if !slice.contains(graph[a][:], b) {
		append(&graph[a], b)
		append(&graph[b], a)
	}
}

build_graph :: proc(lines: []string) -> Graph {
	graph := make(Graph)

	for line in lines {
		node, _, tail := strings.partition(line, "-")
		edges := strings.split(tail, ",")

		node_int, _ := strconv.parse_int(node)
		for edge in edges {
			edge_int, _ := strconv.parse_int(edge)

			add_edge(&graph, node_int, edge_int)
		}
	}

	return graph
}

get_min_dist_to_edge :: proc(graph: Graph, node: int) -> int {
	Val :: struct {
		node, dist: int,
	}
	q: queue.Queue(Val)
	queue.init(&q)

	visited := make(map[int]bool)

	queue.push_back(&q, {node, 0})

	for queue.len(q) > 0 {
		curr := queue.pop_front(&q)
		if len(graph[curr.node]) != 4 { return curr.dist + 1 }

		visited[curr.node] = true
		for edge in graph[curr.node] {
			if visited[edge] { continue }
			queue.push_back(&q, {edge, curr.dist + 1})
		}
	}

	return 0
}

part1 :: proc(lines: []string) -> int {
	graph := build_graph(lines)
	// fmt.printfln("%#v", graph)

	max_distance, max_node: int
	for node, edges in graph {
		if len(edges) != 4 { continue }

		dist_to_edge := get_min_dist_to_edge(graph, node)
		if dist_to_edge > max_distance {
			max_node = node
			max_distance = dist_to_edge
		}
	}

	return max_node
}

part2 :: proc(lines: []string) -> int {
	res := 0
	return res
}

main :: proc() {
	context.allocator = context.temp_allocator

	data := #load(INPUT)
	file := strings.trim_right_space(string(data))
	lines := strings.split_lines(file)

	fmt.println(lines)

	fmt.printfln("Part 1: %v", part1(lines))
	fmt.printfln("Part 2: %v", part2(lines))

	free_all(context.temp_allocator)
}
