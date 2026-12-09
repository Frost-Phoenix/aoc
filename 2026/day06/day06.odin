package day06

import "core:container/queue"
import "core:fmt"
import "core:math"
import "core:slice"
import "core:strconv"
import "core:strings"

INPUT :: #config(INPUT, "input.txt")

Graph :: distinct map[int][dynamic]int
Pos   :: struct {
	row, col: int,
}

add_edge :: proc(graph: ^Graph, a, b: int) {
	if a not_in graph {
		graph[a] = make([dynamic]int)
		reserve(&graph[a], 4)
	}
	if b not_in graph {
		graph[b] = make([dynamic]int)
		reserve(&graph[b], 4)
	}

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

print_grid :: proc(grid: [][]int) {
	fmt.printfln("---------")
	for row in grid {
		fmt.println(row)
	}
}

get_node :: proc(grid: [][]int, graph: Graph, pos: Pos) -> int {
	if pos.row == 0 || pos.col == 0 {
		offsets_top := [?]Pos{{0, -1}, {0, -2}, {1, -1}}
		offsets_side := [?]Pos{{-1, 0}, {-2, 0}, {-1, 1}}
		offsets := offsets_top if pos.row == 0 else offsets_side

		parrent := grid[pos.row + offsets[0].row][pos.col + offsets[0].col]
		unavaliable1 := grid[pos.row + offsets[1].row][pos.col + offsets[1].col]
		unavaliable2 := grid[pos.row + offsets[2].row][pos.col + offsets[2].col]

		for edge in graph[parrent] {
			if edge != unavaliable1 && edge != unavaliable2 {
				return edge
			}
		}

		panic("should not be reachable")
	}

	parrent_a := grid[pos.row - 1][pos.col]
	parrent_b := grid[pos.row][pos.col - 1]
	unavaliable := grid[pos.row - 1][pos.col - 1]

	for a in graph[parrent_a] {
		for b in graph[parrent_b] {
			if a == b && a != unavaliable {
				return a
			}
		}
	}

	panic("should not be reachable")
}

fill_diagonal :: proc(grid: [][]int, graph: Graph, start_pos: Pos) {  }

part2 :: proc(lines: []string) -> int {
	graph := build_graph(lines)

	// get grid dimmentions
	nb_nodes := len(graph)
	grid_size := int(math.sqrt(f64(nb_nodes)))

	fmt.println("number of nodes: ", nb_nodes)
	fmt.println("grid size: ", grid_size)

	// make the grid
	grid := make([][]int, grid_size)
	for _, i in grid {
		grid[i] = make([]int, grid_size)
	}

	// find a corner
	for node, edges in graph {
		if len(edges) != 2 { continue }

		fmt.printfln("corner: %v, edges: %v", node, edges)

		grid[0][0] = node
		grid[0][1] = edges[0]
		grid[1][0] = edges[1]

		print_grid(grid)

		break
	}

	// fill the grid one diagonal at a time
	grid[1][1] = get_node(grid, graph, {1, 1})
	grid[0][2] = get_node(grid, graph, {0, 2})
	grid[2][0] = get_node(grid, graph, {2, 0})
	grid[1][2] = get_node(grid, graph, {1, 2})
	grid[2][1] = get_node(grid, graph, {2, 1})
	grid[2][2] = get_node(grid, graph, {2, 2})
	print_grid(grid)

	res := 0
	return res
}

main :: proc() {
	context.allocator = context.temp_allocator

	data := #load(INPUT)
	file := strings.trim_right_space(string(data))
	lines := strings.split_lines(file)

	fmt.println(lines)

	// fmt.printfln("Part 1: %v", part1(lines))
	fmt.printfln("Part 2: %v", part2(lines))

	free_all(context.temp_allocator)
}
