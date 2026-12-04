package day03

import "core:fmt"
import "core:slice"
import "core:strings"

INPUT :: #config(INPUT, "input.txt")
TREE  :: '#'

Grid :: struct {
	lines:  []string,
	width:  int,
	height: int,
}

Pos :: struct {
	row, col: int,
}

get_trees_index :: proc(line: string) -> [dynamic]int {
	res := make([dynamic]int)

	for e, i in line {
		if e == TREE {
			append(&res, i)
		}
	}

	return res
}

is_in_bounds :: proc(pos: Pos, with, height: int) -> bool {
	return pos.row >= 0 && pos.col >= 0 && pos.row < height && pos.col < with
}

is_square :: proc(grid: Grid, row, col, next: int) -> bool {
	res := true
	offset := next - col

	check_pos := Pos{row + offset, col}
	res &=
		is_in_bounds(check_pos, grid.width, grid.height) &&
		grid.lines[check_pos.row][check_pos.col] == TREE
	check_pos = Pos{row + offset, col + offset}
	res &=
		is_in_bounds(check_pos, grid.width, grid.height) &&
		grid.lines[check_pos.row][check_pos.col] == TREE

	return res
}

part1 :: proc(grid: Grid) -> int {
	res := 0

	lines := grid.lines

	for line, row in lines[:len(lines) - 1] {
		trees := get_trees_index(line)
		if len(trees) < 2 { continue }

		for col, i in trees[:len(trees) - 1] {
			for next in trees[i + 1:] {
				if is_square(grid, row, col, next) {
					res += 1
				}
			}
		}
	}

	return res
}

part2 :: proc(grid: Grid) -> int {
	return 0
}

main :: proc() {
	context.allocator = context.temp_allocator

	data := #load(INPUT)
	file := strings.trim_right_space(string(data))
	lines := strings.split_lines(file)

	fmt.println(lines)

	grid := Grid {
		lines  = lines,
		width  = len(lines[0]),
		height = len(lines),
	}

	fmt.printfln("Part 1: %v", part1(grid))
	fmt.printfln("Part 2: %v", part2(grid))

	free_all(context.temp_allocator)
}
