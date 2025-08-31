package list

import "base:runtime"
import "core:fmt"
import "core:log"
import "core:mem"

// List represents a functional linked list
List :: struct($T: typeid) {
	head: T,
	tail: ^List(T),
}

// Initialize a list with a single element
init :: proc(el: $T, allocator := context.allocator) -> ^List(T) {
	l := new(List(T), allocator)
	l.head = el
	l.tail = nil
	return l
}

// Free memory allocated for a list
destroy :: proc(l: ^List($T)) {
	curr := l
	for curr != nil {
		next := curr.tail
		free(curr)
		curr = next
	}
}

// Create a new list by adding an element to the front
cons :: proc {
	cons_single,
	cons_array,
	cons_list,
}

// Add a single element to the front of a list
cons_single :: proc(l: ^List($T), el: T, allocator := context.allocator) -> ^List(T) {
	new_list := new(List(T), allocator)
	new_list.head = el
	new_list.tail = l
	return new_list
}

// Add multiple elements from an array to the front of a list
cons_array :: proc(l: ^List($T), els: []T, allocator := context.allocator) -> ^List(T) {
	result := l
	// Add elements in reverse order to maintain original array order
	for i := len(els) - 1; i >= 0; i -= 1 {
		result = cons_single(result, els[i], allocator)
	}
	return result
}

// Create a new list by concatenating two lists
cons_list :: proc(l1: ^List($T), l2: ^List(T), allocator := context.allocator) -> ^List(T) {
	if l2 == nil {
		return l1
	}

	// Deep copy of first list
	first_copy := copy_list(l1, allocator)

	// Deep copy of second list
	second_copy := copy_list(l2, allocator)

	// Find the end of the first list
	if first_copy == nil {
		return second_copy
	}

	curr := first_copy
	for curr.tail != nil {
		curr = curr.tail
	}

	// Connect the lists
	curr.tail = second_copy
	return first_copy
}

// Create a deep copy of a list
copy_list :: proc(l: ^List($T), allocator := context.allocator) -> ^List(T) {
	if l == nil {
		return nil
	}

	result := new(List(T), allocator)
	result.head = l.head
	result.tail = nil

	curr := result
	src := l.tail

	for src != nil {
		node := new(List(T), allocator)
		node.head = src.head
		node.tail = nil

		curr.tail = node
		curr = node
		src = src.tail
	}

	return result
}

// Check if a list is empty
is_empty :: proc(l: ^List($T)) -> bool {
	return l == nil
}

// Get the first element of a list
head :: proc(l: ^List($T)) -> T {
	return l.head
}

// Get all elements except the first one
tail :: proc(l: ^List($T)) -> ^List(T) {
	return l.tail
}

// Check if an element is a member of the list
member :: proc(el: $T, l: ^List(T)) -> bool {
	if l == nil {
		return false
	}
	if l.head == el {
		return true
	}
	return member(el, l.tail)
}

// Print all elements in a list
print :: proc(l: ^List($T)) {
	fmt.print("[")
	print_internal(l)
	fmt.println("]")
}

// Internal helper for print
print_internal :: proc(l: ^List($T)) {
	if l == nil {
		return
	}

	fmt.print(l.head)
	if l.tail != nil {
		fmt.print(", ")
		print_internal(l.tail)
	}
}

// Reverse a list, creating a new list
reverse :: proc(l: ^List($T), allocator := context.allocator) -> ^List(T) {
	result: ^List(T) = nil
	curr := l

	for curr != nil {
		result = cons_single(result, curr.head, allocator)
		curr = curr.tail
	}

	return result
}

