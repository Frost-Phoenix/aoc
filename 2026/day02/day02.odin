package day02

import "core:fmt"
import "core:strings"

INPUT :: #config(INPUT, "input.txt")

Waypoint :: enum {
	Red,
	Orange,
	Yellow,
	Green,
	Blue,
	Violet,
}

waypoint_from_rune :: proc(r: rune) -> Waypoint {
	switch r {
		case 'r': return .Red
		case 'o': return .Orange
		case 'y': return .Yellow
		case 'g': return .Green
		case 'b': return .Blue
		case 'v': return .Violet
		case: panic("un-supported waypoint type")
	}
}

waypoint_distance :: proc(from: Waypoint, to: Waypoint) -> (res: int) {
	from_int := int(from)
	to_int := int(to)

	if to_int <= from_int {
		res = len(Waypoint) - from_int + to_int
	} else {
		res = to_int - from_int
	}

	return
}

part1 :: proc(line: string) -> int {
	curr := Waypoint.Red
	total: int

	for r in line {
		waypoint := waypoint_from_rune(r)
		total += waypoint_distance(curr, waypoint)
		curr = waypoint
	}

	return total
}

part2 :: proc(line: string) -> int {
	available := make(map[Waypoint]int)
	for r in line {
		waypoint := waypoint_from_rune(r)
		available[waypoint] += 1
	}

	total: int

	curr := Waypoint.Red
	for _ in 0 ..< len(line) {
		for i in 0 ..< len(Waypoint) {
			waypoint := Waypoint((int(curr) - i) %% len(Waypoint))
			if available[waypoint] != 0 {
				available[waypoint] -= 1
				total += waypoint_distance(curr, waypoint)

				curr = waypoint

				break
			}
		}
	}

	return total
}

main :: proc() {
	context.allocator = context.temp_allocator

	data := #load(INPUT)
	file := strings.trim_right_space(string(data))
	lines := strings.split_lines(file)

	// fmt.println(lines)

	for line in lines {
		// fmt.printfln("input: \"%s\"", line)
		fmt.printfln("Part 1: %v", part1(line))
		fmt.printfln("Part 2: %v", part2(line))
	}

	free_all(context.temp_allocator)
}
