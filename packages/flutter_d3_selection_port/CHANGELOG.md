## 0.1.0

- Initial standalone native Dart and Flutter port of `d3-selection` v3.0.0
  (D3 ADR 0040) with zero D3 runtime dependencies.
- Pure-Dart `package:flutter_d3_selection_port/d3_selection.dart`:
  - Retained-mode virtual scene tree (`D3Node`), CSS selector engine
    (`selector`, `selectorAll`, `matcher`) with zero-`RegExp` fast paths,
    XML namespaces (`namespace`, `namespaces`), scoped `D3Local<T>`,
    namespaced event `on`/`dispatch`, typed `pointer`/`pointers` returning
    `(double x, double y)` records, and the full keyed/indexed data-join
    engine (`select`, `selectAll`, `D3Selection<D>`, `D3DataJoin<D>`,
    `D3EnterSelection<D>`, `D3EnterNode<D>`).
- Native Flutter `package:flutter_d3_selection_port/flutter_d3_selection_port.dart`:
  - `D3ScenePainter`, `D3SceneRenderCache`, `D3SceneView`, and
    `hitTestD3Scene` rendering `D3Node` trees (`svg`, `g`, `rect`, `circle`,
    `line`, `path`, `text`) directly onto Flutter's `Canvas`.
