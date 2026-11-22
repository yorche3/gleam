//// data_structures_advanced.gleam — Árbol binario de búsqueda y grafo dirigido
////
//// Especificación: 07_Data_Structures_Advanced
////
//// Ausencia: `None`. Preguntas: `False`. Contadores: `0`. `graph_add_edge`
//// devuelve `#(Bool, Graph)`: `False` con el mismo grafo si falta un extremo.

import gleam/list
import gleam/option.{type Option, None, Some}

pub type TreeNode {
  TreeNode(value: Int, left: Option(TreeNode), right: Option(TreeNode))
}

pub type BinaryTree {
  BinaryTree(root: Option(TreeNode), count: Int)
}

// Interno a `Graph`: el registro canónico y la adyacencia ordenada.
type GraphNode {
  GraphNode(label: Int, neighbors: List(Int), next_vertex: Option(GraphNode))
}

pub opaque type Graph {
  Graph(vertices: Option(GraphNode), vertex_count: Int, edge_count: Int)
}

// TreeNode

/// Nodo con el valor y enlaces ausentes (`init`).
pub fn tree_node_new(value: Int) -> TreeNode {
  TreeNode(value, None, None)
}

/// Valor del nodo (`get_value`).
pub fn tree_node_value(node: TreeNode) -> Int {
  let TreeNode(value, _, _) = node
  value
}

/// Enlace izquierdo (`get_left`).
pub fn tree_node_left(node: TreeNode) -> Option(TreeNode) {
  let TreeNode(_, left, _) = node
  left
}

/// Enlace derecho (`get_right`).
pub fn tree_node_right(node: TreeNode) -> Option(TreeNode) {
  let TreeNode(_, _, right) = node
  right
}

/// Copia con el enlace izquierdo (`set_left`).
pub fn tree_node_with_left(node: TreeNode, left: Option(TreeNode)) -> TreeNode {
  let TreeNode(value, _, right) = node
  TreeNode(value, left, right)
}

/// Copia con el enlace derecho (`set_right`).
pub fn tree_node_with_right(
  node: TreeNode,
  right: Option(TreeNode),
) -> TreeNode {
  let TreeNode(value, left, _) = node
  TreeNode(value, left, right)
}

// BinaryTree

/// Árbol vacío (`init`).
pub fn binary_tree_new() -> BinaryTree {
  BinaryTree(None, 0)
}

fn insert_node(
  value: Int,
  node: Option(TreeNode),
) -> #(Option(TreeNode), Bool) {
  case node {
    None -> #(Some(tree_node_new(value)), True)
    Some(n) -> {
      let v = tree_node_value(n)
      case value == v {
        True -> #(Some(n), False)
        False ->
          case value < v {
            True -> {
              let #(new_left, grew) = insert_node(value, tree_node_left(n))
              #(Some(tree_node_with_left(n, new_left)), grew)
            }
            False -> {
              let #(new_right, grew) = insert_node(value, tree_node_right(n))
              #(Some(tree_node_with_right(n, new_right)), grew)
            }
          }
      }
    }
  }
}

/// Inserta; un duplicado también es éxito y no crece.
pub fn binary_tree_insert(tree: BinaryTree, value: Int) -> BinaryTree {
  let BinaryTree(root, count) = tree
  let #(new_root, inserted) = insert_node(value, root)
  BinaryTree(new_root, case inserted {
    True -> count + 1
    False -> count
  })
}

fn contains_node(value: Int, node: Option(TreeNode)) -> Bool {
  case node {
    None -> False
    Some(n) -> {
      let v = tree_node_value(n)
      case value == v {
        True -> True
        False ->
          case value < v {
            True -> contains_node(value, tree_node_left(n))
            False -> contains_node(value, tree_node_right(n))
          }
      }
    }
  }
}

/// Pertenencia por la invariante del ABB.
pub fn binary_tree_contains(tree: BinaryTree, value: Int) -> Bool {
  let BinaryTree(root, _) = tree
  contains_node(value, root)
}

pub fn binary_tree_is_empty(tree: BinaryTree) -> Bool {
  let BinaryTree(_, count) = tree
  count == 0
}

pub fn binary_tree_size(tree: BinaryTree) -> Int {
  let BinaryTree(_, size) = tree
  size
}

// Graph

