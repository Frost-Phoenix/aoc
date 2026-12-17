package day10

import "core:container/queue"
import "core:fmt"
import "core:strings"

INPUT :: #config(INPUT, "input.txt")

Pos :: [2]int

Region :: struct {
	grid:   []string,
	width:  int,
	height: int,
	robots: []Pos,
}

Entry :: struct {
	pos:  Pos,
	dist: int,
}

DIRS :: [4]Pos{{-1, 0}, {0, 1}, {1, 0}, {0, -1}}

make_grid :: proc(region: string) -> Region {
	lines := strings.split_lines(region)
	height := len(lines)
	width := len(lines[0])

	robots := make([dynamic]Pos)
	for line, row in lines {
		for e, col in line {
			if e == '@' {
				append(&robots, {row, col})
			}
		}
	}

	return Region{grid = lines, width = width, height = height, robots = robots[:]}
}

is_in_bound :: proc(region: Region, pos: Pos) -> bool {
	row, col := pos[0], pos[1]
	return row >= 0 && col >= 0 && row < region.height && col < region.width
}

get_cell :: proc(region: Region, pos: Pos) -> u8 {
	return region.grid[pos[0]][pos[1]]
}

find_shelter_bfs :: proc(region: Region, robot: Pos) -> (instructions: int) {
	q: queue.Queue(Entry)
	queue.init(&q)

	visited := make(map[Pos]bool)

	queue.push(&q, {robot, 0})
	visited[robot] = true

	for queue.len(q) != 0 {
		entry := queue.pop_front(&q)
		pos := entry.pos
		dist := entry.dist

		if get_cell(region, pos) == 'S' {
			return dist
		}

		for dir in DIRS {
			new_pos := pos + dir

			if !is_in_bound(region, new_pos) ||
			   new_pos in visited ||
			   get_cell(region, new_pos) == '#' { continue }

			visited[new_pos] = true
			queue.push(&q, {new_pos, dist + 1})
		}
	}

	return 0
}

solve_region :: proc(region: Region) -> (instructions: int) {
	for robot in region.robots {
		instructions += find_shelter_bfs(region, robot)
	}

	return
}

part1 :: proc(regions: []Region) -> int {
	res := 1

	for region in regions {
		res *= solve_region(region)
	}

	return res
}

part2 :: proc(regions: []Region) -> int {
	res := 0
	return res
}

main :: proc() {
	context.allocator = context.temp_allocator

	data := #load(INPUT, string)
	file := strings.trim_right_space(data)
	file_regions := strings.split(file, "\n\n")

	regions := make([dynamic]Region)
	for region in file_regions {
		grid := make_grid(region)
		append(&regions, grid)
	}
	// fmt.printfln("%#v", regions)

	fmt.printfln("Part 1: %v", part1(regions[:]))
	fmt.printfln("Part 2: %v", part2(regions[:]))

	free_all(context.temp_allocator)
}