// Map a function over all elements in a list
map_list :: proc(l: ^List($T), f: proc(_: T) -> $U, allocator := context.allocator) -> ^List(U) {
	if l == nil {
		return nil
	}

	result: ^List(U) = nil
	elements := make([dynamic]U, 0, 16, allocator)
	defer delete(elements)

	// Collect all mapped elements in original order
	for curr := l; curr != nil; curr = curr.tail {
		append(&elements, f(curr.head))
	}

	// Build the list in reverse
	for i := len(elements) - 1; i >= 0; i -= 1 {
		result = cons_single(result, elements[i], allocator)
	}

	return result
}

// Filter elements from a list based on a predicate
filter :: proc(l: ^List($T), pred: proc(_: T) -> bool, allocator := context.allocator) -> ^List(T) {
	if l == nil {
		return nil
	}

	result: ^List(T) = nil
	elements := make([dynamic]T, 0, 16, allocator)
	defer delete(elements)

	// Collect all elements that match the predicate in original order
	for curr := l; curr != nil; curr = curr.tail {
		if pred(curr.head) {
			append(&elements, curr.head)
		}
	}

	// Build the list in reverse
	for i := len(elements) - 1; i >= 0; i -= 1 {
		result = cons_single(result, elements[i], allocator)
	}

	return result
}

// Fold a list from the right
foldr :: proc(l: ^List($T), init: $U, f: proc(_: T, _: U) -> U) -> U {
	if l == nil {
		return init
	}
	return f(l.head, foldr(l.tail, init, f))
}

// Fold a list from the left
foldl :: proc(l: ^List($T), init: $U, f: proc(_: U, _: T) -> U) -> U {
	acc := init
	curr := l

	for curr != nil {
		acc = f(acc, curr.head)
		curr = curr.tail
	}

	return acc
}

// Create a list from an array
from_array :: proc(arr: []$T, allocator := context.allocator) -> ^List(T) {
	result: ^List(T) = nil
	for i := len(arr) - 1; i >= 0; i -= 1 {
		result = cons_single(result, arr[i], allocator)
	}
	return result
}

// Convert a list to an array
to_array :: proc(l: ^List($T), allocator := context.allocator) -> []T {
	count := length(l)
	if count == 0 {
		return nil
	}

	result := make([]T, count, allocator)
	i := 0
	curr := l

	for curr != nil {
		result[i] = curr.head
		i += 1
		curr = curr.tail
	}

	return result
}

// Get the length of a list
length :: proc(l: ^List($T)) -> int {
	len := 0
	curr := l

	for curr != nil {
		len += 1
		curr = curr.tail
	}

	return len
}

// Get an element at a specific index
at :: proc(l: ^List($T), index: int) -> (T, bool) {
	if l == nil {
		return {}, false
	}
	if index == 0 {
		return l.head, true
	}
	return at(l.tail, index - 1)
}

// Append an element to the end of a list
append_list :: proc(l: ^List($T), el: T, allocator := context.allocator) -> ^List(T) {
	copy := copy_list(l, allocator)

	if copy == nil {
		return init(el, allocator)
	}

	curr := copy
	for curr.tail != nil {
		curr = curr.tail
	}

	new_node := new(List(T), allocator)
	new_node.head = el
	new_node.tail = nil
	curr.tail = new_node

	return copy
}

// Take the first n elements from a list
take :: proc(l: ^List($T), n: int, allocator := context.allocator) -> ^List(T) {
	if l == nil || n <= 0 {
		return nil
	}

	result := new(List(T), allocator)
	result.head = l.head
	result.tail = nil

	curr := result
	src := l.tail
	count := 1

	for src != nil && count < n {
		node := new(List(T), allocator)
		node.head = src.head
		node.tail = nil

		curr.tail = node
		curr = node
		src = src.tail
		count += 1
	}

	return result
}

// Drop the first n elements from a list
drop :: proc(l: ^List($T), n: int, allocator := context.allocator) -> ^List(T) {
	if l == nil {
		return nil
	}

	curr := l
	count := 0

	for curr != nil && count < n {
		curr = curr.tail
		count += 1
	}

	return copy_list(curr, allocator)
}
