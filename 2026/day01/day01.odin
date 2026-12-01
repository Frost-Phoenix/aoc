package day01

import "core:os"
import "core:strconv"
import "core:fmt"
import "core:strings"

INPUT :: #config(INPUT, "input.txt")

get_n_max :: proc (freq: map[int]int, n: int) -> []int {
    insert_and_shift :: proc(slice: []int, e: int, i: int) {
        for j := len(slice) - 1; j > i; j-=1 {
            slice[j] = slice[j-1]
        }
        slice[i] = e
    }

    res := make([]int, n)

    for k, v in freq {
        for e, i in res {
            if v > freq[e] {
                insert_and_shift(res, k, i)
                break
            }
        }
    }

    return res
}

part1 :: proc(numbers: []int) -> int {
    freq := make(map[int]int)
    for n in numbers {
        freq[n] += 1
    }

    maxs := get_n_max(freq, 3)

    res := 1
    for n in maxs {
        res *= n
    }

    return res
}

part2 :: proc(numbers: []int) -> int {
    return 0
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
