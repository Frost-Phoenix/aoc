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
	seed := strings.split(lines[0], ": ")[1]
	start, _ := strconv.parse_int(strings.split(lines[1], ": ")[1])
	length, _ := strconv.parse_int(strings.split(lines[2], ": ")[1])

	return Params{seed = seed, start = start, length = length}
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

get_pos_source :: #force_inline proc(params: Params, pos: int) -> int {
	if pos < len(params.seed) {
		return 0
	}

	idx := len(params.seed)
	i := 0

	for idx <= pos {
		idx += i + 1
		i += 1
	}

	return i
}

get_pass :: proc(params: Params, start, length: int) -> string {
	return ""
}

part2 :: proc(params: Params) -> string {
	// 100_000_000_000_000

	// fmt.println(get_pos_source(params, 100_000_000_000_000))
	// fmt.println(get_pos_source(params, 14142136))
	// fmt.println(get_pos_source(params, 5318))
	// fmt.println(get_pos_source(params, 103))
	// fmt.println(get_pos_source(params, 14))

	// for i in 0 ..= 20 {
	// 	fmt.printfln("%2d - %d", i, get_pos_source(params, i))
	// }

	return get_pass(params, params.start, params.length)
}

main :: proc() {
	context.allocator = context.temp_allocator

	data := #load(INPUT)
	file := strings.trim_right_space(string(data))
	lines := strings.split_lines(file)

	// fmt.println(lines)

	params := parse_input(lines)
	// fmt.println(params)

	fmt.printfln("Part 1: \"%v\"", part1(params))
	fmt.printfln("Part 2: \"%v\"", part2(params))

	free_all(context.temp_allocator)
}
