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

is_in_bounds :: proc(grid: Grid, pos: Pos) -> bool {
	return pos.row >= 0 && pos.col >= 0 && pos.row < grid.height && pos.col < grid.width
}

is_square :: proc(grid: Grid, row, col, next: int) -> bool {
	res := true
	offset := next - col

	check_pos := Pos{row + offset, col}
	res &= is_in_bounds(grid, check_pos) && grid.lines[check_pos.row][check_pos.col] == TREE
	check_pos = Pos{row + offset, col + offset}
	res &= is_in_bounds(grid, check_pos) && grid.lines[check_pos.row][check_pos.col] == TREE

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
	trees := make([dynamic][dynamic]Pos, grid.height)
	for line, row in grid.lines {
		trees[row] = make([dynamic]Pos)
		for e, col in line {
			if e == TREE {
				append(&trees[row], Pos{row, col})
			}
		}
	}

	// fmt.println(trees)

	is_valid_square :: proc(grid: Grid, p1: Pos, p2: Pos) -> bool {
		res := true

		dx := p2.col - p1.col
		dy := p2.row - p1.row

		check_pos := Pos{p1.row + dx, p1.col - dy}
		res &= is_in_bounds(grid, check_pos) && grid.lines[check_pos.row][check_pos.col] == TREE
		check_pos = Pos{p2.row + dx, p2.col - dy}
		res &= is_in_bounds(grid, check_pos) && grid.lines[check_pos.row][check_pos.col] == TREE

		return res
	}

	res := 0

	// for each tree
	for line in trees {
		for tree in line {
			if tree.row + 1 == grid.height || tree.col + 1 == grid.width { continue }
			// fmt.println("checking: ", tree)

			// for each other tree in the bottom right corner
			for check_line in trees[tree.row:] {
				if slice.is_empty(check_line[:]) { continue }

				for check_tree in check_line {
					if check_tree.col <= tree.col { continue }
					// fmt.println(check_tree, tree.col)
					if is_valid_square(grid, tree, check_tree) {
						res += 1
					}
				}
			}
		}
	}

	return res
}

main :: proc() {
	context.allocator = context.temp_allocator

	data := #load(INPUT)
	file := strings.trim_right_space(string(data))
	lines := strings.split_lines(file)

	// fmt.println(lines)

	grid := Grid {
		lines  = lines,
		width  = len(lines[0]),
		height = len(lines),
	}

	fmt.printfln("Part 1: %v", part1(grid))
	fmt.printfln("Part 2: %v", part2(grid))

	free_all(context.temp_allocator)
}
