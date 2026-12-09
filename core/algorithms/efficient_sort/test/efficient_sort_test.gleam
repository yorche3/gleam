import efficient_sort.{type Node, type RbTree, Black, Red}
import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleeunit

pub fn main() -> Nil {
  gleeunit.main()
}

type SortCase {
  SortCase(name: String, standard_input: List(Int), standard_output: List(Int))
}

fn sort_cases() -> List(SortCase) {
  [
    SortCase("unordered sequence", [12, 11, 13, 5, 6, 7], [5, 6, 7, 11, 12, 13]),
    SortCase("sequence with duplicates", [4, 10, 3, 5, 1, 4], [
      1,
      3,
      4,
      4,
      5,
      10,
    ]),
    SortCase("all equal", [5, 5, 5], [5, 5, 5]),
    SortCase("ascending", [1, 2, 3, 4, 5], [1, 2, 3, 4, 5]),
    SortCase("reverse-ordered sequence", [9, 8, 7, 6, 5, 4], [4, 5, 6, 7, 8, 9]),
    SortCase("odd sized sequence", [3, 1, 2], [1, 2, 3]),
    SortCase("even sized sequence", [4, 2, 1, 3], [1, 2, 3, 4]),
    SortCase("sequence with negatives", [0, -5, 7, -2, 3], [-5, -2, 0, 3, 7]),
    SortCase("two elements descending", [2, 1], [1, 2]),
    SortCase("two elements ascending", [1, 2], [1, 2]),
    SortCase("two elements equal", [1, 1], [1, 1]),
    SortCase("repeated negatives", [-1, 0, -1], [-1, -1, 0]),
    SortCase("single element", [1], [1]),
    SortCase("empty sequence", [], []),
  ]
}

fn run_sort_cases(
  sort_name: String,
  sort: fn(Option(List(Int))) -> Option(List(Int)),
) {
  list.each(sort_cases(), fn(case_) {
    let input_copy = case_.standard_input
    let output = sort(Some(input_copy))
    assert output == Some(case_.standard_output)
      as { sort_name <> " should sort " <> case_.name }
    assert list.length(option.unwrap(output, [-99]))
      == list.length(case_.standard_input)
      as { sort_name <> " should preserve length for " <> case_.name }
    assert input_copy == case_.standard_input
      as { sort_name <> " should leave the input value of " <> case_.name }
  })

  let absent_output = sort(None)
  assert absent_output == None
    as { sort_name <> " should return absent for absent input" }
  assert sort(Some([])) != None
    as { sort_name <> " should distinguish empty from absent" }
  assert sort(Some([0])) == Some([0])
    as { sort_name <> " should keep [0] distinct from absent" }
  assert sort(Some([-1])) == Some([-1])
    as { sort_name <> " should keep [-1] distinct from absent" }
}

pub fn quick_sort_test() {
  run_sort_cases("quick_sort", efficient_sort.quick_sort)
}

pub fn merge_sort_test() {
  run_sort_cases("merge_sort", efficient_sort.merge_sort)
}

pub fn heap_sort_test() {
  run_sort_cases("heap_sort", efficient_sort.heap_sort)
}

pub fn red_black_tree_sort_test() {
  run_sort_cases("red_black_tree_sort", efficient_sort.red_black_tree_sort)
}

// Heap inspection helpers

fn at(items: List(Int), index: Int) -> Int {
  case list.drop(items, index) {
    [value, ..] -> value
    [] -> panic as "index out of range"
  }
}

fn is_max_heap(items: List(Int), active: Int) -> Bool {
  int.range(from: 0, to: active, with: [], run: list.prepend)
  |> list.all(fn(parent) {
    let left = 2 * parent + 1
    let right = left + 1
    { left >= active || at(items, parent) >= at(items, left) }
    && { right >= active || at(items, parent) >= at(items, right) }
  })
}

fn is_sorted(items: List(Int)) -> Bool {
  case items {
    [first, second, ..rest] -> first <= second && is_sorted([second, ..rest])
    _ -> True
  }
}

fn same_frequencies(left: List(Int), right: List(Int)) -> Bool {
  list.sort(left, int.compare) == list.sort(right, int.compare)
}

