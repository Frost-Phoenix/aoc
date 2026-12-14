package day09

import "core:fmt"
import "core:slice"
import "core:strings"

INPUT :: #config(INPUT, "input.txt")

Pos :: [2]int

Direction :: enum {
	Up,
	Down,
	Left,
	Right,
}

DIRECTION_OFFSET :: [Direction]Pos {
	.Up    = {-1, 0},
	.Down  = {1, 0},
	.Left  = {0, -1},
	.Right = {0, 1},
}

@(rodata)
OPEN_TILE := [Direction][4]u8 {
	.Up    = {'.', '|', '7', 'F'},
	.Down  = {'.', '|', 'L', 'J'},
	.Left  = {'.', '-', 'F', 'L'},
	.Right = {'.', '-', '7', 'J'},
}


make_grid :: proc(lines: []string) -> [][]u8 {
	grid := make([][]u8, len(lines))

	for line, i in lines {
		grid[i] = make([]u8, len(line))
		copy(grid[i], line)
	}

	return grid
}

print_grid :: proc(grid: [][]u8) {
	for row in grid {
		fmt.printfln("%s", row)
	}
	fmt.println()
}

is_in_bound :: proc(grid: [][]u8, pos: Pos) -> bool {
	row, col := **pos
	return row >= 0 && col >= 0 && row < len(grid) && col < len(grid[0])
}

repair_tile :: proc(grid: [][]u8, pos: Pos) -> (char: u8, repaired: bool) {
	open_sides: bit_set[Direction]

	for offset, dir in DIRECTION_OFFSET {
		check_pos := pos + offset
		if !is_in_bound(grid, check_pos) { continue }

		if slice.contains(OPEN_TILE[dir][:], grid[check_pos[0]][check_pos[1]]) {
			open_sides += {dir}
		}
	}

	card_open := card(open_sides)
	if card_open == 2 {
		switch open_sides {
			case {.Up, .Down}: char = '|'
			case {.Left, .Right}: char = '-'
			case {.Up, .Left}: char = 'J'
			case {.Up, .Right}: char = 'L'
			case {.Down, .Left}: char = '7'
			case {.Down, .Right}: char = 'F'
			case: return 0, false
		}
	} else if card_open == 3 {
		switch open_sides {
			case {.Up, .Down, .Right}, {.Up, .Down, .Left}:
				up := pos + DIRECTION_OFFSET[.Up]
				down := pos + DIRECTION_OFFSET[.Down]
				if grid[up[0]][up[1]] != '.' && grid[down[0]][down[1]] != '.' {
					char = '|'
				} else { return 0, false }
			case {.Left, .Right, .Down}, {.Left, .Right, .Up}:
				left := pos + DIRECTION_OFFSET[.Left]
				right := pos + DIRECTION_OFFSET[.Right]
				if grid[left[0]][left[1]] != '.' && grid[right[0]][right[1]] != '.' {
					char = '-'
				} else { return 0, false }
			case: return 0, false
		}
	} else {
		return 0, false
	}

	return char, true
}

part1 :: proc(grid: [][]u8) -> int {
	grid := grid

	tmp := make([][]u8, len(grid))
	for line, i in grid {
		tmp[i] = make([]u8, len(line))
	}

	for {
		repaired := false

		for line, row in grid {
			for e, col in line {
				if e != '.' {
					tmp[row][col] = e
					continue
				}

				char, repaired_ := repair_tile(grid, {row, col})
				if repaired_ {
					tmp[row][col] = char
					repaired = true
				} else {
					tmp[row][col] = e
				}
			}
		}

		if !repaired {
			break
		}

		grid, tmp = tmp, grid

		print_grid(grid)
	}

	res := 0
	return res
}

part2 :: proc(grid: [][]u8) -> int {
	res := 0
	return res
}

main :: proc() {
	context.allocator = context.temp_allocator

	data := #load(INPUT)
	file := strings.trim_right_space(string(data))
	lines := strings.split_lines(file)

	fmt.println(lines)

	grid := make_grid(lines)
	print_grid(grid)

	fmt.printfln("Part 1: %v", part1(grid))
	fmt.printfln("Part 2: %v", part2(grid))

	free_all(context.temp_allocator)
}
