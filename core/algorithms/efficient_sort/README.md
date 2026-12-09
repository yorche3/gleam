# Efficient Sort — Gleam

Implementación de la especificación [08_Efficient_Sort](https://github.com/yorche3/programming_languages/blob/main/docs/core/algorithms/08_Efficient_Sort.md) en **Gleam**, compilado al runtime de Erlang (BEAM), con pruebas unitarias con **gleeunit**.

Implementation of the [08_Efficient_Sort](https://github.com/yorche3/programming_languages/blob/main/docs/core/algorithms/08_Efficient_Sort.md) specification in **Gleam**, compiled to the Erlang runtime (BEAM), with **gleeunit** unit tests.

**ES:** Cuatro ordenamientos —`quick_sort`, `merge_sort`, `heap_sort` y `red_black_tree_sort`— sobre secuencias de enteros, escritos a mano: la partición, la fusión, el `sift_down` y el árbol rojo-negro LLRB con nodos propios son código del módulo. La secuencia ausente se representa con `Option` y devuelve `None`; la vacía devuelve `Some([])`. Ninguna función modifica la entrada: todas devuelven una lista nueva.

**EN:** Four sorting algorithms —`quick_sort`, `merge_sort`, `heap_sort` and `red_black_tree_sort`— over integer sequences, written by hand: the partition, the merge, `sift_down` and the LLRB red-black tree with its own nodes are module code. Absent input uses `Option` and returns `None`; empty input returns `Some([])`. No function modifies its input: all return a new list.

---

## 📂 Archivos y estructura / Files & Structure

| Archivo / File | Propósito / Purpose |
|---|---|
| [`src/efficient_sort.gleam`](src/efficient_sort.gleam) | Los tipos `Color` y `Node`, el árbol opaco `RbTree`, las cuatro operaciones del contrato y los helpers privados de partición, fusión, heap y reparación LLRB / The `Color` and `Node` types, the opaque `RbTree`, the contract's four operations and the private partition, merge, heap and LLRB repair helpers |
| [`test/efficient_sort_test.gleam`](test/efficient_sort_test.gleam) | `main()` de gleeunit, las 14 entradas de la tabla de escenarios y los 12 tests de orden, propiedad, heap y árbol / gleeunit's `main()`, the 14 scenario rows and the 12 order, ownership, heap and tree tests |
| [`gleam.toml`](gleam.toml) | Manifiesto del paquete: nombre, versión y dependencias / Package manifest: name, version and dependencies |
| [`manifest.toml`](manifest.toml) | Lock de dependencias — versiones exactas para builds reproducibles / Dependency lock — exact versions for reproducible builds |
| [`.github/workflows/test.yml`](.github/workflows/test.yml) | CI: `gleam deps download`, `gleam test` y `gleam format --check src test` / CI: dependency download, tests and format check |
| [`.gitignore`](.gitignore) | Artefactos generados excluidos (`*.beam`, `*.ez`, `/build`, `erl_crash.dump`) / Ignored generated artifacts |
| `build/` | Salida de la compilación (generada, ignorada) / Compilation output (generated, ignored) |

**Estructura de directorios / Directory structure:**

```text
efficient_sort/
├── src/
│   └── efficient_sort.gleam          # Tipos, contrato y helpers
├── test/
│   └── efficient_sort_test.gleam     # main() de gleeunit + 12 tests
├── gleam.toml                        # Manifiesto / Manifest
├── manifest.toml                     # Lock de dependencias
├── .github/workflows/test.yml        # CI
├── .gitignore                        # Ignora /build y artefactos
├── README.md                         # Este archivo / This file
└── build/                            # Generado, ignorado / Generated, ignored
```

**Desviación respecto a la ubicación esperada / Deviation from expected location:**

**ES:** La especificación propone `src/efficient_sort.ext`, `test/efficient_sort_test.ext` y `test/run_tests.ext`. Los dos primeros **coinciden** con el *naming* de Gleam (el archivo de un módulo lleva su nombre y el de pruebas, `<paquete>_test`). El tercero no existe porque en Gleam el punto de entrada de gleeunit es una función `main` **dentro del propio módulo de pruebas**: `test/efficient_sort_test.gleam` contiene el `main` y los 12 tests, y `gleam test` descubre y ejecuta todas las funciones `*_test`.

**EN:** The specification suggests `src/efficient_sort.ext`, `test/efficient_sort_test.ext` and `test/run_tests.ext`. The first two **match** Gleam naming (a module file is named after the module and the test file is `<package>_test`). The third does not exist because in Gleam gleeunit's entry point is a `main` function **inside the test module itself**: `test/efficient_sort_test.gleam` holds `main` and the 12 tests, and `gleam test` discovers and runs every `*_test` function.

---

## 🛠️ Enfoque y construcción / Approach & Build

**ES:** El paquete se creó con el comando de la guía de inicialización, `gleam new efficient_sort`, que genera `src/`, `test/`, el manifiesto, el lock, el `.gitignore` y el *workflow* de CI; el código, las pruebas y este README se escribieron después a mano. Gleam compila al runtime de Erlang por defecto (no hay campo `target` en `gleam.toml`).

**EN:** The package was created with the initialisation guide's command, `gleam new efficient_sort`, which generates `src/`, `test/`, the manifest, the lock, the `.gitignore` and the CI workflow; the code, the tests and this README were written by hand afterwards. Gleam compiles to the Erlang runtime by default (there is no `target` field in `gleam.toml`).

```sh
gleam new efficient_sort
gleam add gleam_stdlib
gleam add --dev gleeunit
```

**ES:** Cada algoritmo conserva su procedimiento explícito y sus comparaciones: no se llama a ningún `sort` de la biblioteca estándar y el árbol balanceado no se importa del módulo 07. `gleam/list` y `gleam/dict` solo aportan **almacenamiento** —recorridos, longitudes, un mapa índice → valor para el heap plano—, no el ordenamiento. Las únicas dependencias son `gleam_stdlib` y `gleeunit`.

**EN:** Each algorithm keeps its explicit procedure and comparisons: no standard-library `sort` is called and the balanced tree is not imported from module 07. `gleam/list` and `gleam/dict` only provide **storage** —traversals, lengths, an index → value map for the flat heap—, not the sorting. The only dependencies are `gleam_stdlib` and `gleeunit`.

---

## 📄 Configuración clave / Key Configuration

### `gleam.toml` — Manifiesto / Manifest

```toml
name = "efficient_sort"
version = "1.0.0"

[dependencies]
gleam_stdlib = ">= 1.0.0 and < 2.0.0"

[dev_dependencies]
gleeunit = ">= 1.0.0 and < 2.0.0"
```

**ES:** `name` fija el nombre del paquete y el del módulo (`src/efficient_sort.gleam`). `gleam_stdlib` lo usan los algoritmos para las operaciones de lista y el mapa del heap; `gleeunit` es la única dependencia de desarrollo y su punto de entrada es `gleeunit.main()` en el módulo de pruebas.

**EN:** `name` sets the package name and the module name (`src/efficient_sort.gleam`). `gleam_stdlib` is used by the algorithms for list operations and the heap's map; `gleeunit` is the only development dependency and its entry point is `gleeunit.main()` in the test module.

### `manifest.toml` — Lock de dependencias / Dependency lock

**ES:** Fija `gleam_stdlib` 1.3.1 y `gleeunit` 1.11.0 con sus *checksums*. No se edita a mano: lo regenera `gleam deps download`.

**EN:** It pins `gleam_stdlib` 1.3.1 and `gleeunit` 1.11.0 with their checksums. It is not edited by hand: `gleam deps download` regenerates it.

### `.github/workflows/test.yml` — CI

**ES:** Descarga las dependencias, ejecuta `gleam test` y verifica el formato con `gleam format --check src test` sobre OTP 29 y Gleam 1.18.1.

**EN:** It downloads dependencies, runs `gleam test` and checks formatting with `gleam format --check src test` on OTP 29 and Gleam 1.18.1.

---

## 🚀 Compilación y ejecución / Build & Run

```sh
gleam build --warnings-as-errors   # Compilación / Build
gleam format --check src test      # Formato / Format check
gleam test                         # Pruebas / Tests
```

**Salida real / Actual output:**

```text
$ gleam format --check src test   # sin salida, código 0 / no output, exit code 0
$ gleam build --warnings-as-errors
   Compiled in 0.27s
$ gleam test
   Compiled in 0.26s
    Running efficient_sort_test.main
............
12 passed, no failures
```

**ES:** Compilación sin advertencias, formato sin cambios y las 12 pruebas en verde. La salida se copió de la última ejecución real en `2026-12-08`; el acta del sprint está en [`docs/evidence/algorithms/efficient_sort/gleam.md`](https://github.com/yorche3/programming_languages/blob/main/docs/evidence/algorithms/efficient_sort/gleam.md).

**EN:** Clean compilation with no warnings, no formatting changes and all 12 tests green. The output was copied from the last real run on `2026-12-08`; the sprint record is at [`docs/evidence/algorithms/efficient_sort/gleam.md`](https://github.com/yorche3/programming_languages/blob/main/docs/evidence/algorithms/efficient_sort/gleam.md).

---

## 🧠 Algoritmos y operaciones / Algorithms & Operations

| Operación / Operation | Entrada → salida / Input → output | Complejidad / Complexity | Notas / Notes |
|---|---|---|---|
| `quick_sort` | `Option(List(Int)) → Option(List(Int))` | promedio $O(n\log n)$, peor $O(n^2)$ / average, worst | Tres grupos inmutables con pivote central, no Hoare in-place; devuelve lista nueva / Immutable three-group partition with middle pivot, not in-place Hoare; returns a new list |
| `merge_sort` | `Option(List(Int)) → Option(List(Int))` | $O(n\log n)$ en todos los casos / in all cases | Top-down estable, fusión con acumulador invertido; memoria auxiliar $O(n)$ / Stable top-down, reversed-accumulator merge; $O(n)$ auxiliary memory |
| `heap_sort` | `Option(List(Int)) → Option(List(Int))` | $O(n\log n\cdot\log_{32} n)$ | Max-heap plano persistente (`Dict(Int, Int)`), `sift_down` explícito; devuelve lista nueva / Persistent flat max-heap (`Dict(Int, Int)`), explicit `sift_down`; returns a new list |
| `red_black_tree_sort` | `Option(List(Int)) → Option(List(Int))` | construcción $O(n\log(d+1))$, emisión $\Theta(n)$ / build, emission | LLRB 2-3 persistente con contador de duplicados; nueva secuencia / Persistent 2-3 LLRB with duplicate counter; new sequence |
| `heap_build` — superficie de prueba / test surface | `Option(List(Int)) → Option(List(Int))` | $O(n\log_{32} n)$ | No es API de dominio; construye el max-heap y lo devuelve plano / Not a domain API; builds the max-heap and returns it flat |
| `heap_extract_step` — superficie de prueba / test surface | `Option(List(Int)), Int → Option(List(Int))` | $O(\log n\cdot\log_{32} n)$ | Extrae un máximo; exige `2 <= active <= longitud` / Extracts one maximum; requires `2 <= active <= length` |
| `rb_empty` / `rb_insert` / `rb_to_sequence` / `rb_root` — superficie de prueba / test surface | `RbTree` y / and `Int` | $O(1)$ / $O(\log(d+1))$ / $\Theta(n)$ / $O(1)$ | Árbol vacío, inserción completa con reparación y raíz negra, emisión in-order e inspector de solo lectura / Empty tree, complete insertion with repair and black root, in-order emission and a read-only inspector |

### Quick sort — partición en tres grupos / three-group partition

**ES (idea):** Quick sort elige un valor de la secuencia como **pivote** y reparte el resto en menores, iguales y mayores. Cada grupo es un subproblema independiente porque todo valor del grupo menor es menor que todo valor del grupo mayor; ordenar los grupos y concatenarlos con los iguales en medio da la secuencia ordenada. Los iguales quedan ya en su posición final, que es lo que evita el caso patológico de «todos iguales».

**EN (idea):** Quick sort picks one value of the sequence as the **pivot** and splits the rest into smaller, equal and greater. Each group is an independent subproblem because every value in the smaller group is below every value in the greater group; sorting the groups and concatenating them with the equal values in between yields the sorted sequence. Equal values are already in place, which avoids the pathological "all equal" case.

**ES (pasos e invariante):** `value_at_middle` obtiene el pivote del índice central con un recorrido; `groups` recorre la lista una vez y clasifica cada elemento con `<` y `>` —lo que queda fuera de ambas comparaciones es igual—; `quick_sort_impl` ordena los dos extremos y `list.flatten` concatena. La invariante del paso es que **ningún elemento se pierde ni se duplica**: `length(less) + length(equal) + length(greater) == length(values)`.

**EN (steps and invariant):** `value_at_middle` gets the pivot at the middle index with one traversal; `groups` walks the list once and classifies each element with `<` and `>` —whatever falls outside both comparisons is equal—; `quick_sort_impl` sorts both ends and `list.flatten` concatenates. The step invariant is that **no element is lost or duplicated**: `length(less) + length(equal) + length(greater) == length(values)`.

**ES (ejemplo razonado):** con `[3, 1, 2]`, el índice central es `1`, así que el pivote vale `1`. `groups` recorre los tres elementos: `3 > 1` va a *greater*, `1` cae en iguales y `2 > 1` también va a *greater*, luego `less = []`, `equal = [1]`, `greater = [2, 3]`. El subproblema `[2, 3]` toma el pivote `3`, deja `less = [2]` y devuelve `[2, 3]`. La concatenación final es `[] ++ [1] ++ [2, 3] = [1, 2, 3]`, que es exactamente lo que devuelve `quick_sort(Some([3, 1, 2]))` en la ejecución real: `[1, 2, 3]`.

**EN (worked example):** for `[3, 1, 2]` the middle index is `1`, so the pivot is `1`. `groups` yields `less = []`, `equal = [1]`, `greater = [2, 3]` (`3 > 1` and `2 > 1`). The subproblem `[2, 3]` picks `3` as pivot, leaves `less = [2]` and returns `[2, 3]`. The final concatenation is `[] ++ [1] ++ [2, 3] = [1, 2, 3]`, exactly what `quick_sort(Some([3, 1, 2]))` returns in the real run: `[1, 2, 3]`.

**ES (terminación y coste):** cada llamada recursiva recibe una lista estrictamente menor que la actual (el pivote sale de la lista por el grupo de iguales), así que la recursión termina; con todos los elementos iguales la primera partición deja los dos extremos vacíos. Cada nivel cuesta $O(n)$ en tamaño, acceso al medio, partición y reversión, y `list.flatten` copia las partes izquierdas. Como se hacen **dos** llamadas recursivas no se hereda la cota de pila $O(\log n)$ del buffer mutable: con partes equilibradas el coste es $O(n\log n)$ y con partes desequilibradas $O(n^2)$, que es el peor caso real de esta adaptación.

**EN (termination and cost):** every recursive call receives a strictly smaller list (the pivot leaves the list through the equal group), so recursion terminates; with all elements equal the first partition leaves both ends empty. Each level costs $O(n)$ in length, middle access, partition and reversal, and `list.flatten` copies the left parts. Because there are **two** recursive calls, the mutable buffer's $O(\log n)$ stack bound is not inherited: balanced splits cost $O(n\log n)$ and unbalanced ones $O(n^2)$, the real worst case of this adaptation.

**ES (mutabilidad y propiedad):** la entrada es una lista inmutable de Gleam: `quick_sort` no puede reordenarla. Devuelve una lista **nueva**, comparte los enteros y las colas intactas con la entrada y no conserva identidad de contenedor.

**EN (mutability and ownership):** the input is an immutable Gleam list: `quick_sort` cannot reorder it. It returns a **new** list, shares the integers and untouched tails with the input and keeps no container identity.

### Merge sort — división a la mitad y fusión / halving and merging

**ES (idea):** Merge sort no busca un pivote: divide la secuencia en dos mitades de tamaño parecido, ordena cada mitad con el mismo procedimiento y **fusiona** dos secuencias ya ordenadas tomando siempre la cabeza menor. La fusión es lo que convierte dos trozos ordenados en uno solo ordenado, y por eso el algoritmo no depende de la distribución de la entrada.

**EN (idea):** Merge sort does not look for a pivot: it splits the sequence into two halves of similar size, sorts each half with the same procedure and **merges** two already sorted sequences by always taking the smaller head. Merging is what turns two sorted pieces into one sorted whole, which is why the algorithm does not depend on the input distribution.

**ES (pasos e invariante):** `merge_sort_impl` corta con `list.take`/`list.drop` en `div(n, 2)`; `merge_acc` compara cabezas con `<=`, emite la izquierda en caso de empate y guarda lo emitido **al revés**; `reverse_onto` vuelca ese acumulador sobre la cola restante sin concatenar. La invariante de `merge_acc` es que `left ++ right` es permutación de lo ya emitido más lo que falta, y que lo emitido está ordenado y es menor o igual que cualquier valor pendiente.

**EN (steps and invariant):** `merge_sort_impl` cuts with `list.take`/`list.drop` at `div(n, 2)`; `merge_acc` compares heads with `<=`, emits the left one on ties and stores what it emitted **reversed**; `reverse_onto` pours that accumulator onto the remaining tail without concatenating. `merge_acc`'s invariant is that `left ++ right` is a permutation of what was emitted plus what is pending, and that the emitted prefix is sorted and less than or equal to any pending value.

**ES (ejemplo razonado):** `[4, 2, 1, 3]` se parte en `[4, 2]` y `[1, 3]`; la primera mitad se parte en `[4]` y `[2]`, y la fusión emite `2` y luego `4` → `[2, 4]`; la segunda mitad se parte en `[1]` y `[3]` → `[1, 3]`; la fusión final compara `1 < 2`, `2 < 3`, `3 < 4` y devuelve `[1, 2, 3, 4]`. Es el caso «secuencia de tamaño par» de la tabla.

**EN (worked example):** `[4, 2, 1, 3]` splits into `[4, 2]` and `[1, 3]`; the first half splits into `[4]` and `[2]`, and merging emits `2` then `4` → `[2, 4]`; the second half splits into `[1]` and `[3]` → `[1, 3]`; the final merge compares `1 < 2`, `2 < 3`, `3 < 4` and returns `[1, 2, 3, 4]`. This is the "even sized sequence" row of the table.

**ES (terminación y coste):** las mitades son estrictamente menores mientras haya dos o más elementos, y los casos base `[]` y `[_]` devuelven directamente. Hay $\log_2 n$ niveles y cada nivel fusiona $n$ elementos en total: $O(n\log n)$ en el mejor, el peor y el promedio. La secuencia auxiliar de fusión es $O(n)$, y como lo emitido se acumula invertido y se vuelca una sola vez, no hay concatenaciones repetidas.

**EN (termination and cost):** halves are strictly smaller while two or more elements remain, and the base cases `[]` and `[_]` return directly. There are $\log_2 n$ levels and each level merges $n$ elements in total: $O(n\log n)$ in the best, worst and average cases. The auxiliary merge buffer is $O(n)$, and since emitted values are accumulated reversed and poured once, there are no repeated concatenations.

**ES (mutabilidad y propiedad y estabilidad):** devuelve una lista nueva y no toca la entrada, también para cero y un elemento. Es **estable**: al preferir la izquierda cuando `first == second`, dos valores iguales conservan el orden relativo que tenían en la entrada.

**EN (mutability, ownership and stability):** it returns a new list and leaves the input untouched, including for zero and one element. It is **stable**: by preferring the left side when `first == second`, equal values keep their relative input order.

### Heap sort — max-heap plano con `sift_down` / flat max-heap with `sift_down`

**ES (idea):** Un montículo binario es un árbol binario completo guardado en una secuencia plana donde el hijo del índice `i` está en `2i + 1` y `2i + 2`. Su invariante —cada padre es mayor o igual que sus hijos— pone el máximo en la raíz, como una cola de prioridad que atiende primero al de mayor valor. Ordenar consiste en construir el montículo y luego **extraer** el máximo repetidamente: se cambia la raíz con el último elemento activo, se reduce el tramo activo y se hunde la nueva raíz hasta restaurar la invariante.

**EN (idea):** A binary heap is a complete binary tree stored in a flat sequence where the children of index `i` live at `2i + 1` and `2i + 2`. Its invariant —every parent is greater than or equal to its children— puts the maximum at the root, like a priority queue that serves the largest value first. Sorting means building the heap and then repeatedly **extracting** the maximum: swap the root with the last active element, shrink the active range and sift the new root down until the invariant holds again.

**ES (pasos e invariante):** `store_from_list` numera los valores en el mapa `índice → valor`; `heap_build_store` construye de abajo arriba desde `div(n, 2) - 1` con `build_loop` y `sift_down`; `extract_loop` repite intercambio y descenso desde `n - 1` hasta `1`; `store_to_list` recorre los índices en orden. Tras cada extracción la invariante es doble: el prefijo `[0, active)` sigue siendo un max-heap y el sufijo `[active, n)` está ordenado y no es menor que ningún valor del prefijo.

**EN (steps and invariant):** `store_from_list` numbers the values in the `index → value` map; `heap_build_store` builds bottom-up from `div(n, 2) - 1` with `build_loop` and `sift_down`; `extract_loop` repeats swap and sift from `n - 1` down to `1`; `store_to_list` walks the indices in order. After each extraction the invariant is twofold: the prefix `[0, active)` is still a max-heap and the suffix `[active, n)` is sorted and no smaller than any prefix value.

**ES (ejemplo razonado):** sobre `[4, 10, 3, 5, 1, 4]` la construcción devuelve el heap plano `[10, 5, 4, 4, 1, 3]` (raíz `10`, hijos `5` y `4`, y `4 >= 1`, `4 >= 3`). Una extracción con `active = 6` intercambia la raíz con el último (`10` ↔ `3`), reduce a `5` y hunde `3`: el resultado real es `[5, 4, 4, 3, 1, 10]`, donde `[5, 4, 4, 3, 1]` sigue siendo max-heap y `10` ya está en su sitio. La siguiente extracción da `[4, 3, 4, 1, 5, 10]`. Son los valores que devuelven `heap_build` y `heap_extract_step` en la ejecución de comprobación.

**EN (worked example):** on `[4, 10, 3, 5, 1, 4]` the build returns the flat heap `[10, 5, 4, 4, 1, 3]` (root `10`, children `5` and `4`, and `4 >= 1`, `4 >= 3`). One extraction with `active = 6` swaps the root with the last element (`10` ↔ `3`), shrinks to `5` and sifts `3` down: the real result is `[5, 4, 4, 3, 1, 10]`, where `[5, 4, 4, 3, 1]` is still a max-heap and `10` is in place. The next extraction yields `[4, 3, 4, 1, 5, 10]`. These are the values `heap_build` and `heap_extract_step` return in the verification run.

**ES (terminación y coste):** `sift_down` desciende de nivel en nivel dentro de un tramo finito y `build_loop`/`extract_loop` avanzan un índice hacia un límite, así que ambos terminan. Construir de abajo arriba cuesta $O(n)$ descensos amortizados; las $n$ extracciones cuestan $O(n\log n)$ descensos. **El coste real tiene un factor añadido**: Gleam no tiene array mutable en la biblioteca estándar, así que el «heap plano» se guarda en un `Dict(Int, Int)` persistente, con lecturas y escrituras $O(\log_{32} n)$. Un intercambio cuesta $O(\log_{32} n)$, un descenso $O(\log n\cdot\log_{32} n)$ y construir o extraer todo $O(n\log n\cdot\log_{32} n)$; cada llamada de la superficie de prueba convierte lista ↔ mapa en $O(n\log_{32} n)$. **No se le atribuyen las cotas del array mutable** y no se degrada a una lista enlazada indexada por recorrido, que costaría $O(n^2\log n)$.

**EN (termination and cost):** `sift_down` descends level by level inside a finite range and `build_loop`/`extract_loop` move an index towards a bound, so both terminate. Bottom-up construction costs $O(n)$ amortised sifts; the $n$ extractions cost $O(n\log n)$ sifts. **The real cost carries an extra factor**: Gleam has no mutable array in the standard library, so the "flat heap" is stored in a persistent `Dict(Int, Int)` with $O(\log_{32} n)$ reads and writes. A swap costs $O(\log_{32} n)$, one sift $O(\log n\cdot\log_{32} n)$ and building or extracting everything $O(n\log n\cdot\log_{32} n)$; each test-surface call converts list ↔ map in $O(n\log_{32} n)$. **The mutable array's bounds are not claimed** and the heap is not degraded into a traversal-indexed linked list, which would cost $O(n^2\log n)$.

**ES (mutabilidad y propiedad):** el mapa es persistente: cada intercambio crea un mapa nuevo que comparte las entradas no tocadas con el anterior, y como los mapas anteriores dejan de usarse, el recolector los libera. `heap_sort` devuelve una lista nueva y la entrada queda intacta, a diferencia del in-place de la referencia V1.

**EN (mutability and ownership):** the map is persistent: every swap creates a new map sharing the untouched entries with the previous one, and since older maps become unreachable the collector frees them. `heap_sort` returns a new list and the input stays intact, unlike the reference V1's in-place behaviour.

### Red-black tree sort — LLRB 2-3 persistente / persistent 2-3 LLRB

**ES (idea y por qué existe):** un árbol rojo-negro es un ABB **balanceado**: mantiene el orden de búsqueda binaria y, con las reglas de color, garantiza altura $O(\log n)$ aunque las claves lleguen ordenadas. Aquí no se pide búsqueda sino **ordenar conservando duplicados**: cada nodo guarda `key`, un `count` positivo y dos hijos, y el recorrido in-order emite la clave `count` veces. La variante LLRB (rojo-negro izquierdista, 2-3) representa los nodos 3 del árbol 2-3 como un enlace rojo inclinado a la izquierda, lo que hace la reparación local y corta: rotar a la izquierda, rotar a la derecha y recolorear.

**EN (idea and why it exists):** a red-black tree is a **balanced** BST: it keeps binary-search order and, through colour rules, guarantees $O(\log n)$ height even when keys arrive sorted. Search is not required here but **sorting while keeping duplicates**: each node stores `key`, a positive `count` and two children, and the in-order traversal emits the key `count` times. The LLRB (left-leaning red-black, 2-3) variant represents the 2-3 tree's 3-nodes as a left-leaning red link, which makes repair local and short: rotate left, rotate right and recolour.

**ES (pasos e invariante):** `insert` baja por el árbol comparando con `<` y `>` —un duplicado solo incrementa `count`— y reconstruye el camino con `Node(..current, …)`, compartiendo los subárboles que no cambian; `repair` aplica las tres reglas **en orden**, porque una rotación puede exponer la siguiente. Al terminar la inserción, `blacken` pinta la raíz de negro. Las invariantes verificadas son: raíz negra, hojas ausentes negras, ningún rojo con hijo rojo, igual altura negra en todos los caminos, orden ABB en todo el subárbol, ausencia de enlaces rojos derechos y suma de `count` igual al número de inserciones.

**EN (steps and invariant):** `insert` descends comparing with `<` and `>` —a duplicate only increments `count`— and rebuilds the path with `Node(..current, …)`, sharing unchanged subtrees; `repair` applies the three rules **in order**, since one rotation may expose the next. When insertion finishes, `blacken` paints the root black. The verified invariants are: black root, absent leaves black, no red node with a red child, equal black height on every path, BST order over the whole subtree, no right-leaning red links and `count` sums equal to the number of insertions.

**ES (ejemplo razonado):** insertar `3`, `1`, `2`. `3` entra como raíz negra; `1` entra como hijo izquierdo rojo; `2` entra como hijo derecho rojo de `1`, y la primera regla (`right` rojo, `left` no rojo) rota a la izquierda, con lo que `2` queda arriba con `1` a su izquierda; `blacken` repinta la raíz y el árbol queda `2` (negro) con hijos `1` y `3` (negros), que es el caso `[3, 1, 2]` —rotaciones combinadas— de la tabla de pruebas. El recorrido in-order emite `[1, 2, 3]`.

**EN (worked example):** inserting `3`, `1`, `2`. `3` enters as a black root; `1` enters as a red left child; `2` enters as a red right child of `1`, and the first rule (red `right`, non-red `left`) rotates left, leaving `2` on top with `1` to its left; `blacken` repaints the root and the tree becomes `2` (black) with children `1` and `3` (black), the `[3, 1, 2]` combined-rotations row of the test table. The in-order traversal emits `[1, 2, 3]`.

**ES (terminación y coste):** cada inserción recorre un camino de la raíz a una hoja ausente, que es finito, y `repair` aplica un número acotado de rotaciones; `emit` visita cada nodo una vez. Con `d` claves distintas y `n` valores hay $O(d)$ nodos: insertar cuesta $O(\log(d+1))$ por valor, así que construir el árbol cuesta $O(n\log(d+1))$, y emitir es $\Theta(n)$ porque crea una celda por valor. El árbol ocupa $O(d)$ nodos y la salida $O(n)$.

**EN (termination and cost):** each insertion walks a finite root-to-absent-leaf path and `repair` applies a bounded number of rotations; `emit` visits each node once. With `d` distinct keys and `n` values there are $O(d)$ nodes: inserting costs $O(\log(d+1))$ per value, so building the tree costs $O(n\log(d+1))$, and emitting is $\Theta(n)$ because it creates one cell per value. The tree occupies $O(d)$ nodes and the output $O(n)$.

**ES (mutabilidad y propiedad):** el árbol es **persistente**: `rb_insert` devuelve un `RbTree` nuevo y el anterior sigue siendo válido, como comprueba la prueba de persistencia. `RbTree` es un tipo **opaco** —la suite solo lo inspecciona con `rb_root` y los campos públicos de `Node`— y la secuencia de salida es nueva.

**EN (mutability and ownership):** the tree is **persistent**: `rb_insert` returns a new `RbTree` and the previous one stays valid, as the persistence test checks. `RbTree` is an **opaque** type —the suite only inspects it through `rb_root` and the public `Node` fields— and the output sequence is new.

---

## 🧩 Decisiones de diseño / Design decisions

| Decisión / Decision | Alternativa considerada / Alternative | Razón / Reason |
|---|---|---|
| Tres grupos `less`/`equal`/`greater` en quick | Hoare con dos índices sobre buffer mutable / Hoare with two indices on a mutable buffer | Gleam no tiene arrays mutables en la biblioteca estándar; los tres grupos resuelven la partición con un solo recorrido y tratan los duplicados en el mismo paso / Gleam has no mutable arrays in the standard library; three groups partition in a single pass and settle duplicates in the same step |
| `Dict(Int, Int)` como heap plano persistente / persistent flat heap | Lista enlazada indexada por recorrido, o árbol binario explícito / traversal-indexed linked list, or explicit binary tree | Un mapa persistente da acceso por índice en $O(\log_{32} n)$ sin recorrer el prefijo, lo que mantiene la forma plana y evita la degradación $O(n^2\log n)$ / A persistent map gives indexed access in $O(\log_{32} n)$ without walking the prefix, keeping the flat shape and avoiding the $O(n^2\log n)$ degradation |
| Fusión con acumulador invertido y `reverse_onto` | Concatenar la salida en cada paso / Concatenate the output at each step | Concatenar en cada elemento haría la fusión $O(n^2)$; volcar una vez mantiene $O(n)$ y la fusión de cola / Concatenating per element would make the merge $O(n^2)$; pouring once keeps it $O(n)$ and tail-recursive |
| LLRB con `count` por clave | Emitir duplicados como nodos separados / Emit duplicates as separate nodes | Un contador mantiene $O(d)$ nodos con $d$ claves distintas y conserva todas las repeticiones al emitir / A counter keeps $O(d)$ nodes with `d` distinct keys and preserves every duplicate on emission |
| `RbTree` opaco con campos públicos en `Node` | `RbTree` con raíz pública / `RbTree` with a public root | La opacidad impide construir árboles por fuera del módulo y los campos de `Node` bastan para que `test/` verifique las invariantes sin un `is_valid` opaco en `src/` / Opacity prevents building trees outside the module and `Node`'s fields suffice for `test/` to check invariants without an opaque `is_valid` in `src/` |
| Una suite agregada de 12 tests | Una suite por algoritmo / One suite per algorithm | Los 14 escenarios se comparten con una tabla y `run_sort_cases`, y heap y árbol tienen sus grupos propios; el runner es el mismo y propaga fallos / The 14 scenarios are shared through one table and `run_sort_cases`, and heap and tree have their own groups; the runner is the same and propagates failures |

---

## 🔀 Adaptaciones idiomáticas / Idiomatic adaptations

| Especificación / Specification | Adaptación / Adaptation | Justificación / Justification |
|---|---|---|
| Quick in-place con Hoare y pila $O(\log n)$ / In-place Hoare with $O(\log n)$ stack | Tres grupos sobre listas inmutables y **dos** llamadas recursivas / Three groups over immutable lists and **two** recursive calls | Las listas de Gleam son inmutables: ordenar in-place no es representable. El promedio sigue siendo $O(n\log n)$, pero la pila no queda acotada a $O(\log n)$; el peor caso real es $O(n^2)$ / Gleam lists are immutable: in-place sorting is not representable. The average stays $O(n\log n)$, but the stack is not bounded to $O(\log n)$; the real worst case is $O(n^2)$ |
| Heap plano con acceso $O(1)$ / Flat heap with $O(1)$ access | Mapa persistente índice → valor, acceso $O(\log_{32} n)$ / Persistent index → value map, $O(\log_{32} n)$ access | No hay array mutable en la biblioteca estándar; el mapa conserva la forma plana y su acceso es el de mejor coste verificable sin recorrer el prefijo. Las cotas se declaran con el factor real / There is no mutable array in the standard library; the map keeps the flat shape and offers the best verifiable access cost without walking the prefix. Bounds are declared with the real factor |
| `quick_sort`/`heap_sort` mutan y devuelven la misma secuencia / mutate and return the same sequence | Devuelven una lista nueva y preservan la entrada / Return a new list and preserve the input | Gleam no tiene mutación: la lista de entrada es inmutable y compartirla es seguro. Aplica a las cuatro operaciones / Gleam has no mutation: the input list is immutable and sharing it is safe. Applies to all four operations |
| `absent` como ausencia conceptual del pseudocódigo / `absent` as the pseudocode's conceptual absence | `Option(List(Int))`: `None` es ausente y `Some([])` la vacía presente / `Option(List(Int))`: `None` is absent and `Some([])` the present empty | Es la restricción del lenguaje prevista por la especificación: sin envoltorio no se puede distinguir «ausente» de «presente vacía» comparando listas, y `-1` o `[]` colisionarían con salidas válidas / This is the language restriction the specification anticipates: without a wrapper, "absent" cannot be told apart from "present empty" by comparing lists, and `-1` or `[]` would collide with valid outputs |
| Helper de paso `sift_down` y `heap_build` / `sift_down` and `heap_build` step helpers | `heap_build` y `heap_extract_step` públicos con precondiciones documentadas / public with documented preconditions | Vía B: `test/` no accede a privados, así que se declaran los helpers mínimos de paso que la especificación autoriza. No son API de dominio / Path B: `test/` cannot reach private functions, so the minimal step helpers the specification authorises are declared. They are not a domain API |
| Inspección de nodos y colores / node and colour inspection | `rb_empty`, `rb_insert`, `rb_to_sequence` y `rb_root` públicos, `RbTree` opaco y campos de `Node` públicos / public, opaque `RbTree` and public `Node` fields | Vía B para el árbol: la suite verifica invariantes leyendo nodos reales, nunca mediante un booleano opaco en `src/`. Se omiten `rb_free` (BEAM libera por recolección de basura) y `rb_parent` (no hace falta para las invariantes) / Path B for the tree: the suite verifies invariants by reading real nodes, never through an opaque boolean in `src/`. `rb_free` is omitted (BEAM frees by garbage collection) and so is `rb_parent` (not needed for the invariants) |
| `test/run_tests.ext` con un runner aparte / separate runner file | `main()` de gleeunit dentro de `test/efficient_sort_test.gleam` / gleeunit's `main()` inside the test module | En Gleam no hay un archivo de runner: `gleam test` ejecuta la `main` del módulo de pruebas y descubre todas las funciones `*_test` / Gleam has no runner file: `gleam test` runs the test module's `main` and discovers every `*_test` function |

---

## 🚨 Indicadores de fallo / Failure indicators

| Operación / Operation | Situación de fallo / Failure situation | Indicador / Indicator | Ejemplo / Example |
|---|---|---|---|
| `quick_sort`, `merge_sort`, `heap_sort`, `red_black_tree_sort` | Entrada ausente / Absent input | `None` (`Option` por restricción del lenguaje / by language restriction) | `quick_sort(None) → None` |
| `quick_sort`, `merge_sort`, `heap_sort`, `red_black_tree_sort` | Entrada vacía, `[0]` o `[-1]` / Empty input, `[0]` or `[-1]` | **No es fallo**: `Some(...)` / **Not a failure**: `Some(...)` | `heap_sort(Some([])) → Some([])`, `merge_sort(Some([-1])) → Some([-1])` |
| `heap_build` | Entrada ausente / Absent input | `None` | `heap_build(None) → None` |
| `heap_extract_step` | Entrada ausente, o `active < 2` o `active > longitud` / absent input, or `active < 2` or `active > length` | `None`, y la secuencia no se altera / and the sequence is left unchanged | `heap_extract_step(Some([3, 1, 2]), 4) → None` |
| `rb_insert`, `rb_to_sequence`, `rb_root` | No tienen entrada ausente: el árbol vacío es `rb_empty()` / No absent input: the empty tree is `rb_empty()` | No aplica / Not applicable | `rb_to_sequence(rb_empty()) → []` |

**ES:** No se usa `-1`, `[]`, `0` ni ningún centinela numérico como indicador de fallo: colisionarían con salidas válidas de la tabla de la especificación. Los errores de precondición de los helpers **no lanzan excepciones**: devuelven `None`, como exige el contrato.

**EN:** Neither `-1`, `[]`, `0` nor any numeric sentinel is used as a failure indicator: they would collide with valid outputs from the specification's table. Helper precondition failures **do not throw**: they return `None`, as the contract requires.

---

## ✅ Cobertura de pruebas / Test coverage

**ES:** El mapa es `unidad/variante → casos aplicables → grupo lógico → archivo/suite → runner`. Los 14 escenarios de ordenamiento se declaran **una vez** en `sort_cases()` ([`test/efficient_sort_test.gleam:15`](test/efficient_sort_test.gleam)) y `run_sort_cases` los aplica a las cuatro operaciones, que comparten contrato de ordenamiento; no se multiplican los escenarios propios del heap o del árbol por las cuatro operaciones. El runner es `gleeunit.main()` y propaga cualquier fallo al proceso.

**EN:** The map is `unit/variant → applicable cases → logical group → file/suite → runner`. The 14 sorting scenarios are declared **once** in `sort_cases()` ([`test/efficient_sort_test.gleam:15`](test/efficient_sort_test.gleam)) and `run_sort_cases` applies them to the four operations, which share the sorting contract; heap- or tree-specific scenarios are not multiplied across the four operations. The runner is `gleeunit.main()` and propagates any failure to the process.

| Caso de la especificación / Specification case | Cubierto / Covered | Prueba / Test | Notas / Notes |
|---|---|:--:|---|
| Secuencia desordenada / Unordered sequence | Sí / Yes | `quick_sort_test` (`:68`), `merge_sort_test` (`:72`), `heap_sort_test` (`:76`), `red_black_tree_sort_test` (`:80`) | Fila `:17` de `sort_cases()` / row `:17` |
| Secuencia con duplicados / Sequence with duplicates | Sí / Yes | los cuatro tests de ordenamiento / the four sorting tests | Fila `:18` / row `:18` |
| Todos iguales / All equal | Sí / Yes | los cuatro tests de ordenamiento / the four sorting tests | Fila `:26`; quick termina en una partición / row `:26`; quick finishes in one partition |
| Ascendente / Ascending | Sí / Yes | los cuatro tests de ordenamiento / the four sorting tests | Fila `:27` / row `:27` |
| Secuencia ordenada inversamente / Reverse-ordered sequence | Sí / Yes | los cuatro tests de ordenamiento / the four sorting tests | Fila `:28` / row `:28` |
| Secuencia de tamaño impar / Odd sized sequence | Sí / Yes | los cuatro tests de ordenamiento / the four sorting tests | Fila `:29` (`[3, 1, 2]`) / row `:29` |
| Secuencia de tamaño par / Even sized sequence | Sí / Yes | los cuatro tests de ordenamiento / the four sorting tests | Fila `:30` (`[4, 2, 1, 3]`) / row `:30` |
| Secuencia con negativos / Sequence with negatives | Sí / Yes | los cuatro tests de ordenamiento / the four sorting tests | Fila `:31` / row `:31` |
| Dos elementos / Two elements | Sí / Yes | los cuatro tests de ordenamiento / the four sorting tests | Filas `:32`, `:33` y `:34` / rows `:32`, `:33` and `:34` |
| Negativos repetidos / Repeated negatives | Sí / Yes | los cuatro tests de ordenamiento / the four sorting tests | Fila `:35` / row `:35` |
| Un solo elemento / Single element | Sí / Yes | los cuatro tests de ordenamiento / the four sorting tests | Fila `:36` / row `:36` |
| Vacía / Empty | Sí / Yes | los cuatro tests de ordenamiento / the four sorting tests | Fila `:37` / row `:37` |
| Entrada ausente, distinta de `[]`, `[0]` y `[-1]` / Absent input, distinct from `[]`, `[0]` and `[-1]` | Sí / Yes | `run_sort_cases` (`:41`) lo comprueba para las cuatro operaciones / checks it for the four operations | Afirmaciones en `:57`–`:64` / assertions at `:57`–`:64` |
| Propiedad: la entrada no cambia / Ownership: input unchanged | Sí / Yes | `run_sort_cases` (`:41`) | Compara la entrada con su copia para cada escenario / compares input with its copy for every scenario |
| Heap: padre $\ge$ hijos tras construir / parent $\ge$ children after build | Sí / Yes | `heap_build_test` (`:124`) | Usa `is_max_heap` y `same_frequencies`; tamaños pares e impares en `heap_inputs()` (`:114`) / uses `is_max_heap` and `same_frequencies`; even and odd sizes in `heap_inputs()` (`:114`) |
| Heap: invariante tras **cada** extracción / invariant after **each** extraction | Sí / Yes | `heap_extract_step_test` (`:137`) | Recorre `active` de `n` a `2` y verifica prefijo max-heap, sufijo ordenado, prefijo $\le$ sufijo y frecuencias / walks `active` from `n` to `2` and checks max-heap prefix, sorted suffix, prefix $\le$ suffix and frequencies |
| Heap: llamada inválida devuelve ausente / invalid call returns absent | Sí / Yes | `heap_extract_step_invalid_test` (`:167`) | `active` fuera de `[2, n]`, entrada ausente y vacía / `active` outside `[2, n]`, absent and empty input |
| Árbol: `[1, 2]` rotación izquierda / left rotation | Sí / Yes | `rb_insert_shapes_test` (`:309`) | Raíz `2` negra con `1` roja a la izquierda / black root `2` with red `1` on the left |
| Árbol: `[3, 2, 1]` rotación derecha y colores / right rotation and colours | Sí / Yes | `rb_insert_shapes_test` (`:309`) | Raíz `2` / root `2` |
| Árbol: `[3, 1, 2]` rotaciones combinadas / combined rotations | Sí / Yes | `rb_insert_shapes_test` (`:309`) | Raíz `2` / root `2` |
| Árbol: `[1..7]` propagación / propagation | Sí / Yes | `rb_insert_invariants_test` (`:283`) | `check_tree` tras cada inserción / after each insertion |
| Árbol: `[7..1]` propagación inversa / reverse propagation | Sí / Yes | `rb_insert_invariants_test` (`:283`) | `check_tree` tras cada inserción / after each insertion |
| Árbol: `[2, 2, 1, 3, 2]` contadores / counts | Sí / Yes | `rb_insert_invariants_test` (`:283`), `rb_insert_shapes_test` (`:309`) | Suma de `count` = inserciones; `count = 3` para la clave `2` / count sum = insertions; `count = 3` for key `2` |
| Árbol: invariantes tras **cada** inserción completa / invariants after **each** completed insertion | Sí / Yes | `rb_insert_invariants_test` (`:283`) con `check_tree` (`:246`) | Orden ABB con límites, raíz negra, rojo-rojo, altura negra, contadores positivos y enlaces rojos derechos / BST order with bounds, black root, red-red, black height, positive counts and right-leaning red links |
| Árbol: persistencia de la versión anterior / previous version persistence | Sí / Yes | `rb_insert_persistence_test` (`:302`) | Insertar en un árbol no altera el anterior / inserting into a tree does not alter the previous one |
| Árbol vacío / Empty tree | Sí / Yes | `rb_empty_test` (`:276`) | `rb_root` ausente y emisión vacía / absent `rb_root` and empty emission |
| Heap: bordes de `heap_build` / `heap_build` edges | Sí / Yes | `heap_build_edges_test` (`:336`) | Vacía y singleton presentes / present empty and singleton |

**ES:** Las 27 filas se reparten así: 12 escenarios de secuencia ordenada, la fila de ausencia, la comprobación de propiedad y 13 comprobaciones propias de heap y árbol. Se ejecutan como **12 tests** de gleeunit (4 de orden + 4 de heap + 4 de árbol). Los contadores no tienen que coincidir: una fila puede cubrirse con varias aserciones y un test cubre varias filas.

**EN:** The 27 rows break down as 12 sorted-sequence scenarios, the absence row, the ownership check and 13 heap- and tree-specific checks. They run as **12 gleeunit tests** (4 sorting + 4 heap + 4 tree). Counts need not match: one row may be covered by several assertions and one test covers several rows.

---

## ⚠️ Limitaciones conocidas / Known limitations

| Limitación / Limitation | Impacto / Impact | Alternativa o plan / Workaround or plan |
|---|---|---|
| Quick sin buffer mutable: no hereda la pila $O(\log n)$ ni el in-place / Quick without a mutable buffer: neither the $O(\log n)$ stack nor in-place | Peor caso $O(n^2)$ y $O(n)$ de memoria adicional en lugar de in-place / $O(n^2)$ worst case and $O(n)$ extra memory instead of in-place | Propia de la inmutabilidad de Gleam; se declara en _Adaptaciones idiomáticas_ y no incumple el contrato, que admite V2/V4 / Inherent to Gleam immutability; declared under _Idiomatic adaptations_ and does not breach the contract, which allows V2/V4 |
| Heap sobre mapa persistente: $O(\log_{32} n)$ por acceso / Heap over a persistent map: $O(\log_{32} n)$ per access | Construir y extraer cuesta $O(n\log n\cdot\log_{32} n)$ en vez de $O(n\log n)$ / building and extracting cost $O(n\log n\cdot\log_{32} n)$ instead of $O(n\log n)$ | El factor depende en la práctica de la profundidad de 32 vías del HAMT de `gleam/dict`; se declara el coste real y no se simula $O(1)$ / The factor depends in practice on `gleam/dict`'s 32-way HAMT depth; the real cost is declared and $O(1)$ is not simulated |
| Quick recursivo no es de cola / recursive quick is not tail-recursive | Consecuencias desequilibradas pueden consumir pila proporcional a $n$ / unbalanced splits can use stack proportional to $n$ | Las listas de Gleam son inmutables y cada nivel reduce el tamaño; no se requiere TCO para el contrato, y el caso práctico de esta fase son secuencias modestas / Gleam lists are immutable and each level shrinks the input; TCO is not required by the contract, and this phase's practical inputs are modest |
| Sin borrado balanceado ni cola de prioridad / No balanced deletion or priority queue | No aplica al contrato de ordenamiento / Not applicable to the sorting contract | La especificación las cita como ejercicios futuros, no como requisitos de 08 / The specification cites them as future exercises, not as requirements of 08 |

---

## 📝 Notas de implementación / Implementation Notes

### 🧊 Inmutabilidad, propiedad y copias / Immutability, ownership and copies

**ES:** Gleam no tiene mutación: `List(Int)` es inmutable y ninguna función puede alterar la lista recibida. Por eso las cuatro operaciones devuelven una lista nueva y la prueba de propiedad de `run_sort_cases` comprueba que la entrada coincide con su copia. Compartir enteros y colas intactas es seguro y no se fuerza ninguna copia profunda; el «contenedor nuevo» que pide la especificación para merge y rojo-negro es la lista resultante, no una clonación de valores.

**EN:** Gleam has no mutation: `List(Int)` is immutable and no function can alter the list it receives. That is why all four operations return a new list and `run_sort_cases`'s ownership assertion checks the input against its copy. Sharing integers and untouched tails is safe and no deep copy is forced; the "new container" the specification requires for merge and red-black is the resulting list, not a value clone.

### 🧱 Tipos propios: `Node` con contador y `RbTree` opaco / Own types: counted `Node` and opaque `RbTree`

**ES:** `Node` declara `key`, `count`, `color`, `left` y `right`; `count` es la **multiplicidad de la clave**, no el tamaño del subárbol, y `left`/`right` valen `None` en la hoja ausente. El árbol se envuelve en `RbTree`, un tipo opaco con un solo campo `root`, de modo que `test/` no puede construir árboles arbitrarios y solo los inspecciona por `rb_root` y los campos públicos de `Node`. No se usan nodos de biblioteca.

**EN:** `Node` declares `key`, `count`, `color`, `left` and `right`; `count` is the **key's multiplicity**, not the subtree size, and `left`/`right` are `None` at the absent leaf. The tree is wrapped in `RbTree`, an opaque type with a single `root` field, so `test/` cannot build arbitrary trees and only inspects them through `rb_root` and `Node`'s public fields. No library nodes are used.

### ♻️ Recursión, TCO y bucles / Recursion, TCO and loops

**ES:** Gleam no tiene `for`/`while`: toda iteración es recursión con `case`. Solo se optimizan las **llamadas de cola**. Son de cola `build_loop`, `extract_loop`, `collect_store`, `reverse_onto`, `merge_acc`, `repeat` y los recorridos de `emit`; no lo son `quick_sort_impl` (dos llamadas y `list.flatten`), `merge_sort_impl` (dos llamadas) ni `sift_down`, que es de cola pero se llama por nivel. La versión con acumulador de la fusión y la de `emit` tienen papel educativo: muestran cómo evitar concatenaciones repetidas y cómo construir el in-order al revés para anteponer en $O(1)$.

**EN:** Gleam has no `for`/`while`: all iteration is recursion with `case`. Only **tail calls** are optimised. `build_loop`, `extract_loop`, `collect_store`, `reverse_onto`, `merge_acc`, `repeat` and `emit`'s traversals are tail calls; `quick_sort_impl` (two calls plus `list.flatten`), `merge_sort_impl` (two calls) and `sift_down` (tail, but called per level) are not. The accumulator versions of the merge and of `emit` play an educational role: they show how to avoid repeated concatenations and how to build the in-order traversal backwards so prepending costs $O(1)$.

### 🧷 `None` como ausencia y no como éxito / `None` as absence, not success

**ES:** La Fase 1 no adopta `Option`/`Result` por estilo; aquí `Option(List(Int))` existe porque **sin envoltorio no se puede distinguir la entrada ausente de `Some([])`** al comparar listas, y la especificación lo autoriza explícitamente para esa restricción. `None` nunca significa «fallo numérico»: las cuatro operaciones devuelven la colección ordenada cuando tienen éxito. `run_sort_cases` verifica además que `Some([])`, `Some([0])` y `Some([-1])` producen resultados presentes y distintos de `None`.

**EN:** Phase 1 does not adopt `Option`/`Result` by style; here `Option(List(Int))` exists because **without a wrapper the absent input cannot be told apart from `Some([])`** when comparing lists, and the specification explicitly authorises it for that restriction. `None` never means "numeric failure": the four operations return the sorted collection on success. `run_sort_cases` additionally checks that `Some([])`, `Some([0])` and `Some([-1])` produce present results distinct from `None`.

### 🧪 Cómo funciona la suite / How the suite works

**ES:** Una tabla de 14 escenarios compartida por las cuatro operaciones mediante `run_sort_cases`, más grupos propios para heap y árbol. Cada paso del heap usa `is_max_heap` y `same_frequencies`, y el árbol se comprueba con `check_tree`, que calcula la altura negra (`black_height`) y verifica orden con límites de ancestros, rojo-rojo, contadores y enlaces derechos rojos. Cada test usa entradas aisladas, así que no hay estado compartido entre casos. El runner es `gleeunit.main()`: descubre todas las funciones `*_test` del módulo y hace fallar el proceso si alguna falla.

**EN:** One 14-row scenario table shared by the four operations through `run_sort_cases`, plus heap- and tree-specific groups. Every heap step uses `is_max_heap` and `same_frequencies`, and the tree is checked with `check_tree`, which computes black height (`black_height`) and checks order against ancestor bounds, red-red links, counts and right red links. Every test uses isolated inputs, so no state is shared between cases. The runner is `gleeunit.main()`: it discovers every `*_test` function in the module and fails the process if any test fails.

### 🔎 Superficie de prueba (Vía B) / Test surface (Path B)

**ES:** `test/` no accede a funciones privadas, así que el módulo expone los helpers mínimos que la especificación autoriza como superficie de prueba: `heap_build` y `heap_extract_step` para el heap, y `rb_empty`, `rb_insert`, `rb_to_sequence` y `rb_root` para el árbol. Sus precondiciones están documentadas en el código: `heap_extract_step` exige `2 <= active <= longitud` y devuelve `None` fuera de ese rango; `rb_insert` siempre devuelve un árbol con la raíz negra. No son API de dominio y no sustituyen a las cuatro operaciones, que siguen siendo la única superficie pública de negocio. **No hay `is_valid` opaco en `src/`**: las invariantes las comprueba `test/` leyendo nodos reales.

**EN:** `test/` cannot reach private functions, so the module exposes the minimal helpers the specification authorises as test surface: `heap_build` and `heap_extract_step` for the heap, and `rb_empty`, `rb_insert`, `rb_to_sequence` and `rb_root` for the tree. Their preconditions are documented in code: `heap_extract_step` requires `2 <= active <= length` and returns `None` outside that range; `rb_insert` always returns a tree with a black root. They are not a domain API and do not replace the four operations, which remain the only public business surface. **There is no opaque `is_valid` in `src/`**: invariants are checked by `test/` reading real nodes.

### 🚧 Restricciones de Gleam encontradas / Gleam restrictions met

**ES:** (1) No hay array mutable en la biblioteca estándar, de ahí el mapa para el heap plano; (2) no hay `for`/`while`, todo es recursión; (3) los `case` no admiten llamadas a funciones en las guardas, por eso las comparaciones se combinan con `case value < pivot, value > pivot` en lugar de guardas; (4) `Option`, `None` y `Some` no están en el preludio: hay que importarlos de `gleam/option`; (5) `gleam/dict` también se importa explícitamente; (6) `int.range` no incluye el límite superior, así que la prueba del heap construye la secuencia `n → 2` con `int.range`, `list.prepend` y `list.reverse`.

**EN:** (1) There is no mutable array in the standard library, hence the map for the flat heap; (2) there is no `for`/`while`, everything is recursion; (3) `case` clauses cannot call functions in guards, so comparisons are combined with `case value < pivot, value > pivot` instead of guards; (4) `Option`, `None` and `Some` are not in the prelude: they must be imported from `gleam/option`; (5) `gleam/dict` is imported explicitly too; (6) `int.range` excludes its upper bound, so the heap test builds the `n → 2` sequence with `int.range`, `list.prepend` and `list.reverse`.

### 💾 Memoria y asignación / Memory and allocation

**ES:** Se distingue memoria **auxiliar**, **salida** y **asignación acumulada**. Quick y heap crean $O(n)$ memoria adicional por nivel y por conversión; merge usa $O(n)$ de buffer de fusión; el árbol usa $O(d)$ nodos compartidos y la emisión crea $n$ celdas de salida. En BEAM la memoria la libera el recolector de basura: no hay `free` ni liberación manual, y por eso la especificación no autoriza `rb_free` en esta adaptación. Las estructuras persistentes comparten los subárboles y las entradas del mapa que no cambian, de modo que la asignación acumulada es mayor que la memoria máxima viva.

**EN:** **Auxiliary** memory, **output** and **cumulative allocation** are distinguished. Quick and heap allocate $O(n)$ extra memory per level and per conversion; merge uses an $O(n)$ merge buffer; the tree uses $O(d)$ shared nodes and emission creates $n$ output cells. On BEAM the garbage collector frees memory: there is no `free` or manual release, which is why the specification does not authorise `rb_free` for this adaptation. Persistent structures share unchanged subtrees and map entries, so cumulative allocation exceeds peak live memory.

### 🚫 Caso ausente y validación / Absent case and validation

**ES:** `absent` es ausencia conceptual, no la cadena `"absent"` ni `-1`. En Gleam se representa con `None` y se valida **antes** de leer el tamaño o el contenido: la primera rama del `case` de cada operación es `None -> None`. No hay excepciones de validación en la API de dominio. El dominio son los enteros representables por `Int`, y las comparaciones usan `<`, `>` y `==`, nunca resta de claves que pueda desbordar.

**EN:** `absent` is conceptual absence, not the string `"absent"` or `-1`. In Gleam it is represented by `None` and validated **before** reading size or contents: the first `case` branch of every operation is `None -> None`. There are no validation exceptions in the domain API. The domain is the integers representable by `Int`, and comparisons use `<`, `>` and `==`, never key subtraction that could overflow.

### 📁 Desviación de ubicación y nombres / Location and naming deviation

**ES:** El código vive en `src/` y las pruebas en `test/`, como pide la especificación; no hay `run_tests.ext` porque el runner de gleeunit es la función `main` del propio módulo de pruebas. Los nombres `quick_sort`, `merge_sort`, `heap_sort` y `red_black_tree_sort` son los del contrato; los tipos `Color`, `Node` y `RbTree` siguen el *naming* de Gleam (variantes en mayúscula y tipos en PascalCase) y los helpers privados usan *snake_case*.

**EN:** The code lives in `src/` and the tests in `test/`, as the specification asks; there is no `run_tests.ext` because gleeunit's runner is the test module's own `main` function. The names `quick_sort`, `merge_sort`, `heap_sort` and `red_black_tree_sort` are the contract's; the `Color`, `Node` and `RbTree` types follow Gleam naming (capitalised variants and PascalCase types) and private helpers use *snake_case*.

### 🌐 Otras implementaciones / Other implementations

Este proyecto también está implementado en otros lenguajes. Explora el [repositorio principal](https://github.com/yorche3/programming_languages) para ver todas las versiones.

This project is also implemented in other languages. Explore the [main repository](https://github.com/yorche3/programming_languages) to see all the versions.

---

## 🔍 Checklist de validación / Validation checklist

- [x] La suite nativa se ejecutó y su salida real está copiada en este README / Native suite was executed and its real output is copied into this README.
- [x] _Algoritmos y operaciones_ incluye explicación teórica (idea, invariantes, terminación, coste) y un ejemplo razonado para cada algoritmo / _Algorithms & Operations_ includes theoretical explanation (idea, invariants, termination, cost) and a worked example for each algorithm.
- [x] Cada caso de la especificación tiene su fila en _Cobertura de pruebas_ (u `Omitido` con razón) / Each specification case has its row in _Test coverage_ (or `Omitted` with a reason).
- [x] Cada desviación del pseudocódigo, de la representación (incluido `Option` por restricción para `absent`) o de la ubicación esperada está en _Adaptaciones idiomáticas_ / Each deviation from pseudocode, representation (including `Option` by restriction for `absent`) or expected location is in _Idiomatic adaptations_.
- [x] Cada operación con fallo posible y el coste real/mutabilidad están en _Indicadores de fallo_ y _Algoritmos y operaciones_ / Every fallible operation and the actual cost/mutability are in _Failure indicators_ and _Algorithms & Operations_.
- [x] No hay rutas absolutas del autor, credenciales ni salidas inventadas / No author absolute paths, credentials, or fabricated outputs.
- [x] Los enlaces relativos resuelven dentro del repositorio y el documento es bilingüe / Relative links resolve inside the repository and the document is bilingual.
- [x] Ninguna sección repite en bloque lo que ya dice la especificación / No section copies the specification in full.

---

## 📚 Referencias / References

| Tipo / Kind | Referencia / Reference |
|---|---|
| Especificación / Specification | [`docs/core/algorithms/08_Efficient_Sort.md`](https://github.com/yorche3/programming_languages/blob/main/docs/core/algorithms/08_Efficient_Sort.md) |
| Guía por familias / Family guide | [`docs/implementations/08_Efficient_Sort.md`](https://github.com/yorche3/programming_languages/blob/main/docs/implementations/08_Efficient_Sort.md) |
| Acta de evidencia / Evidence record | [`docs/evidence/algorithms/efficient_sort/gleam.md`](https://github.com/yorche3/programming_languages/blob/main/docs/evidence/algorithms/efficient_sort/gleam.md) |
| Primera base del lenguaje / First language reference | `data_structures_basics` — [`../data_structures_basics/README.md`](../data_structures_basics/README.md) |
| Segunda base del lenguaje / Second language reference | `numbers` — [`../../foundations/numbers/README.md`](../../foundations/numbers/README.md) |
| Módulo hermano del lenguaje / Sibling language module | `naive_sort` — [`../naive_sort/README.md`](../naive_sort/README.md) |
| Guía de inicialización / Initialisation guide | [`docs/core/00_Project_Initialization_Guide.md`](https://github.com/yorche3/programming_languages/blob/main/docs/core/00_Project_Initialization_Guide.md) |
| Adaptaciones idiomáticas / Idiomatic adaptations | [`docs/AGENT_Template.md`](https://github.com/yorche3/programming_languages/blob/main/docs/AGENT_Template.md) |
| Validación de la documentación / Documentation validation | [`docs/WORKFLOW.md`](https://github.com/yorche3/programming_languages/blob/main/docs/WORKFLOW.md) |
| Plantilla del README / README template | [`docs/README_Template.md`](https://github.com/yorche3/programming_languages/blob/main/docs/README_Template.md) |
| Documentación oficial del lenguaje / Language official docs | [Gleam Documentation](https://gleam.run/documentation/) · [gleeunit](https://hexdocs.pm/gleeunit/) · [gleam/dict](https://hexdocs.pm/gleam_stdlib/gleam/dict.html) |

---

*[← Volver a Algorithms Pure](../README.md) | [↑ Volver a Gleam Core](../../README.md)*

*🌐 [github.com/yorche3/programming_languages](https://github.com/yorche3/programming_languages) · [GitHub Pages](https://yorche3.github.io/programming_languages/)*
