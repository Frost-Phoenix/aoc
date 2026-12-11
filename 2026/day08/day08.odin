package day08

import "core:fmt"
import "core:strconv"
import "core:strings"

INPUT :: #config(INPUT, "input.txt")

Params :: struct {
	seed:   string,
	start:  int,
	length: int,
}

parse_input :: proc(lines: []string) -> Params {
	params: Params

	params.seed = strings.split(lines[0], ": ")[1]
	params.start = strconv.parse_int(strings.split(lines[1], ": ")[1]) or_else 0
	params.length = strconv.parse_int(strings.split(lines[2], ": ")[1]) or_else 0

	return params
}

part1 :: proc(params: Params) -> string {
	builder := strings.builder_make(0, params.start + params.length * 2)
	strings.write_string(&builder, params.seed)

	n := 0
	for strings.builder_len(builder) < params.start + params.length {
		s := strings.to_string(builder)
		sub_string := s[n:n + n + 1]
		reversed := strings.reverse(sub_string)
		strings.write_string(&builder, reversed)

		n += 1
	}

	s := strings.to_string(builder)

	return s[params.start - 1:params.start + params.length - 1]
}

part2 :: proc(params: Params) -> int {
	res := 0
	return res
}

main :: proc() {
	context.allocator = context.temp_allocator

	data := #load(INPUT)
	file := strings.trim_right_space(string(data))
	lines := strings.split_lines(file)

	// fmt.println(lines)

	params := parse_input(lines)
	// fmt.println(params)

	fmt.printfln("Part 1: %v", part1(params))
	fmt.printfln("Part 2: %v", part2(params))

	free_all(context.temp_allocator)
}
