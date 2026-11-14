//// data_structures_advanced.gleam — Árbol binario de búsqueda y grafo dirigido
////
//// Especificación: 07_Data_Structures_Advanced
////
//// Implementación del contrato: tipos nuevos, operaciones e indicadores.
////
//// Indicadores:
////   * la ausencia de enlace es `None` (`Option`), el opcional nativo de Gleam;
////   * las banderas devuelven `False` y los contadores, `0`;
////   * `graph_add_edge` devuelve una tupla con el éxito y el grafo resultante:
////     en el fallo, `False` y el mismo grafo, nunca una excepción;
////   * `graph_get_neighbors` devuelve `None` si el vértice no está registrado y
////     `Some([])` si está aislado.
////
//// Cuerpo centinela: las operaciones devuelven el valor neutro de su tipo hasta
//// el paso de implementación; la suite debe fallar mientras tanto.

import gleam/option.{type Option, None}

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

// ---------------------------------------------------------------------------
// TreeNode
// ---------------------------------------------------------------------------

/// Nodo con el valor y ambos enlaces ausentes (`init`).
pub fn tree_node_new(_value: Int) -> TreeNode {
  TreeNode(0, None, None)
}

/// Valor del nodo (`get_value`).
pub fn tree_node_value(node: TreeNode) -> Int {
  let TreeNode(value, _, _) = node
  value
}

/// Enlace izquierdo; `None` cuando el subárbol está vacío (`get_left`).
pub fn tree_node_left(node: TreeNode) -> Option(TreeNode) {
  let TreeNode(_, left, _) = node
  left
}

/// Enlace derecho; `None` cuando el subárbol está vacío (`get_right`).
pub fn tree_node_right(node: TreeNode) -> Option(TreeNode) {
  let TreeNode(_, _, right) = node
  right
}

/// Copia con el enlace izquierdo reemplazado (`set_left`).
pub fn tree_node_with_left(node: TreeNode, left: Option(TreeNode)) -> TreeNode {
  let TreeNode(value, _, right) = node
  TreeNode(value, left, right)
}

/// Copia con el enlace derecho reemplazado (`set_right`).
pub fn tree_node_with_right(
  node: TreeNode,
  right: Option(TreeNode),
) -> TreeNode {
  let TreeNode(value, left, _) = node
  TreeNode(value, left, right)
}

// ---------------------------------------------------------------------------
// BinaryTree
// ---------------------------------------------------------------------------

/// Árbol vacío utilizable (`init`).
pub fn binary_tree_new() -> BinaryTree {
  BinaryTree(None, 0)
}

/// Inserta; un duplicado también es éxito y no crece.
pub fn binary_tree_insert(tree: BinaryTree, _value: Int) -> BinaryTree {
  tree
}

/// Pertenencia según la invariante del ABB.
pub fn binary_tree_contains(_tree: BinaryTree, _value: Int) -> Bool {
  False
}

/// Verdadero si el árbol no tiene valores.
pub fn binary_tree_is_empty(_tree: BinaryTree) -> Bool {
  False
}

/// Número de valores distintos del árbol.
pub fn binary_tree_size(_tree: BinaryTree) -> Int {
  0
}

// ---------------------------------------------------------------------------
// Graph
// ---------------------------------------------------------------------------

/// Grafo vacío utilizable (`init`).
pub fn graph_new() -> Graph {
  Graph(None, 0, 0)
}

/// Registra el vértice; el duplicado conserva la adyacencia.
pub fn graph_add_vertex(graph: Graph, _label: Int) -> Graph {
  graph
}

/// Añade la arista `u -> v`: `#(False, mismo grafo)` si falta un extremo.
pub fn graph_add_edge(graph: Graph, _u: Int, _v: Int) -> #(Bool, Graph) {
  #(False, graph)
}

/// Verdadero si existe la arista dirigida `u -> v`.
pub fn graph_has_edge(_graph: Graph, _u: Int, _v: Int) -> Bool {
  False
}

/// Vecinos ordenados: `None` si el vértice no está registrado, `Some([])` si
/// está aislado.
pub fn graph_get_neighbors(_graph: Graph, _label: Int) -> Option(List(Int)) {
  None
}

/// Verdadero si el grafo no tiene vértices.
pub fn graph_is_empty(_graph: Graph) -> Bool {
  False
}

/// Número de vértices registrados.
pub fn graph_vertex_count(_graph: Graph) -> Int {
  0
}

/// Número de aristas registradas.
pub fn graph_edge_count(_graph: Graph) -> Int {
  0
}
