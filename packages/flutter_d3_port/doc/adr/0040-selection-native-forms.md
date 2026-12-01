# D3 ADR 0040: Native forms of d3-selection

- Status: accepted (2026-12-01): its code and the tests of section Tests pass.
- Date: 2026-12-01
- Supersedes: nothing
- Related: [D3 ADR 0007](0007-native-dart-forms.md), [D3 ADR 0008](0008-module-packages.md), [D3 ADR 0032](0032-axis-native-forms.md), [D3 ADR 0035](0035-zoom-native-forms.md)

## Context

`d3-selection` 3.0.0 is the foundation of D3's DOM layer (`porting-flow.md` §2.15): it joins typed data arrays to a hierarchy of elements via keyed or index-based `enter`/`update`/`exit` partitions, queries elements with CSS selectors, tracks XML namespaces and node-scoped `local` state, registers namespaced event listeners, and resolves pointer coordinates. Dart and Flutter have no browser DOM, `document`, `window`, `innerHTML`, or `jsdom`, and the workspace forbids `dynamic`, `Object?` escape hatches where generics apply, and JS runtimes.

Resolving `porting-flow.md` §2.15 for `d3-selection` requires a pure-Dart, DOM-free retained-mode virtual scene tree paired with a native Flutter `Canvas` scene painter.

## Decision

1. **Standalone package with zero D3 runtime dependencies (`packages/flutter_d3_selection_port`):** Ports `d3-selection` v3.0.0 as an independent workspace package following D3 ADR 0008. `lib/d3_selection.dart` is 100% pure Dart (zero Flutter, `dart:ui`, or `dart:io` imports; compiles on VM, AOT, dart2js, and dart2wasm). `lib/flutter_d3_selection_port.dart` re-exports `d3_selection.dart` and adds native Flutter `Canvas` rendering.
2. **Retained-mode virtual scene tree (`D3Node`):** A lightweight, mutable scene-graph node carrying `tag`, `tagName`, `namespace`, `id`, `classes`, `attributes`, `styles`, `textContent`, `parent`, `children`, `datum` (with typed `datumAs<D>()` / `setDatum<D>()` / `clearDatum()`), `appendChild`, `insertBefore`, `removeChild`, `cloneNode`, `matches`, `querySelector`, `querySelectorAll`, `compareDocumentPosition`, typed property metadata, namespaced event listeners, and a monotonic `revision` counter for render-cache invalidation.
3. **Zero-`RegExp` CSS selector subset (`selector`, `selectorAll`, `matcher`):** Supports universal (`*`), tag, `#id`, `.class`, attribute (`[attr]`, `[attr=val]`, `[attr~=val]`, `[attr^=val]`, `[attr$=val]`, `[attr*=val]`), structural pseudo-classes (`:first-child`, `:last-child`), compound selectors, descendant (`A B`) and child (`A > B`) combinators, and comma-separated selector lists. Single-tag, `#id`, `.class`, and `tag.class` selectors take a zero-`RegExp`, zero-allocation ASCII fast path.
4. **Fully statically typed selections and data joins (`D3Selection<D>`, `D3DataJoin<D>`, `D3EnterSelection<D>`, `D3EnterNode<D>`):**
   - `D3Selection<D>` parameterizes bound datum type `<D>` with zero `dynamic`. Getter/setter methods split cleanly without JS arity overloading (`getAttr`/`attr`/`attrBy`, `getStyle`/`style`/`styleBy`, `getClassed`/`classed`/`classedBy`, `getText`/`text`/`textBy`, `getProperty`/`property`/`propertyBy`, `getDatum`/`datum`/`datumBy`, `getOn`/`on`/`off`/`dispatch`/`dispatchBy`, `data`/`dataBy`/`dataValues`).
   - `data<N>(List<N> values, {String Function(N datum, int index)? key, ...})` returns `D3DataJoin<N>` (extending `D3Selection<N>`), exposing typed `enter()` (`D3EnterSelection<N>` backed by `D3EnterNode<N>` placeholders with `next` insertion pointers), `update()` (`D3Selection<N>`), `exit()` (`D3Selection<N?>`), and `.join(tag: ..., enter: ..., update: ..., exit: ...)`.
   - Implements full multi-group selection semantics: `select`/`selectBy`, `selectAll`/`selectAllAs`/`selectAllBy`, `selectChild`/`selectChildren`, `filter`/`filterBy`, `merge`, `sort`, `order`, `raise`, `lower`, `append`/`appendBy`, `insert`/`insertBy`, `remove`, `clone`, `each`, `call`, `empty`, `size`, `node`, `nodes`, `dataValues`.
