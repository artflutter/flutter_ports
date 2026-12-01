# D3 ADR 0032: Native forms of d3-axis

- Status: accepted (2026-12-01): its code and the tests of section Tests pass.
- Date: 2026-12-01
- Supersedes: nothing
- Related: [D3 ADR 0007](0007-native-dart-forms.md), [D3 ADR 0014](0014-path-native-forms.md), [D3 ADR 0027](0027-scale-native-forms.md)

## Context

d3-axis 3.0.0 renders SVG reference lines (`<path class="domain">`, `<g class="tick">`, `<line>`,
`<text>`) into a DOM selection (`d3-selection`) or transition (`d3-transition`). It duck-types the
scale (`scale.ticks`, `scale.tickFormat`, `scale.bandwidth`, `scale.round`, `scale.copy`), accepts
variadic `tickArguments`, and coerces range endpoints with `+`. Flutter has no SVG DOM. A native
Dart port must separate pure-Dart axis layout computation from Flutter `Canvas` painting, keep every
public API statically typed with zero `dynamic`, zero `Object?`, and zero JS runtime, and support
all `flutter_d3_scale_port` scales cleanly.

## Decision

1. Package layout: `packages/flutter_d3_axis_port` is a standalone package depending on
   `flutter_d3_scale_port`, `flutter_d3_path_port`, `flutter_d3_time_port`, and Flutter.
   `lib/d3_axis.dart` is 100% pure Dart (zero Flutter import) and computes axis geometry, tick
   positions, labels, SVG domain paths, and `CanvasPath` drawing. `lib/flutter_d3_axis_port.dart`
   re-exports `d3_axis.dart` and adds native Flutter `Canvas` rendering (`paintAxis`, `AxisStyle`,
   `AxisPaintCache`, `D3AxisPainter`).
2. `enum AxisOrientation { top, right, bottom, left }` replaces the numeric orientation constants
   `1..4`, providing `direction` (`-1` for top/left, `+1` for right/bottom), `isHorizontal`, and
   `isVertical`.
3. `abstract interface class AxisScale<D>` replaces duck-typed JS scale inspection (`call(D)`,
   `range`, `domain`, `ticks`, `tickFormat`, `bandwidth`, `round`). Concrete static factories
   (`AxisScale.linear`, `log`, `pow`, `symlog`, `identity`, `radial`, `time`, `band`, `point`,
   `ordinal`, `custom`) and `.toAxisScale()` extensions adapt every `flutter_d3_scale_port` scale
   without `dynamic`.
4. `sealed class AxisTickSpec` (`AxisTickCount(num count, [String? specifier])`,
   `AxisTickInterval(TimeInterval interval, [String? specifier])`) replaces variadic
   `tickArguments`. `Axis<D>` exposes `ticksSpec`, chainable `ticksCount` and `ticksInterval`,
   defensive-copy `tickValues`, `tickFormat`, `tickSize`, `tickSizeInner`, `tickSizeOuter`,
   `tickPadding`, `offset` (default `0.5`, matching non-browser/1x DPR upstream), and `layout()`.
   Top-level factories `axisTop`, `axisRight`, `axisBottom`, and `axisLeft` accept `AxisScale<D>`;
   named `Axis` factories also accept concrete `flutter_d3_scale_port` scales directly.
5. `AxisTick<D>` (`value`, `position`, `label`) and `AxisLayout<D>` (`orientation`, `range0`,
   `range1`, `offset`, `tickSizeInner`, `tickSizeOuter`, `tickPadding`, `spacing`, `direction`,
   `ticks`, `tickPositions`, `domainPath()`, `drawDomain(CanvasPath)`, `drawTicks(CanvasPath)`,
   `draw(CanvasPath)`) are immutable value objects. Band/point scales center ticks with the exact
   upstream formula `bandOffset = max(0, bandwidth - offset * 2) / 2` (rounded when `scale.round`
   is true) plus `offset`.
6. Faster forms: `layout()` avoids `scale.copy()` and per-call closures, writes tick coordinates
   into a `Float64List` alongside a fixed-length tick list, and `draw`/`drawTo` emit domain and
   tick lines directly into `CanvasPath`/`UiPathContext` in one pass with no intermediate SVG
   string. Figures: `doc/performance.md`.
7. Flutter rendering: `paintAxis` and `D3AxisPainter` draw domain, ticks, optional gridlines, and
   aligned tick labels directly onto `Canvas`. `AxisPaintCache` reuses `Paint`, `UiPathContext`,
   and `TextPainter` instances keyed by `(label, TextStyle, TextDirection)` for zero-allocation
   steady-state frames.

## Rejected

- Porting `d3-selection` / SVG DOM nodes to drive `d3-axis`: Flutter renders to `Canvas`, not DOM.
- Accepting `Object` or `dynamic` scales and inspecting methods via reflection/closures: violates
  the hard static-typing invariant and defeats AOT/Wasm devirtualization.
- Calling `scale.copy()` on every `layout()` call: upstream only copies for DOM transition
  enter/exit tracking; immutable `AxisLayout<D>` snapshots all coordinates synchronously.

## Consequences

- `d3-transition` enter/exit animations are not part of the pure layout engine; Flutter apps
  animate scales or domain bounds with `AnimationController` and repaint `D3AxisPainter`.
- Upstream `snapshot-test.js` DOM HTML snapshots are verified natively by asserting `domainPath()`,
  tick positions, tick labels, spacing, and direction against the exact snapshot expectations.
- Upstream non-numeric string range coercion (`range([0, "500"])`) does not compile in typed Dart;
  its numeric twin (`range([0, 500])`) passes and the coercion note is recorded in `differences.md`.

## Tests

- `packages/flutter_d3_axis_port/test/axis_test.dart`
- `packages/flutter_d3_axis_port/test/snapshot_test.dart`
- `packages/flutter_d3_axis_port/test/upstream_test.dart`
- `packages/flutter_d3_axis_port/test/port/reference_test.dart`
- `packages/flutter_d3_axis_port/test/port/faster_forms_test.dart`
- `packages/flutter_d3_axis_port/test/port/canvas_painter_test.dart`
- `packages/flutter_d3_axis_port/test/port/typed_api_test.dart`
- `apps/d3_demo/test/axis_page_test.dart`
