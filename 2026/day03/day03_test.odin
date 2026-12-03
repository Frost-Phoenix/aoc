package day03

import "core:testing"

@(test)
test_next_tree :: proc(t: ^testing.T) {
	line := "...#....#"

	offset, found := next_tree(line, 4)

	testing.expect(t, found)
	testing.expect_value(t, offset, 5)
}
