package list

import "core:fmt"

main :: proc() {
	fmt.println("=== Functional List Examples ===\n")

	// Example 1: Basic list creation and operations
	fmt.println("1. Basic List Creation:")
	list1 := init(42)
	fmt.print("   Single element list: ")
	print(list1)
	fmt.printf("   Length: %d, Head: %d\n", length(list1), head(list1))
	fmt.printf("   Is empty: %t\n\n", is_empty(list1))

	// Example 2: Cons operations
	fmt.println("2. Cons Operations:")
	list2 := cons(list1, 10)
	list3 := cons(list2, 5)
	fmt.print("   After adding 10 and 5 to front: ")
	print(list3)

	// Adding multiple elements at once
	numbers := []int{1, 2, 3}
	list4 := cons(list3, numbers)
	fmt.print("   After adding array [1,2,3]: ")
	print(list4)
	fmt.println()

	// Example 3: List from array conversion
	fmt.println("3. Array Conversion:")
	arr := []int{10, 20, 30, 40, 50}
	list_from_arr := from_array(arr)
	fmt.print("   List from array [10,20,30,40,50]: ")
	print(list_from_arr)

	converted_back := to_array(list_from_arr)
	fmt.print("   Back to array: ")
	fmt.println(converted_back)
	fmt.println()

	// Example 4: List operations
	fmt.println("4. List Operations:")
	test_list := from_array([]int{1, 2, 3, 4, 5, 6, 7, 8, 9, 10})
	fmt.print("   Original list: ")
	print(test_list)

	// Member check
	fmt.printf("   Is 5 a member: %t\n", member(5, test_list))
	fmt.printf("   Is 15 a member: %t\n", member(15, test_list))

	// Accessing elements
	if val, ok := at(test_list, 3); ok {
		fmt.printf("   Element at index 3: %d\n", val)
	}

	// Take and drop
	first_five := take(test_list, 5)
	fmt.print("   First 5 elements: ")
	print(first_five)

	last_five := drop(test_list, 5)
	fmt.print("   After dropping first 5: ")
	print(last_five)
	fmt.println()

	// Example 5: Higher-order functions
	fmt.println("5. Higher-Order Functions:")

	// Map function
	double := proc(x: int) -> int { return x * 2 }
	doubled_list := map_list(test_list, double)
	fmt.print("   Original: ")
	print(test_list)
	fmt.print("   Doubled:  ")
	print(doubled_list)

	// Filter function
	is_even := proc(x: int) -> bool { return x % 2 == 0 }
	evens := filter(test_list, is_even)
	fmt.print("   Even numbers only: ")
	print(evens)

	// Fold operations
	sum_func := proc(acc: int, x: int) -> int { return acc + x }
	total := foldl(test_list, 0, sum_func)
	fmt.printf("   Sum of all elements: %d\n", total)

	product_func := proc(x: int, acc: int) -> int { return acc * x }
	product := foldr(test_list, 1, product_func)
	fmt.printf("   Product of all elements: %d\n", product)
	fmt.println()

	// Example 6: List concatenation and reversal
	fmt.println("6. List Manipulation:")
	list_a := from_array([]int{1, 2, 3})
	list_b := from_array([]int{4, 5, 6})

	fmt.print("   List A: ")
	print(list_a)
	fmt.print("   List B: ")
	print(list_b)

	concatenated := cons(list_a, list_b)
	fmt.print("   Concatenated: ")
	print(concatenated)

	reversed := reverse(concatenated)
	fmt.print("   Reversed: ")
	print(reversed)
	fmt.println()

	// Example 7: Append operation
	fmt.println("7. Append Operation:")
	small_list := from_array([]int{1, 2, 3})
	fmt.print("   Original: ")
	print(small_list)

	appended := append_list(small_list, 999)
	fmt.print("   After appending 999: ")
	print(appended)
	fmt.println()

	// Example 8: Working with different types
	fmt.println("8. Different Data Types:")

	// String list
	string_list := from_array([]string{"hello", "functional", "world"})
	fmt.print("   String list: ")
	print(string_list)

	// Boolean list
	bool_list := from_array([]bool{true, false, true, true})
	fmt.print("   Boolean list: ")
	print(bool_list)

	// Float list
	float_list := from_array([]f32{3.14, 2.71, 1.41})
	fmt.print("   Float list: ")
	print(float_list)
	fmt.println()

	// Example 9: Functional programming patterns
	fmt.println("9. Functional Programming Patterns:")

	// Chain operations
	result := from_array([]int{1, 2, 3, 4, 5, 6, 7, 8, 9, 10})

	// Filter even numbers, double them, then take first 3
	is_even_pred := proc(x: int) -> bool { return x % 2 == 0 }
	double_map := proc(x: int) -> int { return x * 2 }

	evens_only := filter(result, is_even_pred)
	fmt.print("   Even numbers: ")
	print(evens_only)

	doubled_evens := map_list(evens_only, double_map)
	fmt.print("   Doubled evens: ")
	print(doubled_evens)

	first_three := take(doubled_evens, 3)
	fmt.print("   First 3 doubled evens: ")
	print(first_three)
	fmt.println()

	// Clean up memory - only destroy lists that don't share nodes
	// Note: In functional lists, cons operations create new nodes but may share tails
	// We only destroy the outermost lists to avoid double-free errors

	destroy(list4)  // This will clean up the chain list4 -> list3 -> list2 -> list1
	destroy(list_from_arr)
	destroy(test_list)
	destroy(doubled_list)
	destroy(evens)
	destroy(first_five)
	destroy(last_five)

	destroy(list_b)  // Destroy list_b first since concatenated shares it
	destroy(concatenated)
	destroy(reversed)

	destroy(small_list)
	destroy(appended)
	destroy(string_list)
	destroy(bool_list)
	destroy(float_list)

	destroy(result)
	destroy(evens_only)
	destroy(doubled_evens)
	destroy(first_three)

	fmt.println("All examples completed!")
}
