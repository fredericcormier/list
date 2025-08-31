package list

import "core:mem"
import "core:testing"

setup_test_arena :: proc(arena_mem: []byte) -> mem.Arena {
	arena: mem.Arena
	mem.arena_init(&arena, arena_mem)
	return arena
}

@(test)
test_simple_init :: proc(t: ^testing.T) {
	arena_mem: [1 * mem.Kilobyte]byte
	arena := setup_test_arena(arena_mem[:])
	context.allocator = mem.arena_allocator(&arena)

	l := init(1)
	testing.expect(t, l != nil, "List should not be nil after init")
}

@(test)
test_empty_list :: proc(t: ^testing.T) {
	arena_mem: [1 * mem.Kilobyte]byte
	arena := setup_test_arena(arena_mem[:])
	context.allocator = mem.arena_allocator(&arena)

	l: ^List(int) = nil
	testing.expect(t, is_empty(l) == true, "is_empty on nil list")
	testing.expect(t, length(l) == 0, "length on nil list")
	testing.expect(t, to_array(l) == nil, "to_array on nil list")
}

@(test)
test_single_element_list :: proc(t: ^testing.T) {
	arena_mem: [1 * mem.Kilobyte]byte
	arena := setup_test_arena(arena_mem[:])
	context.allocator = mem.arena_allocator(&arena)

	l := init(1)
	testing.expect(t, is_empty(l) == false, "is_empty on single element list")
	testing.expect(t, length(l) == 1, "length on single element list")
	testing.expect(t, head(l) == 1, "head on single element list")
	testing.expect(t, tail(l) == nil, "tail on single element list")
	arr := to_array(l)
	testing.expect(t, len(arr) == 1, "to_array on single element list")
	testing.expect(t, arr[0] == 1, "to_array on single element list")
}

@(test)
test_cons_list_with_empty :: proc(t: ^testing.T) {
	arena_mem: [1 * mem.Kilobyte]byte
	arena := setup_test_arena(arena_mem[:])
	context.allocator = mem.arena_allocator(&arena)

	l1 := from_array([]int{1, 2, 3})
	l2: ^List(int) = nil

	l3 := cons_list(l1, l2)
	testing.expect(t, length(l3) == 3, "cons_list with empty list")

	l4 := cons_list(l2, l1)
	testing.expect(t, length(l4) == 3, "cons_list with empty list")
}

@(test)
test_take_drop_gt_len :: proc(t: ^testing.T) {
	arena_mem: [1 * mem.Kilobyte]byte
	arena := setup_test_arena(arena_mem[:])
	context.allocator = mem.arena_allocator(&arena)

	l := from_array([]int{1, 2, 3})

	t1 := take(l, 5)
	testing.expect(t, length(t1) == 3, "take with n > length")

	d1 := drop(l, 5)
	testing.expect(t, is_empty(d1) == true, "drop with n > length")
}

@(test)
test_at_out_of_bounds :: proc(t: ^testing.T) {
	arena_mem: [1 * mem.Kilobyte]byte
	arena := setup_test_arena(arena_mem[:])
	context.allocator = mem.arena_allocator(&arena)

	l := from_array([]int{1, 2, 3})

	_, ok := at(l, 5)
	testing.expect(t, ok == false, "at with index out of bounds")
}

@(test)
test_from_to_array_empty :: proc(t: ^testing.T) {
	arena_mem: [1 * mem.Kilobyte]byte
	arena := setup_test_arena(arena_mem[:])
	context.allocator = mem.arena_allocator(&arena)

	arr: []int = nil
	l := from_array(arr)
	testing.expect(t, is_empty(l) == true, "from_array with empty array")

	arr2 := to_array(l)
	testing.expect(t, arr2 == nil, "to_array on empty list")
}

@(test)
test_reverse_empty_list :: proc(t: ^testing.T) {
	arena_mem: [1 * mem.Kilobyte]byte
	arena := setup_test_arena(arena_mem[:])
	context.allocator = mem.arena_allocator(&arena)

	l: ^List(int) = nil
	rev := reverse(l)
	testing.expect(t, is_empty(rev) == true, "reverse empty list")
}

