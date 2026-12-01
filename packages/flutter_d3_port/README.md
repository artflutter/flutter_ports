# flutter_d3_port

A native Dart port of [D3](https://d3js.org) for Flutter. The port translates the D3 modules to
Dart: arrays, scales, shapes, paths, colors, time, geography, layouts and more. Flutter draws the
results with its own canvas. The package uses no WebView, no JavaScript and no network access at
runtime. The goal is one code base for every Flutter platform, also for web builds that compile to
WebAssembly.

This package is not [`d3`](https://pub.dev/packages/d3). That package wraps the JavaScript D3 3.5.10
for Dart 1 web apps. This package is also not the [`d4`](https://pub.dev/packages/d4) family of
packages. For the D3 packages that exist now and how they work, see the
[prior-art survey](https://github.com/artflutter/flutter_ports/blob/main/packages/flutter_d3_port/doc/prior-art/README.md).

CSV, TSV and custom-delimited text are available through the standalone
[flutter_d3_dsv_port](../flutter_d3_dsv_port/README.md), also re-exported here.
`csvParse` returns string-valued maps with column metadata; `csvParseAs<T>`
converts them into typed records or domain objects. `autoType` returns sealed
cell values, and `csvFormat` writes them back to text. The module has no runtime
dependencies and runs on native Dart, JavaScript and WebAssembly.

## Upstream

The port tracks D3 **7.9.0** (`d3Version`). Git submodules under `third_party/` pin the d3 bundle
and 33 other repositories: the 30 D3 modules, internmap, delaunator and robust-predicates. Each of
these repositories is at the newest release tag in the ranges of the d3 7.9.0 `package.json`.
[tool/port_sources.yaml](tool/port_sources.yaml) lists the 34 pins with their licenses and holders.

## License

ISC, the license of D3. [LICENSE](LICENSE) keeps the D3 notice of Mike Bostock. Some D3 modules
use other licenses or name other holders. Their notices go into [LICENSE](LICENSE) and
[REUSE.toml](https://github.com/artflutter/flutter_ports/blob/main/REUSE.toml) when the port of
their code starts. This project is not affiliated with the D3 project.

The bundle also exports [flutter_d3_dispatch_port](../flutter_d3_dispatch_port): fully typed `Dispatch<T>`, namespaced listeners and isolated copies (D3 ADR 0029).

The bundle also exports [flutter_d3_timer_port](../flutter_d3_timer_port):
typed frame timers, drift-corrected intervals and timeouts with an injectable
clock (D3 ADR 0030). The standalone Flutter barrel adds a Ticker bridge.

The bundle also exports [flutter_d3_ease_port](../flutter_d3_ease_port): the 31 easings of d3-ease with typed `EaseFunction`, `EasePoly`, `EaseBack` and `EaseElastic`, and Flutter curves (D3 ADR 0031).

The bundle also exports [flutter_d3_force_port](../flutter_d3_force_port): the force simulation of d3-force with typed nodes, links and the seven forces, and a Flutter repaint notifier (D3 ADR 0034).

The bundle exports `flutter_d3_polygon_port`: the five d3-polygon 3.0.1 geometry
operations with `PolygonPoint` double records and zero runtime dependencies
(D3 ADR 0033). The demo includes a Polygon tab with draggable vertices.

The bundle also exports [flutter_d3_axis_port](../flutter_d3_axis_port): pure-Dart
typed axis layout (`axisTop`, `axisRight`, `axisBottom`, `axisLeft`, `Axis<D>`,
`AxisLayout<D>`, `AxisTick<D>`) and native Flutter `Canvas` rendering (`paintAxis`,
`AxisStyle`, `D3AxisPainter`) (D3 ADR 0032).

The bundle also exports [flutter_d3_zoom_port](../flutter_d3_zoom_port): immutable
`ZoomTransform`, typed `ZoomBehavior` / `ZoomController` with `interpolateZoom`
flights, `rescaleX`/`rescaleY` scale helpers, `Matrix4` conversion,
`D3ZoomController`, and `D3ZoomView` (D3 ADR 0035).

The bundle also exports [flutter_d3_transition_port](../flutter_d3_transition_port): a DOM-free
transition scheduler for any Dart object, `D3Transition<T>` with named channels, staggered
timing, chained transitions, flat typed tweens and `end()` futures, and the Flutter helpers
`TransitionVsync` and `TransitionFrameNotifier` (D3 ADR 0039).

The bundle exports `flutter_d3_drag_port` (D3 ADR 0038): typed `DragBehavior<T>`,
immutable `DragEvent<T>`, subject offsets, concurrent pointers and gesture-local
dispatch. The standalone Flutter library adds `D3DragController<T>` and
`D3DragGestureDetector<T>`. All six source modules and the upstream export test
are ported; native tests and Node reference traces cover the DOM-free adaptation.

The standalone `flutter_d3_brush_port` implements d3-brush 3.0.0 with a pure Dart
selection state machine and native Flutter Canvas integration (D3 ADR 0037).
It supports xy/x/y selections, eight resize handles, typed events, timed moves
and allocation-free batch point filtering. `apps/d3_demo?tab=brush` demonstrates
2,400-point scatter brushing and a shared time-series overview.

The bundle also exports [flutter_d3_fetch_port](../flutter_d3_fetch_port): pure-Dart
typed HTTP data loaders (`text`, `buffer`/`bytes`, `blob`/`D3Blob`, `json`/`jsonAs`,
`dsv`/`csv`/`tsv` + `*As`, `xml`/`html`/`svg`, `FetchRequestInit`, `FetchStatusException`)
with injectable `http.Client`, plus Flutter `ui.Image` decoding and `AssetBundle`
helpers (D3 ADR 0036).

The bundle also exports [flutter_d3_selection_port](../flutter_d3_selection_port): a
100% pure-Dart typed virtual scene tree (`D3Node`), zero-`RegExp` CSS selector
matching, namespaces, `D3Local<T>`, namespaced node events, and the keyed/indexed
data-join engine (`select`, `selectAll`, `data`, `enter`, `exit`, `join`, `merge`,
`sort`, `order`, `raise`, `lower`), plus native Flutter `Canvas` scene rendering
(`D3ScenePainter`, `D3SceneRenderCache`, `D3SceneView`, `hitTestD3Scene`) (D3 ADR 0040).