/// Grafo vacío (`init`).
pub fn graph_new() -> Graph {
  Graph(None, 0, 0)
}

fn graph_node_label(node: GraphNode) -> Int {
  let GraphNode(label, _, _) = node
  label
}

fn graph_node_neighbors(node: GraphNode) -> List(Int) {
  let GraphNode(_, neighbors, _) = node
  neighbors
}

fn graph_node_next(node: GraphNode) -> Option(GraphNode) {
  let GraphNode(_, _, next_vertex) = node
  next_vertex
}

fn find_vertex(label: Int, node: Option(GraphNode)) -> Option(GraphNode) {
  case node {
    None -> None
    Some(n) ->
      case label == graph_node_label(n) {
        True -> Some(n)
        False -> find_vertex(label, graph_node_next(n))
      }
  }
}

fn insert_sorted(neighbors: List(Int), value: Int) -> List(Int) {
  case neighbors {
    [] -> [value]
    [first, ..rest] ->
      case value < first {
        True -> [value, ..neighbors]
        False ->
          case value > first {
            True -> [first, ..insert_sorted(rest, value)]
            False -> neighbors
          }
      }
  }
}

fn update_neighbors(
  label: Int,
  new_neighbors: List(Int),
  node: Option(GraphNode),
) -> Option(GraphNode) {
  case node {
    None -> None
    Some(n) ->
      case graph_node_label(n) == label {
        True -> Some(GraphNode(label, new_neighbors, graph_node_next(n)))
        False ->
          Some(GraphNode(
            graph_node_label(n),
            graph_node_neighbors(n),
            update_neighbors(label, new_neighbors, graph_node_next(n)),
          ))
      }
  }
}

/// Registra el vértice; el duplicado conserva la adyacencia.
pub fn graph_add_vertex(graph: Graph, label: Int) -> Graph {
  let Graph(vertices, vertex_count, edge_count) = graph
  case find_vertex(label, vertices) {
    Some(_) -> graph
    None ->
      Graph(Some(GraphNode(label, [], vertices)), vertex_count + 1, edge_count)
  }
}

/// Recorrido manual de la adyacencia: compara elemento a elemento.
fn has_neighbor(label: Int, neighbors: List(Int)) -> Bool {
  case neighbors {
    [] -> False
    [head, ..tail] -> label == head || has_neighbor(label, tail)
  }
}

/// Añade la arista `u -> v`: `#(False, mismo grafo)` si falta un extremo.
pub fn graph_add_edge(graph: Graph, u: Int, v: Int) -> #(Bool, Graph) {
  let Graph(vertices, vertex_count, edge_count) = graph
  case find_vertex(u, vertices), find_vertex(v, vertices) {
    Some(u_node), Some(_) ->
      case has_neighbor(v, graph_node_neighbors(u_node)) {
        True -> #(True, graph)
        False -> {
          let neighbors = insert_sorted(graph_node_neighbors(u_node), v)
          #(
            True,
            Graph(
              update_neighbors(u, neighbors, vertices),
              vertex_count,
              edge_count + 1,
            ),
          )
        }
      }
    _, _ -> #(False, graph)
  }
}

pub fn graph_has_edge(graph: Graph, u: Int, v: Int) -> Bool {
  let Graph(vertices, _, _) = graph
  case find_vertex(u, vertices), find_vertex(v, vertices) {
    Some(u_node), Some(_) -> has_neighbor(v, graph_node_neighbors(u_node))
    _, _ -> False
  }
}

/// Vecinos ordenados: `None` si el vértice no está registrado, `Some([])` si
/// está aislado.
pub fn graph_get_neighbors(graph: Graph, label: Int) -> Option(List(Int)) {
  let Graph(vertices, _, _) = graph
  case find_vertex(label, vertices) {
    Some(node) -> Some(graph_node_neighbors(node))
    None -> None
  }
}

pub fn graph_is_empty(graph: Graph) -> Bool {
  let Graph(_, vertex_count, _) = graph
  vertex_count == 0
}

pub fn graph_vertex_count(graph: Graph) -> Int {
  let Graph(_, vertex_count, _) = graph
  vertex_count
}

pub fn graph_edge_count(graph: Graph) -> Int {
  let Graph(_, _, edge_count) = graph
  edge_count
}
