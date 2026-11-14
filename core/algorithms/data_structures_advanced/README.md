# Data Structures Advanced — Gleam

Implementación de la especificación [07_Data_Structures_Advanced](https://yorche3.github.io/programming_languages/core/algorithms/07_Data_Structures_Advanced/) en **Gleam**, compilado al runtime de Erlang (BEAM), con pruebas unitarias con **gleeunit**.

Implementation of the [07_Data_Structures_Advanced](https://yorche3.github.io/programming_languages/core/algorithms/07_Data_Structures_Advanced/) specification in **Gleam**, compiled to the Erlang runtime (BEAM), with **gleeunit** unit tests.

**ES:** El árbol binario de búsqueda (`BinaryTree`) y el grafo dirigido (`Graph`) se implementan a mano sobre tipos de datos inmutables y persistentes, sin delegar el registro de vértices en tablas hash ni diccionarios. Cada nodo (`TreeNode`, `GraphNode`) utiliza el patrón de valor embebido. Cada operación devuelve una estructura nueva sin mutación de estado.

**EN:** The binary search tree (`BinaryTree`) and directed graph (`Graph`) are implemented by hand over immutable and persistent data types, without delegating vertex registration to hash tables or dictionaries. Each node (`TreeNode`, `GraphNode`) uses the embedded value pattern. Every operation returns a fresh structure without in-place mutation.

---

## 📂 Archivos y estructura / Files & Structure

| Archivo / File | Propósito / Purpose |
|---|---|
| [`src/data_structures_advanced.gleam`](src/data_structures_advanced.gleam) | Tipos (`TreeNode`, `BinaryTree`, `GraphNode`, `Graph`), funciones públicas del contrato y helpers recursivos / Custom types, public contract functions and recursive helpers |
| [`test/data_structures_advanced_test.gleam`](test/data_structures_advanced_test.gleam) | Punto de entrada `main()` de gleeunit y 24 funciones de prueba que cubren los casos de la especificación / gleeunit's `main()` entry point and 24 test functions covering the specification cases |
| [`gleam.toml`](gleam.toml) | Manifiesto del paquete: nombre, versión y dependencias / Package manifest: name, version and dependencies |
| [`manifest.toml`](manifest.toml) | Bloqueo de dependencias — versiones exactas para compilaciones reproducibles / Dependency lock — exact versions for reproducible builds |
| [`.github/workflows/test.yml`](.github/workflows/test.yml) | Flujo de integración continua: descarga de dependencias, ejecución de pruebas y verificación de formato / CI workflow: dependency download, test run and format check |
| [`.gitignore`](.gitignore) | Artefactos generados excluidos (`*.beam`, `*.ez`, `/build`, `erl_crash.dump`) / Ignored generated artifacts |
| `build/` | Salida de compilación (generada, excluida por git) / Compilation build output (generated, git-ignored) |

**Estructura de directorios / Directory structure:**

```text
data_structures_advanced/
├── src/
│   └── data_structures_advanced.gleam      # Tipos, funciones del contrato y helpers
├── test/
│   └── data_structures_advanced_test.gleam # main() de gleeunit + 24 funciones de prueba
├── gleam.toml                              # Manifiesto / Manifest
├── manifest.toml                           # Lock de dependencias
├── .github/workflows/test.yml              # CI
├── .gitignore                              # Exclusión de artefactos generados
├── README.md                               # Este archivo / This file
└── build/                                  # Salida generada / Generated build output
```

**Desviación respecto a la ubicación esperada / Deviation from expected location:**

**ES:** La especificación propone `src/data_structures_advanced.ext`, `test/data_structures_advanced_test.ext` y `test/run_tests.ext`. Los dos primeros coinciden con las convenciones de Gleam (`src/data_structures_advanced.gleam` y `test/data_structures_advanced_test.gleam`). El archivo `run_tests.ext` no existe porque gleeunit ejecuta directamente la función `main()` declarada dentro del archivo de pruebas `test/data_structures_advanced_test.gleam`.

**EN:** The specification suggests `src/data_structures_advanced.ext`, `test/data_structures_advanced_test.ext` and `test/run_tests.ext`. The first two match Gleam naming conventions (`src/data_structures_advanced.gleam` and `test/data_structures_advanced_test.gleam`). The file `run_tests.ext` does not exist because gleeunit directly runs the `main()` function defined inside the test file `test/data_structures_advanced_test.gleam`.

---

## 🛠️ Enfoque y construcción / Approach & Build

**ES:** El paquete se creó con la herramienta oficial de Gleam mediante `gleam new data_structures_advanced`, generando la estructura estándar de directorios, manifiesto `gleam.toml`, archivo de bloqueo `manifest.toml` y configuración de CI. El código del módulo, las pruebas y este documento fueron desarrollados manualmente.

El contrato se implementa mediante tipos algebraicos propios y funciones puras inmutables. Al carecer Gleam de herencia basada en clases, `TreeNode` y `GraphNode` adoptan el patrón de valor embebido fijado por la especificación: `TreeNode` almacena `value: Int` junto a sus enlaces `Option(TreeNode)`, y `GraphNode` almacena `label: Int` junto a su lista ordenada de vecinos y su puntero `next_vertex: Option(GraphNode)`. El grafo mantiene un registro canónico enlazado manual sin delegar en estructuras hash. Las únicas dependencias son `gleam_stdlib` y `gleeunit`.

**EN:** The package was created with the official Gleam tooling via `gleam new data_structures_advanced`, generating the standard directory layout, `gleam.toml` manifest, `manifest.toml` lockfile and CI configuration. Module source, test suite and this documentation were written by hand.

The contract is implemented using custom algebraic types and pure immutable functions. As Gleam lacks class inheritance, `TreeNode` and `GraphNode` follow the embedded value pattern allowed by the specification: `TreeNode` stores `value: Int` alongside its `Option(TreeNode)` links, and `GraphNode` stores `label: Int` alongside its sorted neighbor list and its `next_vertex: Option(GraphNode)` pointer. The graph maintains a manual canonical linked registry without delegating to hash structures. The only dependencies are `gleam_stdlib` and `gleeunit`.

---

## 📄 Configuración clave / Key Configuration

### `gleam.toml` — Manifiesto / Manifest

```toml
name = "data_structures_advanced"
version = "1.0.0"

[dependencies]
gleam_stdlib = ">= 1.0.0 and < 2.0.0"

[dev_dependencies]
gleeunit = ">= 1.0.0 and < 2.0.0"
```

| Elemento / Element | Propósito / Purpose |
|---|---|
| `name`, `version` | Identidad del paquete / Package identity |
| `[dependencies] gleam_stdlib` | Biblioteca estándar de Gleam / Gleam standard library |
| `[dev_dependencies] gleeunit` | Framework de pruebas para desarrollo / Test framework for development |

**ES:** `manifest.toml` bloquea las dependencias resueltas (`gleam_stdlib` 1.0.5 y `gleeunit` 1.11.0) con sus sumas criptográficas de verificación; es gestionado por `gleam deps download`. Gleam compila por defecto a la máquina virtual BEAM de Erlang.

**EN:** `manifest.toml` locks resolved dependencies (`gleam_stdlib` 1.0.5 and `gleeunit` 1.11.0) with cryptographic checksums; managed by `gleam deps download`. Gleam compiles to the Erlang BEAM runtime by default.

---

## 🚀 Compilación y ejecución / Build & Run

```bash
gleam build                    # Compila el paquete / Builds the package
gleam test                     # Compila y ejecuta la suite de pruebas / Builds and runs test suite
gleam format --check src test  # Comprueba el formateo del código / Checks code formatting
```

**Salida real / Actual output** (Gleam `1.18.1`, 2026-11-14):

```text
$ gleam build
   Compiled in 0.28s

$ gleam test
   Compiled in 0.28s
    Running data_structures_advanced_test.main
........................
24 passed, no failures
```

**ES:** `gleam format --check src test` no produce ninguna salida y devuelve código de retorno `0`. Compilación limpia sin avisos ni errores.

**EN:** `gleam format --check src test` produces no output and exits with code `0`. Clean build without warnings or errors.

---

## 🧠 Algoritmos y operaciones / Algorithms & Operations

| Operación / Operation | Entrada → salida / Input → output | Complejidad / Complexity | Notas / Notes |
|---|---|---|---|
| `tree_node_new` | `Int → TreeNode` | `O(1)` | `init`: valor fijado y enlaces izquierdo/derecho en `None` / set value and left/right links set to `None` |
| `tree_node_value` | `TreeNode → Int` | `O(1)` | `get_value`: extractor de valor / value getter |
| `tree_node_left` | `TreeNode → Option(TreeNode)` | `O(1)` | `get_left`: subárbol izquierdo (`None` si ausente) / left subtree (`None` when absent) |
| `tree_node_right` | `TreeNode → Option(TreeNode)` | `O(1)` | `get_right`: subárbol derecho (`None` si ausente) / right subtree (`None` when absent) |
| `tree_node_with_left` | `TreeNode → Option(TreeNode) → TreeNode` | `O(1)` | `set_left`: devuelve un nodo nuevo con el enlace izquierdo actualizado / returns a new node with updated left link |
| `tree_node_with_right` | `TreeNode → Option(TreeNode) → TreeNode` | `O(1)` | `set_right`: devuelve un nodo nuevo con el enlace derecho actualizado / returns a new node with updated right link |
| `binary_tree_new` | `BinaryTree` | `O(1)` | `init`: árbol vacío utilizable (`root: None`, `count: 0`) / usable empty tree |
| `binary_tree_insert` | `BinaryTree → Int → BinaryTree` | `O(h)` | Inserción en ABB; duplicado es idempotente y no altera el tamaño / BST insertion; duplicate is idempotent and does not increase size |
| `binary_tree_contains` | `BinaryTree → Int → Bool` | `O(h)` | Búsqueda por invariante de ABB (izquierda si menor, derecha si mayor) / BST invariant search (left if smaller, right if greater) |
| `binary_tree_is_empty` | `BinaryTree → Bool` | `O(1)` | `count == 0` |
| `binary_tree_size` | `BinaryTree → Int` | `O(1)` | Retorna el contador registrado / returns stored counter |
| `graph_new` | `Graph` | `O(1)` | `init`: grafo vacío utilizable (`vertices: None`, `vertex_count: 0`, `edge_count: 0`) / usable empty graph |
| `graph_add_vertex` | `Graph → Int → Graph` | `O(V)` | Registra el vértice al frente del registro enlazado; duplicado no altera la adyacencia / registers vertex at head of linked registry; duplicate preserves adjacency |
| `graph_add_edge` | `Graph → Int → Int → #(Bool, Graph)` | `O(V + d(u))` | Añade arista `u -> v`; falla con `#(False, graph)` si falta un extremo; arista repetida conserva el estado / adds edge `u -> v`; fails with `#(False, graph)` if either endpoint missing; repeated edge preserves state |
| `graph_has_edge` | `Graph → Int → Int → Bool` | `O(V + d(u))` | Retorna `True` si ambos extremos existen y `v` está en la adyacencia de `u` / returns `True` if both endpoints exist and `v` is in adjacency of `u` |
| `graph_get_neighbors` | `Graph → Int → Option(List(Int))` | `O(V)` | Retorna `Some(neighbors)` ordenados o `None` si el vértice no existe (`Some([])` si aislado) / returns sorted `Some(neighbors)` or `None` if vertex missing (`Some([])` if isolated) |
| `graph_is_empty` | `Graph → Bool` | `O(1)` | `vertex_count == 0` |
| `graph_vertex_count` | `Graph → Int` | `O(1)` | Retorna el número de vértices registrados / returns registered vertex count |
| `graph_edge_count` | `Graph → Int` | `O(1)` | Retorna el número de aristas registradas / returns registered edge count |

---

## 🧩 Decisiones de diseño / Design decisions

| Decisión / Decision | Alternativa considerada / Alternative | Razón / Reason |
|---|---|---|
| Valor embebido en `TreeNode` y `GraphNode` / Embedded value in `TreeNode` and `GraphNode` | Tipo base envoltorio o herencia simulada / Wrapper base type or simulated inheritance | Gleam no tiene herencia de clases ni polimorfismo subtipeado; la especificación autoriza explícitamente el valor embebido (`value: Int`, `label: Int`) dentro de cada tipo hijo / Gleam lacks class inheritance and subtyping; the specification explicitly authorizes embedded values within each child type |
| Estructuras de datos inmutables y persistentes / Immutable persistent data structures | Mutabilidad mediante procesos OTP o `Ref`s / Mutable state via OTP processes or `Ref`s | La inmutabilidad es idiomática y natural en Gleam; evita efectos secundarios y permite compartir subárboles y listas de vecinos de forma segura / Immutability is idiomatic in Gleam; avoids side effects and enables safe sharing of subtrees and neighbor lists |
| Registro de vértices como lista enlazada canónica propia (`next_vertex: Option(GraphNode)`) / Vertex registry as own canonical linked list | `gleam/dict` (`Dict(Int, List(Int))`) | La especificación prohíbe explícitamente delegar el registro global de vértices en tablas hash o diccionarios de biblioteca / The specification explicitly forbids delegating the global vertex registry to library hash tables or dictionaries |
| Retorno de tupla `#(Bool, Graph)` en `graph_add_edge` / Return tuple `#(Bool, Graph)` in `graph_add_edge` | Devolver únicamente `Graph` o utilizar `Result(Graph, Nil)` / Returning only `Graph` or using `Result(Graph, Nil)` | Permite consultar de forma atómica el éxito o fracaso de la inserción conservando el grafo intacto sin mutación en caso de extremo ausente / Enables atomically inspecting success or failure while preserving the intact graph on missing endpoints |
| 24 pruebas individuales en `data_structures_advanced_test.gleam` / 24 individual test functions | Pruebas monolíticas agregadas en 3 funciones / Monolithic aggregate tests in 3 functions | Cada caso de la especificación cuenta con una función de prueba dedicada con aserciones descriptivas, facilitando el diagnóstico inmediato ante fallos / Each specification case has a dedicated test function with descriptive assertions for immediate diagnosis |

---

## 🔀 Adaptaciones idiomáticas / Idiomatic adaptations

| Especificación / Specification | Adaptación / Adaptation | Justificación / Justification |
|---|---|---|
| Base `Node` con valor reutilizada por herencia / `Node` base with value reused via inheritance | Valor embebido (`TreeNode(value, ...)`, `GraphNode(label, ...)`) | Gleam es un lenguaje funcional sin jerarquías de herencia ni clases; la especificación permite el valor embebido / Gleam is a functional language without class inheritance hierarchies; the specification allows embedded values |
| Métodos mutantes `set_left`, `set_right` / Mutating methods `set_left`, `set_right` | `tree_node_with_left`, `tree_node_with_right` devuelven un nuevo `TreeNode` / return a new `TreeNode` | En un entorno puramente inmutable, actualizar un enlace produce una copia superficial con el valor modificado / In a purely immutable setting, updating a link returns a shallow copy with the modified field |
| Retorno de ausencia (`absent`) / Absent return representation | `Option(TreeNode)` y `Option(GraphNode)` (`None`) / `Option` type (`None`) | Gleam no tiene `null` ni `nil`; la ausencia opcional se representa de forma estándar mediante `Option` de `gleam/option` / Gleam has no `null` or `nil`; optional absence is represented idiomatically via `Option` |
| `add_edge(u, v)` con fallo ante extremos inexistentes / `add_edge` failure on missing endpoints | Devuelve `#(Bool, Graph)`: `#(False, graph)` si falta un extremo / returns `#(Bool, Graph)`: `#(False, graph)` if endpoint missing | El contrato exige indicar fallo sin mutar el grafo; al ser inmutable, se devuelve el indicador booleano junto al grafo original / The contract requires signalling failure without mutating the graph; being immutable, a boolean flag is returned alongside the original graph |
| Modificación de copia devuelta de vecinos en aislamiento / Modifying returned copy of neighbors in isolation | No representable directamente; verificado mediante persistencia de consulta previa / Not directly representable; verified through persistence of prior query | Las listas en Gleam son inmutables por definición y no pueden ser mutadas en el sitio; se verifica que la adyacencia previa `Some([30])` se conserva intacta tras añadir `add_edge(10, 50)` / Lists in Gleam are immutable by definition and cannot be mutated in place; verified by checking that previous adjacency `Some([30])` remains intact after `add_edge(10, 50)` |
| `run_tests.ext` como runner de pruebas / `run_tests.ext` as test runner | Función `main()` en `test/data_structures_advanced_test.gleam` que invoca `gleeunit.main()` | Convención estándar de gleeunit en Gleam / Standard gleeunit convention in Gleam |

---

## 🚨 Indicadores de fallo / Failure indicators

| Operación / Operation | Situación de fallo / Failure situation | Indicador / Indicator | Ejemplo / Example |
|---|---|---|---|
| `tree_node_left` | Enlace izquierdo ausente / Absent left link | `None` | `tree_node_left(tree_node_new(10))` → `None` |
| `tree_node_right` | Enlace derecho ausente / Absent right link | `None` | `tree_node_right(tree_node_new(10))` → `None` |
| `binary_tree_contains` | Valor ausente en el árbol / Value absent in tree | `False` | `binary_tree_contains(tree, 99)` → `False` |
| `graph_add_edge` | Extremo `u` o `v` inexistente / Missing endpoint `u` or `v` | `#(False, graph)` | `graph_add_edge(graph, 10, 99)` → `#(False, graph)` |
| `graph_has_edge` | Arista ausente o extremos inexistentes / Missing edge or nonexistent endpoints | `False` | `graph_has_edge(graph, 10, 30)` → `False` |
| `graph_get_neighbors` | Vértice inexistente en el registro / Vertex absent from registry | `None` | `graph_get_neighbors(graph, 99)` → `None` |
| Caso nulo o entrada inválida / Null case or invalid input | No aplica / Not applicable | No representable / Not representable | El sistema de tipos de Gleam no admite valores nulos / Gleam's type system does not admit null values |

---

## ✅ Cobertura de pruebas / Test coverage

| Caso de la especificación / Specification case | Cubierto / Covered | Prueba / Test | Notas / Notes |
|---|---|:--:|---|
| TreeNode: Crear un nodo de árbol / Create a tree node | Sí / Yes | `tree_node_create_test` (`test/data_structures_advanced_test.gleam:14`) | Verifica `tree_node_value(node) == 10` |
| TreeNode: Enlaces iniciales ausentes / Absent initial links | Sí / Yes | `tree_node_initial_links_absent_test` (`:22`) | Verifica `tree_node_left == None` y `tree_node_right == None` |
| TreeNode: Enlazar dos hijos / Link two children | Sí / Yes | `tree_node_link_two_children_test` (`:32`) | Enlaza hijos 20 y 30 y verifica valores |
| TreeNode: Recorrer cada enlace / Traverse each link | Sí / Yes | `tree_node_traverse_each_link_test` (`:51`) | Recorre enlaces izquierdo y derecho comprobando ausencia en hojas |
| TreeNode: Desenlazar hijos / Unlink children | Sí / Yes | `tree_node_unlink_children_test` (`:78`) | Desenlaza izquierdo y luego derecho con `None`, preservando el valor 10 |
| TreeNode: Adaptación inmutable / Immutable adaptation | Sí / Yes | `tree_node_immutable_adaptation_test` (`:103`) | Comprueba que `tree_node_with_left` no modifica el nodo original |
| BinaryTree: Crear vacío / Create empty | Sí / Yes | `binary_tree_create_empty_test` (`:156`) | `is_empty == True`, `size == 0`, `contains(50) == False` |
| BinaryTree: Insertar la raíz / Insert the root | Sí / Yes | `binary_tree_insert_root_test` (`:164`) | Inserta 50; `size == 1`, `is_empty == False`, `contains(50) == True` |
| BinaryTree: Insertar menor y mayor / Insert lower and higher | Sí / Yes | `binary_tree_insert_lower_and_higher_test` (`:170`) | Inserta 50, 30, 70; `size == 3`, los tres presentes |
| BinaryTree: Ramas de varios niveles / Multilevel branches | Sí / Yes | `binary_tree_multilevel_branches_test` (`:176`) | Inserta 50, 30, 70, 20, 40; `size == 5`, todos presentes |
| BinaryTree: Valor ausente en árbol no vacío / Missing value in nonempty tree | Sí / Yes | `binary_tree_missing_value_test` (`:188`) | `contains(99) == False`, conserva tamaño 1 y valor 50 |
| BinaryTree: Duplicado idempotente / Idempotent duplicate | Sí / Yes | `binary_tree_idempotent_duplicate_test` (`:197`) | Inserta 50, 30, 70, 30; `size == 3`, duplicado no incrementa tamaño |
| BinaryTree: Inserciones ordenadas / Ordered insertions | Sí / Yes | `binary_tree_ordered_insertions_test` (`:209`) | Inserta 20, 30, 40, 50, 70; `size == 5`, `contains(99) == False` |
| Graph: Crear vacío / Create empty | Sí / Yes | `graph_create_empty_test` (`:255`) | `is_empty == True`, `vertex_count == 0`, `edge_count == 0`, `has_edge` y `get_neighbors` fallan |
| Graph: Vértice aislado / Isolated vertex | Sí / Yes | `graph_isolated_vertex_test` (`:267`) | Registra 10; 1 vértice, 0 aristas, `get_neighbors(10) == Some([])` |
| Graph: Etiquetas no consecutivas y arista dirigida / Nonconsecutive labels and directed edge | Sí / Yes | `graph_nonconsecutive_directed_edge_test` (`:277`) | Registra 10, 70; arista 10->70 exitosa, 70->10 falla; 2 vértices, 1 arista |
| Graph: Vértice duplicado conserva adyacencia / Duplicate vertex preserves adjacency | Sí / Yes | `graph_duplicate_vertex_preserves_adjacency_test` (`:287`) | Registra 10, 30; arista 10->30; re-registrar 10 preserva vecinos `[30]` |
| Graph: Arista duplicada / Duplicate edge | Sí / Yes | `graph_duplicate_edge_test` (`:296`) | Añade 10->30 dos veces; 2 vértices, 1 arista, vecinos `[30]` |
| Graph: Extremo inexistente sin mutación / Missing endpoint without mutation | Sí / Yes | `graph_missing_endpoint_without_mutation_test` (`:305`) | Intenta 4 aristas inválidas; fallan sin mutar contadores ni adyacencias |
| Graph: Vecinos ordenados y contadores / Sorted neighbours and counts | Sí / Yes | `graph_sorted_neighbours_and_counts_test` (`:334`) | 4 vértices, 4 aristas; vecinos de 10 resultan `[30, 50, 70]` |
| Graph: Consulta de arista ausente / Missing-edge query | Sí / Yes | `graph_missing_edge_query_test` (`:352`) | Registra 10, 30; `has_edge(10, 30) == False` con 0 aristas |
| Graph: Vecinos de vértice inexistente / Neighbours of missing vertex | Sí / Yes | `graph_neighbours_of_missing_vertex_test` (`:362`) | `get_neighbors(99) == None`, diferenciado de `Some([])` para vértice aislado |
| Graph: Bucle y duplicado / Self-loop and duplicate | Sí / Yes | `graph_self_loop_and_duplicate_test` (`:373`) | Añade 10->10 dos veces; 1 vértice, 1 arista, vecinos `[10]` |
| Graph: Aislamiento del resultado de vecinos / Neighbour-result isolation | Sí / Yes | `graph_neighbour_result_isolation_test` (`:386`) | Inmutabilidad de listas; consulta previa `Some([30])` inalterada tras añadir 10->50 |

**ES:** Total: **24 casos de prueba en 24 tests unitarios**, ejecutados por `gleeunit` (`24 passed, no failures`). Trazabilidad completa 1:1 con la especificación.

**EN:** Total: **24 test cases in 24 unit tests**, run by `gleeunit` (`24 passed, no failures`). Full 1:1 traceability with specification.

---

## ⚠️ Limitaciones conocidas / Known limitations

| Limitación / Limitation | Impacto / Impact | Alternativa o plan / Workaround or plan |
|---|---|---|
| Inserción en ABB desbalanceada / Unbalanced BST insertion | Casos con claves ordenadas degradan a `O(n)` en tiempo y profundidad de pila / Ordered keys degrade to `O(n)` time and stack depth | El ABB simple cumple la especificación educativa sin balanceo AVL/Red-Black / Unbalanced BST fulfills the educational specification without AVL/Red-Black complexity |
| Registro de vértices mediante lista enlazada lineal / Linear linked list vertex registry | `find_vertex` y `add_vertex` tienen coste temporal `O(V)` / `find_vertex` and `add_vertex` have `O(V)` time cost | Es la estructura canónica requerida por la especificación para no delegar en tablas hash / Required canonical structure to avoid delegating to library hash maps |
| Mutación in-place no disponible / In-place mutation unavailable | Modificar una colección devuelve una nueva referencia asignando memoria intermedia / Modifying collections returns a new reference allocating intermediate data | El recolector de basura de BEAM gestiona eficientemente la recolección generacional sin fugas de memoria / BEAM garbage collector efficiently reclaims generational allocations without memory leaks |

---

## 📝 Notas de implementación / Implementation Notes

### 🧊 Modelo inmutable y valor embebido / Immutable model and embedded values

**ES:** Al ser Gleam un lenguaje funcional puro sin mutación en el sitio ni herencia de clases, `TreeNode` y `GraphNode` encapsulan directamente el valor escalar (`value` y `label` respectivamente) como campos de sus registros (`pub type TreeNode` y `type GraphNode`). Ninguna función muta registros existentes: operaciones como `tree_node_with_left`, `binary_tree_insert` o `graph_add_edge` devuelven nuevas copias estructurales que comparten las ramas no afectadas.

**EN:** Because Gleam is a pure functional language without in-place mutation or class inheritance, `TreeNode` and `GraphNode` directly embed scalar values (`value` and `label` respectively) as record fields. No function mutates existing records: operations such as `tree_node_with_left`, `binary_tree_insert` or `graph_add_edge` return fresh structural copies sharing unaffected branches.

### 🔍 Registro canónico de vértices y adyacencias / Canonical vertex registry and adjacencies

**ES:** El grafo implementa internamente el registro de vértices mediante una lista enlazada canónica propia definida por `GraphNode(label: Int, neighbors: List(Int), next_vertex: Option(GraphNode))`. La búsqueda por etiqueta (`find_vertex`) recorre manualmente los nodos enlazados en `O(V)`. Las listas de adyacencia se mantienen ordenadas en orden creciente mediante la función recursiva auxiliar `insert_sorted`, garantizando determinismo en `graph_get_neighbors` sin ordenar al consultar.

**EN:** The graph internally implements the vertex registry via its own canonical linked list defined by `GraphNode(label: Int, neighbors: List(Int), next_vertex: Option(GraphNode))`. Label lookup (`find_vertex`) manually traverses linked nodes in `O(V)`. Adjacency lists are kept sorted in ascending order via the recursive helper `insert_sorted`, ensuring deterministic output in `graph_get_neighbors` without sorting at query time.

### 🚫 Manejo del caso nulo / Null handling

**ES:** Gleam no posee valores `null` ni `nil`. La ausencia de un subárbol o de un vértice en el registro se representa explícitamente mediante el constructor `None` del tipo `Option`. La consulta de vecinos para un vértice no registrado devuelve `None`, lo cual se distingue de un vértice aislado registrado que devuelve `Some([])`.

**EN:** Gleam has no `null` or `nil` values. The absence of a subtree or a vertex in the registry is explicitly represented using the `None` constructor of the `Option` type. Neighbor lookup for an unregistered vertex returns `None`, strictly distinguished from an isolated registered vertex which returns `Some([])`.

### 🌐 Otras implementaciones / Other implementations

Este proyecto también está implementado en otros lenguajes. Explora el [repositorio principal](https://github.com/yorche3/programming_languages) para ver todas las versiones.

This project is also implemented in other languages. Explore the [main repository](https://github.com/yorche3/programming_languages) to see all the versions.

---

## 🔍 Checklist de validación / Validation checklist

- [x] La suite nativa se ejecutó y su salida real está copiada en este README / Native suite was executed and its real output is copied into this README.
- [x] Cada caso de la especificación tiene su fila en _Cobertura de pruebas_ (o `Omitido` con razón) / Each specification case has its row in _Test coverage_ (or `Omitted` with reason).
- [x] Cada desviación del pseudocódigo o de la ubicación esperada está en _Adaptaciones idiomáticas_ / Each deviation from pseudocode or expected location is in _Idiomatic adaptations_.
- [x] Cada operación con fallo posible está en _Indicadores de fallo_ / Each operation with potential failure is in _Failure indicators_.
- [x] No hay rutas absolutas del autor, credenciales ni salidas inventadas / No author absolute paths, credentials, or fabricated outputs.
- [x] Los enlaces relativos resuelven dentro del repositorio y el documento es bilingüe / Relative links resolve within the repository and the document is bilingual.
- [x] Ninguna sección repite lo que ya dice la especificación / No section repeats what the specification already states.

---

## 📚 Referencias / References

| Tipo / Kind | Referencia / Reference |
|---|---|
| Especificación / Specification | [`07_Data_Structures_Advanced.md`](https://yorche3.github.io/programming_languages/core/algorithms/07_Data_Structures_Advanced/) |
| Primera base del lenguaje / First language reference | `data_structures_basics` — [`../data_structures_basics/README.md`](../data_structures_basics/README.md) |
| Segunda base del lenguaje / Second language reference | `numbers` — [`../../foundations/numbers/README.md`](../../foundations/numbers/README.md) |
| Guía de inicialización / Initialisation guide | [`core/00_Project_Initialization_Guide.md`](https://yorche3.github.io/programming_languages/core/00_Project_Initialization_Guide/) |
| Adaptaciones idiomáticas / Idiomatic adaptations | [`AGENT_Template.md`](https://yorche3.github.io/programming_languages/AGENT_Template/) |
| Validación de la documentación / Documentation validation | [`WORKFLOW.md`](https://yorche3.github.io/programming_languages/WORKFLOW/) |
| Plantilla del README / README template | [`README_Template.md`](https://yorche3.github.io/programming_languages/README_Template/) |
| Documentación oficial del lenguaje / Language official docs | [Gleam Documentation](https://gleam.run/documentation/) · [gleeunit](https://hexdocs.pm/gleeunit/) |

---

*[← Volver a Algorithms Pure](../README.md) | [↑ Volver a Gleam Core](../../README.md)*

*🌐 [github.com/yorche3/programming_languages](https://github.com/yorche3/programming_languages) · [GitHub Pages](https://yorche3.github.io/programming_languages/)*
