package day07

import "core:fmt"
import "core:strconv"
import "core:strings"

INPUT :: #config(INPUT, "input.txt")

Pos :: [2]int

// odinfmt: disable
Location_Pos     :: struct { x, y: int }
Location_Delta   :: struct { source: string, dx, dy: int }
Location_Between :: struct { a, b: string }
// odinfmt: enable

Location :: union {
	Location_Pos,
	Location_Delta,
	Location_Between,
}

Locations :: map[string][dynamic]Location

parse_locations :: proc(lines: []string) -> Locations {
	locations := make(Locations)

	for line in lines {
		parts := strings.split(line, " ")
		location := parts[0]

		if location not_in locations {
			locations[location] = make([dynamic]Location)
		}

		switch parts[2] {
			case "at":
				coords := strings.split(parts[3], ",")
				x, _ := strconv.parse_int(coords[0])
				y, _ := strconv.parse_int(coords[1])
				append(&locations[location], Location_Pos{x, y})
			case "between": append(&locations[location], Location_Between{parts[3], parts[5]})
			case:
				// delta
				coords := strings.split(parts[2], ",")
				dx, _ := strconv.parse_int(coords[0])
				dy, _ := strconv.parse_int(coords[1])
				append(&locations[location], Location_Delta{parts[4], dx, dy})
		}
	}

	return locations
}

find_location_pos :: proc(
	locations: Locations,
	known_pos: ^map[string]Pos,
	location_name: string,
) -> Pos {
	if pos, ok := known_pos[location_name]; ok {
		return pos
	}
	fmt.println(known_pos)
	res: Pos
	location_list, ok := locations[location_name]
	if !ok {
		for l_name, location_list in locations {
			for l in location_list {
				delta, ok := l.(Location_Delta)

				if !ok { continue }
				if delta.source != location_name { continue }

				res = find_location_pos(locations, known_pos, l_name) - {delta.dx, delta.dy}
			}
		}
	} else {
		for location in location_list {
			switch l in location {
				case Location_Pos: res = {l.x, l.y}
				case Location_Delta:
					from := find_location_pos(locations, known_pos, l.source)
					res = from + {l.dx, l.dy}
				case Location_Between:
					a := find_location_pos(locations, known_pos, l.a)
					b := find_location_pos(locations, known_pos, l.b)
					res = (a + b) / 2
				case: panic("should not be reachable")
			}
		}
	}

	known_pos[location_name] = res
	return res
}

part1 :: proc(locations: Locations) -> Pos {
	known_pos := make(map[string]Pos)
	return find_location_pos(locations, &known_pos, "SHOVEL")
}

part2 :: proc(locations: Locations) -> Pos {
	known_pos := make(map[string]Pos)
	return find_location_pos(locations, &known_pos, "X")
}

main :: proc() {
	context.allocator = context.temp_allocator

	data := #load(INPUT)
	file := strings.trim_right_space(string(data))
	lines := strings.split_lines(file)

	// fmt.printfln("%#v", lines)

	locations := parse_locations(lines)
	// fmt.printfln("%#v", locations)

	fmt.printfln("Part 1: %v", part1(locations)) // expected: 10185,13797
	fmt.printfln("Part 2: %v", part2(locations))

	free_all(context.temp_allocator)
}