5. **Typed `D3Local<T>`, namespaces, events, and pointers:**
   - `local<T>()` returns `D3Local<T>` with `get(D3Node) -> T?`, `set(D3Node, T) -> T`, `remove(D3Node) -> bool`, walking ancestor `parent` links without dynamic property bags.
   - `namespaces` (`xhtml`, `svg`, `xlink`, `xml`, `xmlns`) and `namespace(String)` return a sealed/typed `D3NamespaceName` (`D3QualifiedName` or `D3LocalName`).
   - `D3Event<T>` and `D3EventListener<D, T>` implement namespaced `type.name` listener registration, removal, and bubbling/capture dispatch.
   - `D3PointerEvent`, `sourceEvent`, `pointer`, and `pointers` return typed `(double x, double y)` records (`D3Point`).
6. **Unused and browser-only upstream files:**
   - `src/identity.js` is unused upstream (`n/a`, matching `parity.md`).
   - `src/window.js` and browser-DOM-only features (`global document`, `window`, `innerHTML`, `getComputedStyle`, `createSVGPoint`/`getScreenCTM`, live `NodeList`/`HTMLCollection`, untyped JS object nodes) are documented as `diverges`/`n/a` in `doc/differences.md` and skipped in upstream tests with explicit `diverges: adapt-selection-native-scene` reasons.
7. **Faster forms:** Zero-`RegExp` fast-path matcher for single tag / `#id` / `.class` / `tag.class` selectors, O(n) single-pass hash-map keyed `data()` join without intermediate key-list churn, fast in-place `order()`/`sort()`/`merge()` avoiding redundant tree detachment, compact lazily allocated attribute/style/class storage on `D3Node`, and cached `D3ScenePainter` traversal. Figures: `packages/flutter_d3_selection_port/doc/performance.md`.
8. **Native Flutter `Canvas` layer (`lib/flutter_d3_selection_port.dart`):** Provides `D3ScenePainter`, `D3SceneRenderCache`, `D3SceneView`, and `hitTestD3Scene` rendering `D3Node` trees (`svg`, `g`, `rect`, `circle`, `line`, `path`, `text`) directly onto Flutter's `Canvas` with revision-keyed caching of parsed colors, transforms, `Path`s, and `TextPainter`s, pre-allocated `Paint` instances, and `RepaintBoundary` + `Listenable` repainting with zero widget rebuilds.

## Rejected

- Emulating browser `Document`/`Window`/`HTMLElement`/`innerHTML` or depending on `dart:js_interop`/`package:web`: fails on native mobile/desktop AOT and introduces dynamic DOM overhead.
- Using `dynamic` or untyped `Map<String, Object?>` selections for `data()`/`attr()`/`on()`: violates the workspace's hard static typing requirement.
- Re-parsing CSS colors, transforms, and `TextPainter`s on every `Canvas.paint()` call or calling `setState` on hover/data-join ticks: causes frame drops during high-frequency updates.

## Consequences

- Resolves `porting-flow.md` §2.15 with a lightweight pure-Dart retained scene graph and Flutter `Canvas` renderer.
- All 42 upstream test files (236 cases) run natively on VM, Chrome JS, and Chrome Wasm without jsdom, with only genuinely browser-DOM-only cases skipped under `diverges: adapt-selection-native-scene`.
- Subsequent DOM-layer modules (`d3-transition`, etc.) can build directly on `D3Node` and `D3Selection<D>`.

## Tests

- `packages/flutter_d3_selection_port/test/**/*_test.dart` (42 ported upstream test files)
- `packages/flutter_d3_selection_port/test/upstream_test.dart`
- `packages/flutter_d3_selection_port/test/port/reference_test.dart`
- `packages/flutter_d3_selection_port/test/port/faster_forms_test.dart`
- `packages/flutter_d3_selection_port/test/port/scene_painter_test.dart`
- `apps/d3_demo/test/selection_page_test.dart`
