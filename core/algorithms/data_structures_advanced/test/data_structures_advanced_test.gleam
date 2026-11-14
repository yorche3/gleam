import data_structures_advanced as dsa
import gleam/list
import gleam/option.{None, Some}
import gleeunit

pub fn main() -> Nil {
  gleeunit.main()
}

// ---------------------------------------------------------------------------
// TreeNode
// ---------------------------------------------------------------------------

pub fn tree_node_create_test() {
  let standard_input = dsa.tree_node_new(10)
  let standard_output = 10

  assert dsa.tree_node_value(standard_input) == standard_output
    as "tree node create: get_value should be 10"
}

pub fn tree_node_initial_links_absent_test() {
  let standard_input = dsa.tree_node_new(10)
  let standard_output = None

  assert dsa.tree_node_left(standard_input) == standard_output
    as "tree node initial links: get_left should be absent"
  assert dsa.tree_node_right(standard_input) == standard_output
    as "tree node initial links: get_right should be absent"
}

pub fn tree_node_link_two_children_test() {
  let left_input = dsa.tree_node_new(20)
  let right_input = dsa.tree_node_new(30)
  let parent =
    dsa.tree_node_new(10)
    |> dsa.tree_node_with_left(Some(left_input))
    |> dsa.tree_node_with_right(Some(right_input))

  assert dsa.tree_node_left(parent) == Some(left_input)
    as "tree node link children: get_left should be the node with 20"
  assert dsa.tree_node_right(parent) == Some(right_input)
    as "tree node link children: get_right should be the node with 30"
  assert option.map(dsa.tree_node_left(parent), dsa.tree_node_value) == Some(20)
    as "tree node link children: left value should be 20"
  assert option.map(dsa.tree_node_right(parent), dsa.tree_node_value)
    == Some(30)
    as "tree node link children: right value should be 30"
}

pub fn tree_node_traverse_each_link_test() {
  let parent =
    dsa.tree_node_new(10)
    |> dsa.tree_node_with_left(Some(dsa.tree_node_new(20)))
    |> dsa.tree_node_with_right(Some(dsa.tree_node_new(30)))
  let left_output = 20
  let right_output = 30

  let assert Some(left) = dsa.tree_node_left(parent)
    as "tree node traverse: left child should exist"
  let assert Some(right) = dsa.tree_node_right(parent)
    as "tree node traverse: right child should exist"

  assert dsa.tree_node_value(left) == left_output
    as "tree node traverse: left leads to 20"
  assert dsa.tree_node_value(right) == right_output
    as "tree node traverse: right leads to 30"
  assert dsa.tree_node_left(left) == None
    as "tree node traverse: left child's left link should be absent"
  assert dsa.tree_node_right(left) == None
    as "tree node traverse: left child's right link should be absent"
  assert dsa.tree_node_left(right) == None
    as "tree node traverse: right child's left link should be absent"
  assert dsa.tree_node_right(right) == None
    as "tree node traverse: right child's right link should be absent"
}

pub fn tree_node_unlink_children_test() {
  let left_input = dsa.tree_node_new(20)
  let right_input = dsa.tree_node_new(30)
  let linked =
    dsa.tree_node_new(10)
    |> dsa.tree_node_with_left(Some(left_input))
    |> dsa.tree_node_with_right(Some(right_input))

  let left_cleared = dsa.tree_node_with_left(linked, None)
  assert dsa.tree_node_left(left_cleared) == None
    as "tree node unlink: clearing left should leave left absent"
  assert dsa.tree_node_value(left_cleared) == 10
    as "tree node unlink: clearing left should keep value 10"
  assert dsa.tree_node_right(left_cleared) == Some(right_input)
    as "tree node unlink: clearing left should keep right child 30"

  let both_cleared = dsa.tree_node_with_right(left_cleared, None)
  assert dsa.tree_node_left(both_cleared) == None
    as "tree node unlink: clearing right should leave left absent"
  assert dsa.tree_node_right(both_cleared) == None
    as "tree node unlink: clearing right should leave right absent"
  assert dsa.tree_node_value(both_cleared) == 10
    as "tree node unlink: clearing right should keep value 10"
}

pub fn tree_node_immutable_adaptation_test() {
  let original = dsa.tree_node_new(10)
  let child_input = dsa.tree_node_new(20)

  let updated = dsa.tree_node_with_left(original, Some(child_input))

  assert dsa.tree_node_left(updated) == Some(child_input)
    as "tree node immutable: set_left should return a node with the link"
  assert dsa.tree_node_left(original) == None
    as "tree node immutable: the original should not change"
  assert dsa.tree_node_right(original) == None
    as "tree node immutable: the original right link should stay absent"
}

// ---------------------------------------------------------------------------
// BinaryTree
// ---------------------------------------------------------------------------

fn tree_of(values: List(Int)) -> dsa.BinaryTree {
  list.fold(values, dsa.binary_tree_new(), dsa.binary_tree_insert)
}

