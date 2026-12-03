package day03

import "core:fmt"
import "core:strings"

INPUT :: #config(INPUT, "input.txt")
TREE  :: '#'

Pos :: [2]int // [row, col] format

next_tree :: proc(line: string, start_pos: int) -> (offset: int, found: bool) {
	for e, i in line[start_pos + 1:] {
		if e == TREE {
			offset = i + 1
			found = true
			break
		}
	}

	return
}

is_square :: proc(grid: []string, pos: Pos, offset: int) -> bool {

}

part1 :: proc(lines: []string) -> int {
	res := 0

	for line, row in lines {
		for e, col in line { 	// need to be regular loop to be able to... no not even a for loop... while found!
			if e != TREE { continue }

			offset, found := next_tree(line, col)
			if !found { continue }

			if is_square(lines, col, offset) {
				res += 1
			}
		}
	}

	return res
}

part2 :: proc(lines: []string) -> int {
	return 0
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
