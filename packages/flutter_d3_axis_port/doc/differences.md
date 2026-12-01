# d3-axis port differences

This file lists the hunks of ported code that do not translate the upstream lines. Each hunk
carries the line comment `// DIVERGES(d3-axis): <ID>, <reason>`. `check:headers` pairs each marker
with a row of this file. A port-only file is not a row.

The ID starts with its category: `adapt`, `platform`, `js-semantics`, `harness` or
`not-followed`, as in the [D3 port](../../flutter_d3_port/doc/differences.md). The column "Upstream
file@version:lines" names the pin at which the porter last checked the row. Each bump checks every
row.

The port uses no JS runtime ([D3 ADR 0007](../../flutter_d3_port/doc/adr/0007-native-dart-forms.md)).
[D3 ADR 0032](../../flutter_d3_port/doc/adr/0032-axis-native-forms.md) gives the native forms of
the package.

| ID | Dart file and symbol | Upstream file@version:lines | Category | Reason | Pinning test | Re-check on bump |
|---|---|---|---|---|---|---|
| `adapt-axis-typed-api` | `lib/src/axis.dart` `AxisOrientation`, `AxisTickSpec`, `AxisScale`, `Axis`, `axisTop`, `axisRight`, `axisBottom`, `axisLeft`; `lib/src/identity.dart` `axisIdentity` | d3-axis `src/axis.js`@v3.0.0:3-174, `src/identity.js`@v3.0.0:1-3 | adapt | Replaces numeric orientation constants, duck-typed scale inspection, variadic `tickArguments`, and JS `+` coercion with statically typed `AxisOrientation`, `AxisScale<D>`, `AxisTickSpec` (`AxisTickCount`/`AxisTickInterval`), and `Axis<D>` with zero `dynamic` or `Object?`. Non-numeric range coercion (`range([0, "500"])` in `test/snapshots.js`) does not compile; its numeric equivalent (`range([0, 500])`) is verified directly. | `test/axis_test.dart`; `test/snapshot_test.dart`; `test/port/typed_api_test.dart` | Re-check new axis options, scale hooks, and test cases. |
| `adapt-axis-dom-free-layout` | `lib/src/axis.dart` `AxisTick`, `AxisLayout`, `Axis.layout` | d3-axis `src/axis.js`@v3.0.0:27-115 | adapt | Replaces SVG DOM selection/transition mutation (`d3-selection`, `d3-transition`, `this.__axis`, `window.devicePixelRatio`) with a pure-Dart immutable `AxisLayout<D>` containing ticks, positions, labels, spacing, direction, SVG `domainPath()`, and `CanvasPath` emitters (`drawDomain`, `drawTicks`, `draw`). Default `offset` is `0.5`, matching non-browser / 1x DPR upstream. Flutter rendering lives in `lib/src/ui/axis_painter.dart`. | `test/snapshot_test.dart`; `test/port/reference_test.dart`; `test/port/canvas_painter_test.dart` | Re-check SVG domain path formula, band centering, and default offset. |
| `adapt-axis-fast-forms` | `lib/src/axis.dart` `Axis.layout`, `Axis.computeTickPositions`, `Axis.drawTo`, `AxisLayout.drawDomain`, `AxisLayout.drawTicks`, `AxisLayout.draw` | d3-axis `src/axis.js`@v3.0.0:43-105 | adapt | Avoids per-call `scale.copy()` and `center`/`number` closures, emits tick coordinates directly into `Float64List` alongside pre-sized tick lists, and batches domain and tick line segments directly into `CanvasPath`/`UiPathContext` in one pass with no intermediate SVG string allocation. | `test/port/faster_forms_test.dart` against `test/port/baseline_axis.dart` | Re-measure `doc/performance.md` and re-check parity against baseline. |