fn assert_tree(
  case_name: String,
  tree: dsa.BinaryTree,
  present_output: List(Int),
  absent_output: List(Int),
  size_output: Int,
) {
  assert dsa.binary_tree_size(tree) == size_output
    as {
      "binary tree " <> case_name <> ": size should match the expected count"
    }
  assert dsa.binary_tree_is_empty(tree) == { size_output == 0 }
    as { "binary tree " <> case_name <> ": is_empty should match the size" }
  list.each(present_output, fn(value) {
    assert dsa.binary_tree_contains(tree, value)
      as {
        "binary tree "
        <> case_name
        <> ": contains should succeed for a present value"
      }
  })
  list.each(absent_output, fn(value) {
    assert !dsa.binary_tree_contains(tree, value)
      as {
        "binary tree "
        <> case_name
        <> ": contains should fail for an absent value"
      }
  })
}

pub fn binary_tree_create_empty_test() {
  let standard_input = dsa.binary_tree_new()

  assert_tree("create empty", standard_input, [], [50], 0)
  assert dsa.binary_tree_is_empty(standard_input)
    as "binary tree create empty: is_empty should be true"
}

pub fn binary_tree_insert_root_test() {
  let standard_input = [50]

  assert_tree("insert root", tree_of(standard_input), [50], [], 1)
}

pub fn binary_tree_insert_lower_and_higher_test() {
  let standard_input = [50, 30, 70]

  assert_tree("lower and higher", tree_of(standard_input), [50, 30, 70], [], 3)
}

pub fn binary_tree_multilevel_branches_test() {
  let standard_input = [50, 30, 70, 20, 40]

  assert_tree(
    "multilevel branches",
    tree_of(standard_input),
    [50, 30, 70, 20, 40],
    [],
    5,
  )
}

pub fn binary_tree_missing_value_test() {
  let standard_input = [50]
  let tree = tree_of(standard_input)

  assert !dsa.binary_tree_contains(tree, 99)
    as "binary tree missing value: contains(99) should fail"
  assert_tree("missing value", tree, [50], [99], 1)
}

pub fn binary_tree_idempotent_duplicate_test() {
  let standard_input = [50, 30, 70, 30]

  assert_tree(
    "idempotent duplicate",
    tree_of(standard_input),
    [50, 30, 70],
    [],
    3,
  )
}

pub fn binary_tree_ordered_insertions_test() {
  let standard_input = [20, 30, 40, 50, 70]

  assert_tree(
    "ordered insertions",
    tree_of(standard_input),
    [20, 30, 40, 50, 70],
    [99],
    5,
  )
}

// ---------------------------------------------------------------------------
// Graph
// ---------------------------------------------------------------------------

fn graph_of(labels: List(Int)) -> dsa.Graph {
  list.fold(labels, dsa.graph_new(), dsa.graph_add_vertex)
}

fn add_edge_ok(
  case_name: String,
  graph: dsa.Graph,
  u: Int,
  v: Int,
) -> dsa.Graph {
  let #(added_output, result) = dsa.graph_add_edge(graph, u, v)
  assert added_output
    as { "graph " <> case_name <> ": add_edge should succeed" }
  result
}

fn assert_counts(
  case_name: String,
  graph: dsa.Graph,
  vertices_output: Int,
  edges_output: Int,
) {
  assert dsa.graph_vertex_count(graph) == vertices_output
    as { "graph " <> case_name <> ": vertex_count should match" }
  assert dsa.graph_edge_count(graph) == edges_output
    as { "graph " <> case_name <> ": edge_count should match" }
  assert dsa.graph_is_empty(graph) == { vertices_output == 0 }
    as { "graph " <> case_name <> ": is_empty should match the vertex count" }
}

pub fn graph_create_empty_test() {
  let standard_input = dsa.graph_new()

  assert_counts("create empty", standard_input, 0, 0)
  assert dsa.graph_is_empty(standard_input)
    as "graph create empty: is_empty should be true"
  assert !dsa.graph_has_edge(standard_input, 10, 30)
    as "graph create empty: has_edge(10,30) should fail"
  assert dsa.graph_get_neighbors(standard_input, 10) == None
    as "graph create empty: get_neighbors(10) should fail"
}

pub fn graph_isolated_vertex_test() {
  let standard_input = graph_of([10])

  assert_counts("isolated vertex", standard_input, 1, 0)
  assert !dsa.graph_is_empty(standard_input)
    as "graph isolated vertex: should not be empty"
  assert dsa.graph_get_neighbors(standard_input, 10) == Some([])
    as "graph isolated vertex: neighbours of 10 should be empty"
}

pub fn graph_nonconsecutive_directed_edge_test() {
  let graph = add_edge_ok("directed edge", graph_of([10, 70]), 10, 70)

  assert dsa.graph_has_edge(graph, 10, 70)
    as "graph directed edge: has_edge(10,70) should succeed"
  assert !dsa.graph_has_edge(graph, 70, 10)
    as "graph directed edge: has_edge(70,10) should fail"
  assert_counts("directed edge", graph, 2, 1)
}

