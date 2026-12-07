package day04

import "core:fmt"
import "core:strings"

INPUT :: #config(INPUT, "input.txt")

get_smallest_cycle :: proc(line: string) -> int {
	if len(line) == 0 { return 0 }

	n := len(line)
	cycle := make([]u8, n)

	next_cycle: for cycle_len in 1 ..< n {
		copy(cycle[:cycle_len], line[:cycle_len])

		for start_idx := cycle_len; start_idx < n; start_idx += cycle_len {
			k := min(cycle_len, n - start_idx)

			for i in 0 ..< k {
				c := line[start_idx + i]

				if c == cycle[i] || c == '?' { continue }

				if cycle[i] == '?' {
					cycle[i] = c
					continue
				}

				continue next_cycle
			}
		}

		return cycle_len
	}

	return n
}

part1 :: proc(lines: []string) -> int {
	res := 0

	for line in lines {
		res += get_smallest_cycle(line)
	}

	return res
}

part2 :: proc(lines: []string) -> int {
	line := strings.join(lines, "")
	return get_smallest_cycle(line)
}

main :: proc() {
	context.allocator = context.temp_allocator

	data := #load(INPUT)
	file := strings.trim_right_space(string(data))
	lines := strings.split_lines(file)

	// fmt.println(lines)

	fmt.printfln("Part 1: %v", part1(lines))
	fmt.printfln("Part 2: %v", part2(lines))

	free_all(context.temp_allocator)
}
