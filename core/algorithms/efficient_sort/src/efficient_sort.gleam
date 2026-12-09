//// Módulo 08: ordenación eficiente (quick, merge, heap y árbol rojo-negro).
////
//// Contrato: `None` es la secuencia ausente y `Some([])` la presente vacía, de
//// modo que se distinguen. Quick y merge trabajan sobre listas inmutables y
//// devuelven una lista nueva, también para cero o un elemento; el heap usa un
//// almacenamiento plano persistente y devuelve una lista nueva; el árbol LLRB es
//// persistente y emite una lista nueva.
////
//// Costes reales de esta adaptación (familia F7, sin escritura O(1)):
////
//// - Quick: tres grupos con pivote central obtenido por recorrido. Cada nivel
////   cuesta O(n) en tamaño, acceso al medio, partición y reversión, y `flatten`
////   copia las partes izquierdas; se hacen dos llamadas recursivas, así que no se
////   hereda la pila O(log n) del buffer mutable: partes equilibradas dan
////   O(n log n) y el peor caso O(n²). Todos iguales termina tras una partición.
//// - Merge: top-down con `div(n, 2)`, mitades por recorrido lineal y fusión con
////   acumulador invertido y `reverse_onto`, que es de cola y no concatena la
////   salida en cada paso; O(n log n) y estable (la izquierda gana los empates).
//// - Heap: no hay array mutable en la biblioteca estándar de Gleam, así que el
////   almacenamiento plano es un mapa persistente índice → valor
////   (`gleam/dict`), con lecturas y escrituras O(log₃₂ n). Un intercambio cuesta
////   O(log₃₂ n), un descenso O(log n · log₃₂ n) y construir o extraer todo
////   O(n log n · log₃₂ n); cada llamada de la superficie de prueba convierte
////   lista ↔ mapa en O(n log₃₂ n). No se le atribuyen las cotas del array
////   mutable.
//// - Árbol: LLRB 2-3 persistente, con reconstrucción del camino y compartición de
////   los subárboles intactos. La emisión procesa derecha primero y antepone la
////   clave `count` veces, así que visita O(d) nodos y crea n celdas en Θ(n).
////
//// Superficie de prueba (Vía B, no es API de dominio): `heap_build` y
//// `heap_extract_step` para el heap, y `rb_empty`, `rb_insert`, `rb_to_sequence` y
//// `rb_root` para el árbol. Las invariantes las comprueba `test/` leyendo los
//// nodos; aquí no hay un `is_valid` opaco. Una llamada inválida devuelve `None`.

import gleam/dict.{type Dict}
import gleam/list
import gleam/option.{type Option, None, Some}

/// Color del enlace entrante de un nodo LLRB: `Red` describe un enlace rojo y
/// `Black` uno negro. La hoja ausente es negra y nunca se leen sus campos.
pub type Color {
  Red
  Black
}

/// Nodo propio del módulo. `count` es la multiplicidad de `key`, no el tamaño
/// del subárbol, y `left`/`right` valen `None` en la hoja ausente.
pub type Node {
  Node(
    key: Int,
    count: Int,
    color: Color,
    left: Option(Node),
    right: Option(Node),
  )
}

/// Árbol rojo-negro opaco: la suite lo inspecciona con `rb_root` y los campos
/// públicos de `Node`, nunca con la representación del árbol.
pub opaque type RbTree {
  RbTree(root: Option(Node))
}

// ---------------------------------------------------------------------------
// Quick sort: tres grupos sobre listas inmutables
// ---------------------------------------------------------------------------

/// Valor del índice central obtenido por recorrido; el pivote es un valor
/// existente de la lista y se elige de nuevo en cada subproblema.
fn value_at_middle(values: List(Int)) -> Int {
  let middle = list.length(values) / 2
  // Precondición interna: la lista tiene más de un elemento.
  let assert [value, ..] = list.drop(from: values, up_to: middle)
  value
}

/// Un solo recorrido que reparte en menores, iguales y mayores, con
/// acumuladores invertidos para anteponer en O(1).
fn groups(values: List(Int), pivot: Int) -> #(List(Int), List(Int), List(Int)) {
  list.fold(values, #([], [], []), fn(accumulated, value) {
    let #(less, equal, greater) = accumulated
    case value < pivot, value > pivot {
      True, _ -> #([value, ..less], equal, greater)
      _, True -> #(less, equal, [value, ..greater])
      False, False -> #(less, [value, ..equal], greater)
    }
  })
}

fn quick_sort_impl(values: List(Int)) -> List(Int) {
  case values {
    [] -> []
    [_] -> values
    _ -> {
      let pivot = value_at_middle(values)
      let #(less, equal, greater) = groups(values, pivot)
      list.flatten([
        quick_sort_impl(list.reverse(less)),
        list.reverse(equal),
        quick_sort_impl(list.reverse(greater)),
      ])
    }
  }
}

pub fn quick_sort(arr: Option(List(Int))) -> Option(List(Int)) {
  case arr {
    None -> None
    Some(values) -> Some(quick_sort_impl(values))
  }
}

