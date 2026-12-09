package day06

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

fill_diagonal :: proc(grid: [][]int, graph: Graph, start_pos: Pos) {
	curr := Pos{start_pos.row + 1, start_pos.col - 1}

	for curr.row < len(grid) && curr.col >= 0 {
		grid[curr.row][curr.col] = get_node(grid, graph, curr)
		curr = {curr.row + 1, curr.col - 1}
	}

	grid[start_pos.row][start_pos.col] = get_node(grid, graph, start_pos)
}

build_grid :: proc(lines: []string) -> [][]int {
	graph := build_graph(lines)

	// get grid dimmentions
	nb_nodes := len(graph)
	grid_size := int(math.sqrt(f64(nb_nodes)))

	// make the grid
	grid := make([][]int, grid_size)
	for _, i in grid {
		grid[i] = make([]int, grid_size)
	}

	// find a corner
	for node, edges in graph {
		if len(edges) != 2 { continue }

		grid[0][0] = node
		grid[0][1] = edges[0]
		grid[1][0] = edges[1]

		break
	}

	// fill the grid one diagonal at a time
	for i in 2 ..< grid_size {
		fill_diagonal(grid, graph, {0, i})
	}
	for i in 1 ..< grid_size {
		fill_diagonal(grid, graph, {i, grid_size - 1})
	}

	return grid
}

part1 :: proc(grid: [][]int) -> int {
	size := len(grid)
	index := size / 2

	return grid[index][index]
}

part2 :: proc(grid: [][]int) -> [2]int {
	pos1, pos2, pos2026: [2]int
	for line, row in grid {
		for id, col in line {
			switch id {
				case 1: pos1 = {row, col}
				case 2: pos2 = {row, col}
				// case 7: pos2026 = {row, col}
				case 2026: pos2026 = {row, col}
				case: continue
			}

			if pos1 != 0 && pos2 != 0 && pos2026 != 0 { break }
		}
	}

	// coords1 := [2]int{11, 20}
	// coords2 := [2]int{10, 22}
	coords1 := [2]int{47, 30}
	coords2 := [2]int{29, 59}

	offset_pos := pos2 - pos1
	offset_coords := coords2 - coords1
	offset_target := pos2026 - pos1

	if abs(offset_pos.x) != abs(offset_coords.x) {
		offset_pos = offset_pos.yx
		offset_target = offset_target.yx
	}

	if offset_pos.x * offset_coords.x < 0 { offset_target.x *= -1 }
	if offset_pos.y * offset_coords.y < 0 { offset_target.y *= -1 }

	return coords1 + offset_target
}

main :: proc() {
	context.allocator = context.temp_allocator

	data := #load(INPUT)
	file := strings.trim_right_space(string(data))
	lines := strings.split_lines(file)

	// fmt.println(lines)

	grid := build_grid(lines)
	// print_grid(grid)

	fmt.printfln("Part 1: %v", part1(grid))
	fmt.printfln("Part 2: %v", part2(grid))

	free_all(context.temp_allocator)
}
