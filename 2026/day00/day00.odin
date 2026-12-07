package day00

import "core:fmt"
import "core:strings"

INPUT :: #config(INPUT, "input.txt")

part1 :: proc(lines: []string) -> int {
	res := 0
	return res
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