// ---------------------------------------------------------------------------
// Merge sort: top-down y estable, con acumulador invertido
// ---------------------------------------------------------------------------

/// Invierte `reversed` sobre `tail` en O(|reversed|) y sin copiar la cola.
fn reverse_onto(reversed: List(Int), tail: List(Int)) -> List(Int) {
  case reversed {
    [] -> tail
    [value, ..rest] -> reverse_onto(rest, [value, ..tail])
  }
}

/// Fusión de cola: consume cabezas y guarda lo emitido al revés.
fn merge_acc(
  left: List(Int),
  right: List(Int),
  reversed: List(Int),
) -> List(Int) {
  case left, right {
    [], _ -> reverse_onto(reversed, right)
    _, [] -> reverse_onto(reversed, left)
    [first, ..rest_left], [second, ..rest_right] ->
      case first <= second {
        True -> merge_acc(rest_left, right, [first, ..reversed])
        False -> merge_acc(left, rest_right, [second, ..reversed])
      }
  }
}

fn merge_sort_impl(values: List(Int)) -> List(Int) {
  case values {
    [] -> []
    [_] -> values
    _ -> {
      let middle = list.length(values) / 2
      let left = list.take(from: values, up_to: middle)
      let right = list.drop(from: values, up_to: middle)
      merge_acc(merge_sort_impl(left), merge_sort_impl(right), [])
    }
  }
}

pub fn merge_sort(arr: Option(List(Int))) -> Option(List(Int)) {
  case arr {
    None -> None
    Some(values) -> Some(merge_sort_impl(values))
  }
}

// ---------------------------------------------------------------------------
// Heap sort: max-heap plano sobre un mapa persistente índice → valor
// ---------------------------------------------------------------------------

fn heap_get(store: Dict(Int, Int), index: Int) -> Int {
  // Precondición interna: el índice está dentro de la parte activa del heap.
  let assert Ok(value) = dict.get(store, index)
  value
}

fn heap_swap(store: Dict(Int, Int), first: Int, second: Int) -> Dict(Int, Int) {
  let first_value = heap_get(store, first)
  let second_value = heap_get(store, second)
  store
  |> dict.insert(for: first, insert: second_value)
  |> dict.insert(for: second, insert: first_value)
}

/// Desciende mientras `root` no sea hoja y devuelve el almacenamiento nuevo.
/// Precondición interna: `0 <= root < size` y `size <= número de entradas`.
fn sift_down(store: Dict(Int, Int), size: Int, root: Int) -> Dict(Int, Int) {
  let left = root * 2 + 1
  case left < size {
    False -> store
    True -> {
      let right = left + 1
      let root_value = heap_get(store, root)
      let largest = case heap_get(store, left) > root_value {
        True -> left
        False -> root
      }
      let largest = case
        right < size && heap_get(store, right) > heap_get(store, largest)
      {
        True -> right
        False -> largest
      }
      case largest == root {
        True -> store
        False -> sift_down(heap_swap(store, root, largest), size, largest)
      }
    }
  }
}

fn build_loop(store: Dict(Int, Int), size: Int, index: Int) -> Dict(Int, Int) {
  case index < 0 {
    True -> store
    False -> build_loop(sift_down(store, size, index), size, index - 1)
  }
}

/// Construcción bottom-up desde `div(size, 2) - 1` hasta 0.
fn heap_build_store(store: Dict(Int, Int), size: Int) -> Dict(Int, Int) {
  build_loop(store, size, size / 2 - 1)
}

fn extract_loop(store: Dict(Int, Int), index: Int) -> Dict(Int, Int) {
  case index < 1 {
    True -> store
    False ->
      extract_loop(sift_down(heap_swap(store, 0, index), index, 0), index - 1)
  }
}