fn heap_inputs() -> List(#(String, List(Int))) {
  [
    #("odd sized heap", [12, 11, 13, 5, 6, 7, 1]),
    #("even sized heap", [4, 10, 3, 5, 1, 4]),
    #("heap with negatives", [0, -5, 7, -2, 3, -5]),
    #("reverse-ordered heap", [9, 8, 7, 6, 5, 4]),
    #("two elements heap", [1, 2]),
  ]
}

pub fn heap_build_test() {
  list.each(heap_inputs(), fn(item) {
    let #(name, standard_input) = item
    let assert Some(built) = efficient_sort.heap_build(Some(standard_input))
    assert is_max_heap(built, list.length(built))
      as { name <> " should satisfy parent >= children after build" }
    assert same_frequencies(built, standard_input)
      as { name <> " should keep frequencies after build" }
  })
  assert efficient_sort.heap_build(None) == None
    as "heap_build should return absent for absent input"
}

pub fn heap_extract_step_test() {
  list.each(heap_inputs(), fn(item) {
    let #(name, standard_input) = item
    let size = list.length(standard_input)
    let assert Some(built) = efficient_sort.heap_build(Some(standard_input))
    let _ =
      list.fold(
        list.reverse(int.range(from: size, to: 1, with: [], run: list.prepend)),
        built,
        fn(current, active) {
          let step_name = name <> " at active " <> int.to_string(active)
          let assert Some(next) =
            efficient_sort.heap_extract_step(Some(current), active)
          let prefix = list.take(next, active - 1)
          let suffix = list.drop(next, active - 1)
          assert is_max_heap(next, active - 1)
            as { step_name <> " should keep parent >= children in the prefix" }
          assert is_sorted(suffix)
            as { step_name <> " should keep a sorted suffix" }
          assert list.all(prefix, fn(value) { value <= at(suffix, 0) })
            as { step_name <> " should keep prefix <= suffix" }
          assert same_frequencies(next, standard_input)
            as { step_name <> " should keep frequencies" }
          next
        },
      )
    Nil
  })
}

pub fn heap_extract_step_invalid_test() {
  let assert Some(built) = efficient_sort.heap_build(Some([3, 1, 2]))
  assert efficient_sort.heap_extract_step(None, 2) == None
    as "heap_extract_step should return absent for absent input"
  assert efficient_sort.heap_extract_step(Some(built), 1) == None
    as "heap_extract_step should reject active below 2"
  assert efficient_sort.heap_extract_step(Some(built), 4) == None
    as "heap_extract_step should reject active above the length"
  assert efficient_sort.heap_extract_step(Some([]), 2) == None
    as "heap_extract_step should reject active on empty input"
}

// Red-black inspection helpers

fn black_height(
  node: Option(Node),
  lower: Option(Int),
  upper: Option(Int),
) -> Result(Int, String) {
  case node {
    None -> Ok(1)
    Some(current) -> {
      let above_lower = case lower {
        Some(bound) -> current.key > bound
        None -> True
      }
      let below_upper = case upper {
        Some(bound) -> current.key < bound
        None -> True
      }
      case above_lower, below_upper {
        False, _ | _, False ->
          Error("BST order violated at " <> int.to_string(current.key))
        _, _ ->
          case current.count > 0, red_red(current), is_red(current.right) {
            False, _, _ -> Error("non-positive count")
            _, True, _ -> Error("red-red link")
            _, _, True -> Error("red right link")
            _, _, _ ->
              case
                black_height(current.left, lower, Some(current.key)),
                black_height(current.right, Some(current.key), upper)
              {
                Ok(left), Ok(right) if left == right ->
                  Ok(
                    left
                    + case current.color {
                      Black -> 1
                      Red -> 0
                    },
                  )
                Ok(_), Ok(_) -> Error("black height mismatch")
                Error(message), _ | _, Error(message) -> Error(message)
              }
          }
      }
    }
  }
}

fn is_red(node: Option(Node)) -> Bool {
  case node {
    Some(current) -> current.color == Red
    None -> False
  }
}

fn red_red(node: Node) -> Bool {
  node.color == Red && { is_red(node.left) || is_red(node.right) }
}

