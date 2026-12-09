import gleam/option.{type Option, None}

pub type Color {
  Red
  Black
}

pub type Node {
  Node(
    key: Int,
    count: Int,
    color: Color,
    left: Option(Node),
    right: Option(Node),
  )
}

pub opaque type RbTree {
  RbTree(root: Option(Node))
}

pub fn quick_sort(_arr: Option(List(Int))) -> Option(List(Int)) {
  None
}

pub fn merge_sort(_arr: Option(List(Int))) -> Option(List(Int)) {
  None
}

pub fn heap_sort(_arr: Option(List(Int))) -> Option(List(Int)) {
  None
}

pub fn red_black_tree_sort(_arr: Option(List(Int))) -> Option(List(Int)) {
  None
}

/// Builds a max-heap for inspection; absent input returns `None`.
pub fn heap_build(_arr: Option(List(Int))) -> Option(List(Int)) {
  None
}

/// Extracts one maximum; `active` must be between 2 and the sequence length.
/// Absent input or an invalid active length returns `None`.
pub fn heap_extract_step(
  _arr: Option(List(Int)),
  _active: Int,
) -> Option(List(Int)) {
  None
}

pub fn rb_empty() -> RbTree {
  RbTree(None)
}

pub fn rb_insert(tree: RbTree, _value: Int) -> RbTree {
  tree
}

pub fn rb_to_sequence(_tree: RbTree) -> List(Int) {
  []
}

/// Returns an immutable structural snapshot for invariant checks.
pub fn rb_root(_tree: RbTree) -> Option(Node) {
  None
}