pub fn graph_duplicate_vertex_preserves_adjacency_test() {
  let graph = add_edge_ok("duplicate vertex", graph_of([10, 30]), 10, 30)
  let graph = dsa.graph_add_vertex(graph, 10)

  assert_counts("duplicate vertex", graph, 2, 1)
  assert dsa.graph_get_neighbors(graph, 10) == Some([30])
    as "graph duplicate vertex: neighbours of 10 should be [30]"
}

pub fn graph_duplicate_edge_test() {
  let graph = add_edge_ok("duplicate edge", graph_of([10, 30]), 10, 30)
  let graph = add_edge_ok("duplicate edge", graph, 10, 30)

  assert_counts("duplicate edge", graph, 2, 1)
  assert dsa.graph_get_neighbors(graph, 10) == Some([30])
    as "graph duplicate edge: neighbours of 10 should be [30]"
}

pub fn graph_missing_endpoint_without_mutation_test() {
  let graph = add_edge_ok("missing endpoint", graph_of([10, 30]), 10, 30)
  let attempts = [#(10, 99), #(99, 10), #(98, 99), #(99, 99)]

  let final =
    list.fold(attempts, graph, fn(current, attempt) {
      let #(u, v) = attempt
      let #(added_output, result) = dsa.graph_add_edge(current, u, v)
      assert !added_output
        as "graph missing endpoint: add_edge with a missing endpoint should fail"
      result
    })

  assert_counts("missing endpoint", final, 2, 1)
  assert dsa.graph_get_neighbors(final, 10) == Some([30])
    as "graph missing endpoint: neighbours of 10 should stay [30]"
  assert dsa.graph_get_neighbors(final, 30) == Some([])
    as "graph missing endpoint: neighbours of 30 should stay empty"
  list.each(attempts, fn(attempt) {
    let #(u, v) = attempt
    assert !dsa.graph_has_edge(final, u, v)
      as "graph missing endpoint: attempted edge should remain absent"
  })
  assert dsa.graph_get_neighbors(final, 98) == None
    as "graph missing endpoint: get_neighbors(98) should fail"
  assert dsa.graph_get_neighbors(final, 99) == None
    as "graph missing endpoint: get_neighbors(99) should fail"
}

pub fn graph_sorted_neighbours_and_counts_test() {
  let graph =
    [#(10, 70), #(10, 30), #(10, 50), #(30, 50)]
    |> list.fold(graph_of([10, 30, 50, 70]), fn(current, edge) {
      add_edge_ok("sorted neighbours", current, edge.0, edge.1)
    })

  assert dsa.graph_get_neighbors(graph, 10) == Some([30, 50, 70])
    as "graph sorted neighbours: neighbours of 10 should be [30,50,70]"
  assert dsa.graph_get_neighbors(graph, 30) == Some([50])
    as "graph sorted neighbours: neighbours of 30 should be [50]"
  assert dsa.graph_get_neighbors(graph, 50) == Some([])
    as "graph sorted neighbours: neighbours of 50 should be empty"
  assert dsa.graph_get_neighbors(graph, 70) == Some([])
    as "graph sorted neighbours: neighbours of 70 should be empty"
  assert_counts("sorted neighbours", graph, 4, 4)
}

pub fn graph_missing_edge_query_test() {
  let standard_input = graph_of([10, 30])

  assert !dsa.graph_has_edge(standard_input, 10, 30)
    as "graph missing edge: has_edge(10,30) should fail"
  assert_counts("missing edge", standard_input, 2, 0)
  assert !dsa.graph_is_empty(standard_input)
    as "graph missing edge: should not be empty"
}

pub fn graph_neighbours_of_missing_vertex_test() {
  let standard_input = graph_of([10])

  assert dsa.graph_get_neighbors(standard_input, 99) == None
    as "graph missing vertex: get_neighbors(99) should fail"
  assert dsa.graph_get_neighbors(standard_input, 99)
    != dsa.graph_get_neighbors(standard_input, 10)
    as "graph missing vertex: failure should differ from empty neighbours of 10"
  assert_counts("missing vertex", standard_input, 1, 0)
}

pub fn graph_self_loop_and_duplicate_test() {
  let graph = add_edge_ok("self-loop", graph_of([10]), 10, 10)
  let graph = add_edge_ok("self-loop", graph, 10, 10)

  assert dsa.graph_has_edge(graph, 10, 10)
    as "graph self-loop: has_edge(10,10) should succeed"
  assert dsa.graph_get_neighbors(graph, 10) == Some([10])
    as "graph self-loop: neighbours of 10 should be [10]"
  assert_counts("self-loop", graph, 1, 1)
}

// Neighbour lists are immutable in Gleam: the "modify a returned copy" step
// is not representable, so isolation is checked through the saved result.
pub fn graph_neighbour_result_isolation_test() {
  let graph = add_edge_ok("isolation", graph_of([10, 30, 50]), 10, 30)
  let saved_output = dsa.graph_get_neighbors(graph, 10)
  let graph = add_edge_ok("isolation", graph, 10, 50)

  assert saved_output == Some([30])
    as "graph isolation: saved neighbours should remain [30]"
  assert dsa.graph_get_neighbors(graph, 10) == Some([30, 50])
    as "graph isolation: fresh query should be [30,50]"
  assert_counts("isolation", graph, 3, 2)
}
