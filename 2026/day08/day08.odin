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

get_pos_chunk :: proc(params: Params, pos: int) -> (chunk: int, chunk_start: int) {
	if pos < len(params.seed) {
		return 0, 0
	}

	idx := len(params.seed)
	i := 1

	for idx < pos {
		i += 1
		idx += i
	}

	return i, idx - (i - 1)
}

get_pos_source :: proc(params: Params, pos, chunk, chunck_start: int) -> int {
	offset_in_chunk := pos - chunck_start
	chunk_origin := (chunk - 1)
	chunk_length := chunk

	return chunk_origin + (chunk_length - 1) - offset_in_chunk
}

get_pass :: proc(params: Params, start, length: int) -> string {
	builder := strings.builder_make(length)

	for i in 0 ..< length {
		pos := (start - 1) + i

		for {
			chunk, chunk_start := get_pos_chunk(params, pos)
			if chunk == 0 {
				strings.write_byte(&builder, params.seed[pos])
				break
			}

			pos = get_pos_source(params, pos, chunk, chunk_start)
		}
	}

	return strings.to_string(builder)
}


part2 :: proc(params: Params) -> string {
	// 100_000_000_000_000

	// fmt.println(get_pos_source(params, 100_000_000_000_000))
	// fmt.println(get_pos_source(params, 14142136))
	// fmt.println(get_pos_source(params, 5318))
	// fmt.println(get_pos_source(params, 103))
	// fmt.println(get_pos_source(params, 14))

	// for i in 0 ..= 70 {
	// 	fmt.printfln("%2d - %2d - %d", i, get_pos_chunk(params, i))
	// }

	// fmt.println(get_pos_source(params, 16, 5, 15))
	// fmt.println(get_pos_source(params, 7, 2, 6))
	// fmt.println(get_pos_chunk(params, 1))

	return get_pass(params, params.start + 100_000_000_000_000, params.length)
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
