package day01

import "core:os"
import "core:strconv"
import "core:fmt"
import "core:strings"

INPUT :: #config(INPUT, "input.txt")

Extremum :: enum {
    Max,
    Min,
}

get_n_extremum :: proc (freq: map[int]int, n: int, extremum: Extremum) -> []int {
    insert_and_shift :: proc(slice: []int, e: int, i: int) {
        for j := len(slice) - 1; j > i; j-=1 {
            slice[j] = slice[j-1]
        }
        slice[i] = e
    }

    res := make([]int, n)

    for k, v in freq {
        for e, i in res {
            should_insert: bool
            switch extremum {
                case .Max: should_insert = v > freq[e]
                case .Min: should_insert = v < freq[e] || res[i] == 0
            }

            if should_insert {
                insert_and_shift(res, k, i)
                break
            }
        }
    }

    return res
}

solve :: proc(numbers: []int, extremum: Extremum) -> int {
    freq := make(map[int]int)
    for n in numbers {
        freq[n] += 1
    }

    extremums := get_n_extremum(freq, 3, extremum)

    res := 1
    for n in extremums {
        res *= n
    }

    return res
}

part1 :: proc(numbers: []int) -> int {
    return solve(numbers, .Max)
}

part2 :: proc(numbers: []int) -> int {
    return solve(numbers, .Min)
}

input_lines_to_int :: proc(lines: []string) -> []int {
    numbers := make([]int, len(lines))

    for line, i in lines {
        ok: bool
        numbers[i], ok = strconv.parse_int(line, 10)

        if !ok {
            fmt.eprintf("failed to parse part of input: '%s'", line)
            os.exit(1)
        }
    }

    return numbers
}

main :: proc() {
    context.allocator = context.temp_allocator

    data := #load(INPUT)
    file := strings.trim_right_space(string(data))
    lines := strings.split_lines(file)

    numbers := input_lines_to_int(lines)
    // fmt.println(numbers)

    fmt.printfln("Part 1: %v", part1(numbers))
    fmt.printfln("Part 2: %v", part2(numbers))

    free_all(context.temp_allocator)
}