fn store_from_list(values: List(Int)) -> Dict(Int, Int) {
  values
  |> list.index_map(fn(value, index) { #(index, value) })
  |> dict.from_list
}

fn collect_store(
  store: Dict(Int, Int),
  index: Int,
  accumulated: List(Int),
) -> List(Int) {
  case index < 0 {
    True -> accumulated
    False ->
      collect_store(store, index - 1, [heap_get(store, index), ..accumulated])
  }
}

fn store_to_list(store: Dict(Int, Int), size: Int) -> List(Int) {
  collect_store(store, size - 1, [])
}

pub fn heap_sort(arr: Option(List(Int))) -> Option(List(Int)) {
  case arr {
    None -> None
    Some(values) -> {
      let size = list.length(values)
      let store = heap_build_store(store_from_list(values), size)
      Some(store_to_list(extract_loop(store, size - 1), size))
    }
  }
}

/// Construye el max-heap y devuelve la secuencia plana resultante; la entrada
/// ausente devuelve `None`.
pub fn heap_build(arr: Option(List(Int))) -> Option(List(Int)) {
  case arr {
    None -> None
    Some(values) -> {
      let size = list.length(values)
      let store = heap_build_store(store_from_list(values), size)
      Some(store_to_list(store, size))
    }
  }
}

/// Extrae un máximo: exige `2 <= active <= longitud` y deja el prefijo
/// `[0, active - 1)` como heap y el sufijo ordenado. Fuera de ese rango la
/// llamada es inválida y devuelve `None` sin tocar la secuencia.
pub fn heap_extract_step(
  arr: Option(List(Int)),
  active: Int,
) -> Option(List(Int)) {
  case arr {
    None -> None
    Some(values) -> {
      let size = list.length(values)
      case active < 2 || active > size {
        True -> None
        False -> {
          let store =
            store_from_list(values)
            |> heap_swap(0, active - 1)
            |> sift_down(active - 1, 0)
          Some(store_to_list(store, size))
        }
      }
    }
  }
}

// ---------------------------------------------------------------------------
// Árbol rojo-negro LLRB 2-3 persistente
// ---------------------------------------------------------------------------

fn is_red(node: Option(Node)) -> Bool {
  case node {
    Some(current) -> current.color == Red
    None -> False
  }
}

fn opposite(color: Color) -> Color {
  case color {
    Red -> Black
    Black -> Red
  }
}

fn left_left_red(node: Node) -> Bool {
  case node.left {
    Some(left) -> is_red(left.left)
    None -> False
  }
}

/// Presupone nodo presente y el hijo derecho rojo; el hijo hereda el color del
/// enlace y el nodo pasa a rojo, con lo que `count` viaja con su clave.
fn rotate_left(node: Node) -> Node {
  let assert Some(right) = node.right
  Node(
    key: right.key,
    count: right.count,
    color: node.color,
    left: Some(Node(..node, color: Red, right: right.left)),
    right: right.right,
  )
}

/// Presupone nodo presente y el hijo izquierdo rojo.
fn rotate_right(node: Node) -> Node {
  let assert Some(left) = node.left
  Node(
    key: left.key,
    count: left.count,
    color: node.color,
    left: left.left,
    right: Some(Node(..node, color: Red, left: left.right)),
  )
}

/// Presupone ambos hijos presentes y rojos, garantizado por la inserción.
fn flip_colors(node: Node) -> Node {
  let assert Some(left) = node.left
  let assert Some(right) = node.right
  Node(
    ..node,
    color: opposite(node.color),
    left: Some(Node(..left, color: opposite(left.color))),
    right: Some(Node(..right, color: opposite(right.color))),
  )
}

/// Las tres reglas se aplican en orden, porque una rotación puede exponer la
/// siguiente; cada una inspecciona el nodo que devolvió la anterior.
fn repair(node: Node) -> Node {
  let node = case is_red(node.right) && !is_red(node.left) {
    True -> rotate_left(node)
    False -> node
  }
  let node = case is_red(node.left) && left_left_red(node) {
    True -> rotate_right(node)
    False -> node
  }
  case is_red(node.left) && is_red(node.right) {
    True -> flip_colors(node)
    False -> node
  }
}

/// Un duplicado solo incrementa el contador del nodo.
fn insert(node: Option(Node), value: Int) -> Option(Node) {
  case node {
    None ->
      Some(Node(key: value, count: 1, color: Red, left: None, right: None))
    Some(current) -> {
      let grown = case value < current.key, value > current.key {
        True, _ -> Node(..current, left: insert(current.left, value))
        _, True -> Node(..current, right: insert(current.right, value))
        False, False -> Node(..current, count: current.count + 1)
      }
      Some(repair(grown))
    }
  }
}

fn blacken(node: Option(Node)) -> Option(Node) {
  case node {
    Some(current) -> Some(Node(..current, color: Black))
    None -> None
  }
}

pub fn rb_empty() -> RbTree {
  RbTree(None)
}

/// Inserción completa: repara el camino recorrido y pinta la raíz de negro.
pub fn rb_insert(tree: RbTree, value: Int) -> RbTree {
  let RbTree(root) = tree
  RbTree(blacken(insert(root, value)))
}

/// Procesa la derecha primero y antepone la clave `count` veces: construye el
/// in-order ascendente sin concatenaciones repetidas.
fn emit(node: Option(Node), tail: List(Int)) -> List(Int) {
  case node {
    None -> tail
    Some(current) -> {
      let tail = emit(current.right, tail)
      let tail = repeat(current.key, current.count, tail)
      emit(current.left, tail)
    }
  }
}

fn repeat(value: Int, times: Int, tail: List(Int)) -> List(Int) {
  case times > 0 {
    True -> repeat(value, times - 1, [value, ..tail])
    False -> tail
  }
}

pub fn rb_to_sequence(tree: RbTree) -> List(Int) {
  let RbTree(root) = tree
  emit(root, [])
}

/// Raíz del árbol para las comprobaciones de invariantes de `test/`.
pub fn rb_root(tree: RbTree) -> Option(Node) {
  let RbTree(root) = tree
  root
}

pub fn red_black_tree_sort(arr: Option(List(Int))) -> Option(List(Int)) {
  case arr {
    None -> None
    Some(values) -> {
      let tree = list.fold(values, rb_empty(), rb_insert)
      Some(rb_to_sequence(tree))
    }
  }
}
