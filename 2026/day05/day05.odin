package day05

import "core:fmt"
import "core:strings"

INPUT :: #config(INPUT, "input.txt")

Button_Type :: enum {
	Number,
	Mul,
	Div,
	Replace,
	Octal,
	Backspace,
}

Button :: struct {
	type: Button_Type,
	a:    int,
	b:    int,
}

parse_buttons :: proc(input: []string) -> []Button {
	buttons := make([]Button, len(input))

	for button, i in input {
		l := len(button) - 2
		type: Button_Type
		a, b: u8

		if l == 1 {
			a = button[1]
			type = .Number
		} else if l == 2 {
			a = button[2]
			type = .Mul if button[1] == '*' else .Div
		} else if l == 3 {
			type = .Octal
		} else if l == 4 && button[1] == 'b' {
			type = .Backspace
		} else {
			type = .Replace
			a = button[1]
			b = button[4]
		}

		buttons[i] = {
			type = type,
			a    = int(a - '0'),
			b    = int(b - '0'),
		}
	}

	return buttons
}

to_octal :: proc(nb: int) -> int {
	nb := nb

	res, place := 0, 1
	for nb > 0 {
		res += (nb % 8) * place

		place *= 10
		nb /= 8
	}

	return res
}

replace_digit :: proc(nb, a, b: int) -> int {
	nb := nb

	if nb == 0 && a == 0 { return b }

	res, place := 0, 1
	for nb > 0 {
		digit := nb % 10
		if digit == a { digit = b }

		res += digit * place

		place *= 10
		nb /= 10
	}

	return res
}

apply_button :: proc(button: Button, nb: int) -> int {
	res: int

	a := button.a
	b := button.b

	switch button.type {
		case .Number: res = nb * 10 + a
		case .Mul: res = nb * a
		case .Div: res = nb / a
		case .Replace: res = replace_digit(nb, a, b)
		case .Octal: res = to_octal(nb)
		case .Backspace: res = nb / 10
	}

	return res
}

part1 :: proc(buttons: []Button) -> int {

	aux :: proc(buttons: []Button, seen: ^map[int]bool, curr_nb, n: int) {
		if n == 3 { return }

		for button in buttons {
			nb := apply_button(button, curr_nb)
			seen[nb] = true

			aux(buttons, seen, nb, n + 1)
		}
	}

	seen := make(map[int]bool)
	aux(buttons, &seen, 0, 0)
	// fmt.printfln("%#v", seen)

	res := 0

	for k in seen {
		res += k
	}

	return res
}

part2 :: proc(buttons: []Button) -> int {

	aux :: proc(buttons: []Button, seen: ^map[int]bool, curr_nb, n: int) {
		for button in buttons {
			nb := apply_button(button, curr_nb)
			if nb > 9999 || nb in seen {
				continue
			}

			seen[nb] = true
			aux(buttons, seen, nb, n + 1)
		}
	}

	seen := make(map[int]bool)
	aux(buttons, &seen, 0, 0)
	// fmt.printfln("%#v", seen)

	res := 0

	for k in seen {
		res += k
	}

	return res
}

main :: proc() {
	context.allocator = context.temp_allocator

	data := #load(INPUT)
	line := strings.trim_right_space(string(data))
	input := strings.split(line, " ")

	buttons := parse_buttons(input)
	// fmt.printfln("%#v", buttons)

	fmt.printfln("Part 1: %v", part1(buttons))
	fmt.printfln("Part 2: %v", part2(buttons))

	free_all(context.temp_allocator)
}