fn count_sum(node: Option(Node)) -> Int {
  case node {
    None -> 0
    Some(current) ->
      current.count + count_sum(current.left) + count_sum(current.right)
  }
}

fn check_tree(tree: RbTree, inserted: List(Int), name: String) {
  let root = efficient_sort.rb_root(tree)
  assert option.map(root, fn(node) { node.color }) == Some(Black)
    as { name <> " should have a black root" }
  assert result_ok(black_height(root, None, None))
    as { name <> " should satisfy BST, colour and count invariants" }
  assert count_sum(root) == list.length(inserted)
    as { name <> " should have counts summing to the insertions" }
  assert efficient_sort.rb_to_sequence(tree) == list.sort(inserted, int.compare)
    as { name <> " should emit the in-order sequence" }
}

fn result_ok(result: Result(Int, String)) -> Bool {
  case result {
    Ok(_) -> True
    Error(_) -> False
  }
}

fn tree_cases() -> List(#(String, List(Int))) {
  [
    #("left rotation [1, 2]", [1, 2]),
    #("right rotation and colours [3, 2, 1]", [3, 2, 1]),
    #("combined rotations [3, 1, 2]", [3, 1, 2]),
    #("propagation [1..7]", [1, 2, 3, 4, 5, 6, 7]),
    #("reverse propagation [7..1]", [7, 6, 5, 4, 3, 2, 1]),
    #("counts [2, 2, 1, 3, 2]", [2, 2, 1, 3, 2]),
  ]
}

pub fn rb_empty_test() {
  let tree = efficient_sort.rb_empty()
  assert efficient_sort.rb_root(tree) == None as "rb_empty should have no root"
  assert efficient_sort.rb_to_sequence(tree) == []
    as "rb_empty should emit an empty sequence"
}

pub fn rb_insert_invariants_test() {
  list.each(tree_cases(), fn(item) {
    let #(name, values) = item
    let _ =
      list.fold(values, #(efficient_sort.rb_empty(), []), fn(state, value) {
        let #(tree, inserted) = state
        let next_inserted = list.append(inserted, [value])
        let next_tree = efficient_sort.rb_insert(tree, value)
        check_tree(
          next_tree,
          next_inserted,
          name <> " after inserting " <> int.to_string(value),
        )
        #(next_tree, next_inserted)
      })
    Nil
  })
}

pub fn rb_insert_persistence_test() {
  let one = efficient_sort.rb_insert(efficient_sort.rb_empty(), 1)
  let _ = efficient_sort.rb_insert(one, 2)
  assert efficient_sort.rb_to_sequence(one) == [1]
    as "rb_insert should not alter the previous tree"
}

pub fn rb_insert_shapes_test() {
  let insert_all = fn(values) {
    list.fold(values, efficient_sort.rb_empty(), efficient_sort.rb_insert)
  }

  let assert Some(root) = efficient_sort.rb_root(insert_all([1, 2]))
  assert root.key == 2 as "a left rotation should make 2 the root of [1, 2]"
  assert root.color == Black as "the root should be black after a left rotation"
  assert root.right == None as "a left rotation should leave no right child"
  let assert Some(left) = root.left
  assert left.key == 1 as "a left rotation should leave 1 as the left child"
  assert left.color == Red
    as "the left child should be red after a left rotation"

  let assert Some(root_321) = efficient_sort.rb_root(insert_all([3, 2, 1]))
  assert root_321.key == 2
    as "a right rotation should make 2 the root of [3, 2, 1]"

  let assert Some(root_312) = efficient_sort.rb_root(insert_all([3, 1, 2]))
  assert root_312.key == 2
    as "combined rotations should make 2 the root of [3, 1, 2]"

  let assert Some(counted) = efficient_sort.rb_root(insert_all([2, 2, 1, 3, 2]))
  assert counted.key == 2 as "inserting duplicates should keep 2 as the root"
  assert counted.count == 3 as "inserting 2 three times should count 3"
}

pub fn heap_build_edges_test() {
  assert efficient_sort.heap_build(Some([])) == Some([])
    as "heap_build should keep the empty sequence present"
  assert efficient_sort.heap_build(Some([7])) == Some([7])
    as "heap_build should keep a singleton sequence"
}