@(test)
test_reverse_single_element_list :: proc(t: ^testing.T) {
	arena_mem: [1 * mem.Kilobyte]byte
	arena := setup_test_arena(arena_mem[:])
	context.allocator = mem.arena_allocator(&arena)

	l := init(1)
	rev := reverse(l)
	testing.expect(t, length(rev) == 1, "reverse single element list")
	testing.expect(t, head(rev) == 1, "reverse single element list")
}

@(test)
test_map_empty_list :: proc(t: ^testing.T) {
	arena_mem: [1 * mem.Kilobyte]byte
	arena := setup_test_arena(arena_mem[:])
	context.allocator = mem.arena_allocator(&arena)

	l: ^List(int) = nil
	double :: proc(x: int) -> int {return x * 2}
	mapped := map_list(l, double)
	testing.expect(t, is_empty(mapped) == true, "map empty list")
}

@(test)
test_filter_empty_list :: proc(t: ^testing.T) {
	arena_mem: [1 * mem.Kilobyte]byte
	arena := setup_test_arena(arena_mem[:])
	context.allocator = mem.arena_allocator(&arena)

	l: ^List(int) = nil
	is_even :: proc(x: int) -> bool {return x % 2 == 0}
	filtered := filter(l, is_even)
	testing.expect(t, is_empty(filtered) == true, "filter empty list")
}

@(test)
test_foldl_empty_list :: proc(t: ^testing.T) {
	arena_mem: [1 * mem.Kilobyte]byte
	arena := setup_test_arena(arena_mem[:])
	context.allocator = mem.arena_allocator(&arena)

	l: ^List(int) = nil
	sum :: proc(acc, x: int) -> int {return acc + x}
	result := foldl(l, 0, sum)
	testing.expect(t, result == 0, "foldl empty list")
}

@(test)
test_foldr_empty_list :: proc(t: ^testing.T) {
	arena_mem: [1 * mem.Kilobyte]byte
	arena := setup_test_arena(arena_mem[:])
	context.allocator = mem.arena_allocator(&arena)

	l: ^List(int) = nil
	sum :: proc(x, acc: int) -> int {return acc + x}
	result := foldr(l, 0, sum)
	testing.expect(t, result == 0, "foldr empty list")
}

@(test)
test_at_first_element :: proc(t: ^testing.T) {
	arena_mem: [1 * mem.Kilobyte]byte
	arena := setup_test_arena(arena_mem[:])
	context.allocator = mem.arena_allocator(&arena)

	l := from_array([]int{1, 2, 3})
	val, ok := at(l, 0)
	testing.expect(t, ok == true, "at first element")
	testing.expect(t, val == 1, "at first element")
}

@(test)
test_at_last_element :: proc(t: ^testing.T) {
	arena_mem: [1 * mem.Kilobyte]byte
	arena := setup_test_arena(arena_mem[:])
	context.allocator = mem.arena_allocator(&arena)

	l := from_array([]int{1, 2, 3})
	val, ok := at(l, 2)
	testing.expect(t, ok == true, "at last element")
	testing.expect(t, val == 3, "at last element")
}

@(test)
test_append_to_empty_list :: proc(t: ^testing.T) {
	arena_mem: [1 * mem.Kilobyte]byte
	arena := setup_test_arena(arena_mem[:])
	context.allocator = mem.arena_allocator(&arena)

	l: ^List(int) = nil
	appended := append_list(l, 1)
	testing.expect(t, length(appended) == 1, "append to empty list")
	testing.expect(t, head(appended) == 1, "append to empty list")
}

@(test)
test_take_zero :: proc(t: ^testing.T) {
	arena_mem: [1 * mem.Kilobyte]byte
	arena := setup_test_arena(arena_mem[:])
	context.allocator = mem.arena_allocator(&arena)

	l := from_array([]int{1, 2, 3})
	taken := take(l, 0)
	testing.expect(t, is_empty(taken) == true, "take zero")
}
