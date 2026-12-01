# flutter_d3_port

A complete, native, statically typed Dart and Flutter port of [D3](https://d3js.org) **v7.9.0**
covering all **30 D3 modules** (all **34 upstream repositories**, including `internmap`,
`delaunator`, and `robust-predicates`).

- **Zero WebView, zero JavaScript, zero `dynamic`:** every algorithm runs natively as typed Dart
  code across Android, iOS, macOS, Windows, Linux, Web (JavaScript), and WebAssembly (`dart2wasm`).
- **Two clean entry points, zero symbol collisions:**
  - `package:flutter_d3_port/d3.dart` — 100% pure Dart (zero Flutter or `dart:ui` imports),
    re-exporting all 30 pure module libraries plus `d3Version`.
  - `package:flutter_d3_port/flutter_d3_port.dart` — everything in `d3.dart` plus every Flutter
    `Canvas` painter, `dart:ui.Path` / `Color` / `Matrix4` / `Curve` adapter, `Ticker` bridge,
    `AssetBundle` / `ui.Image` loader, and interactive gesture widget (`D3ZoomView`, `D3BrushView`,
    `D3DragGestureDetector`, `D3SceneView`).
- **Modular by design:** every module is also published as its own standalone `flutter_d3_*_port`
  package on pub.dev, just like on npm, so apps can depend on `flutter_d3_port` for the entire
  suite or pull in individual modules directly.

This package is not [`d3`](https://pub.dev/packages/d3) (a legacy Dart 1 JS wrapper for D3 3.5.10)
and is not affiliated with the [`d4`](https://pub.dev/packages/d4) family of packages.

## Quick start

```yaml
dependencies:
  flutter_d3_port: ^0.1.0
```

### Pure Dart (scales, axes, shapes, colors, geography, force simulation, zoom)

```dart
import 'package:flutter_d3_port/d3.dart';

void main() {
  // 1. Scales + Axes + Colors + Shapes
  final values = <double>[12, 28, 19, 44, 36, 52];
  final x = scaleLinear(domain: [0, values.length - 1], range: [40, 360]);
  final y = scaleLinear(domain: [0, max(values) ?? 1], range: [200, 20]).nice();

  final xAxis = axisBottom(x.toAxisScale()).ticksCount(5).layout();
  final strokeColor = interpolateViridis(0.75).formatHex();

  final curvePath = (line<int>()
        ..x = ((i, _, _) => x(i))
        ..y = ((i, _, _) => y(values[i]))
        ..curve = curveCatmullRom)(range(values.length).map((v) => v.toInt()));

  // 2. Geographic projection
  final projection = geoOrthographic()..rotate = const (-20, -35, 0);
  final globeSvg = geoPath(projection)(const GeoSphere());

  // 3. Force-directed simulation (headless, deterministic)
  final nodes = [SimulationNode(), SimulationNode(), SimulationNode()];
  final sim = forceSimulation(nodes)
    ..stop()
    ..force('charge', forceManyBody()..strengthConst(-60))
    ..force('center', forceCenter(200, 120))
    ..tick(30);

  // 4. 2D zoom transform and rescaled axis
  final tx = zoomIdentity.translate(40, 10).scale(2.5);
  final zoomedX = tx.rescaleX(x);

  print('Axis ticks: ${xAxis.ticks.length}, color: $strokeColor');
  print('Line SVG: $curvePath');
  print('Globe path length: ${globeSvg?.length ?? 0}');
  print('Node 0 after 30 ticks: (${sim.nodes.first.x}, ${sim.nodes.first.y})');
  print('Zoomed domain: ${zoomedX.domain}');
}
```

### Flutter Canvas & Gestures (zero SVG string parsing)

Import `flutter_d3_port.dart` with a prefix (`as d3`) alongside `package:flutter/material.dart` so
D3's `Color`, `Path`, `Axis`, and `Curve` types stay distinct from Flutter's:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_d3_port/flutter_d3_port.dart' as d3;

class ZoomableLineCard extends StatefulWidget {
  const ZoomableLineCard({super.key});

  @override
  State<ZoomableLineCard> createState() => _ZoomableLineCardState();
}

class _ZoomableLineCardState extends State<ZoomableLineCard> {
  final d3.D3ZoomController _zoom = d3.D3ZoomController(
    scaleExtent: const (0.5, 8.0),
  );
  final d3.AxisPaintCache _axisCache = d3.AxisPaintCache();

  @override
  void dispose() {
    _zoom.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return d3.D3ZoomView(
      controller: _zoom,
      child: CustomPaint(
        painter: _LinePainter(zoom: _zoom, axisCache: _axisCache),
        size: const Size(420, 260),
      ),
    );
  }
}

class _LinePainter extends CustomPainter {
  _LinePainter({required this.zoom, required this.axisCache})
    : super(repaint: zoom);

  final d3.D3ZoomController zoom;
  final d3.AxisPaintCache axisCache;

  @override
  void paint(Canvas canvas, Size size) {
    final baseX = d3.scaleLinear(domain: [0, 5], range: [40, size.width - 16]);
    final x = zoom.value.rescaleX(baseX);
    final y = d3.scaleLinear(domain: [0, 60], range: [size.height - 28, 16]);

    // Paint bottom axis directly to Canvas with cached TextPainters.
    final layout = d3.axisBottom(x.toAxisScale()).ticksCount(6).layout();
    d3.paintAxis(
      canvas,
      layout,
      origin: Offset(0, size.height - 28),
      cache: axisCache,
    );

    // Emit shape geometry straight into dart:ui.Path without SVG strings.
    final series = const <(double, double)>[
      (0, 12),
      (1, 28),
      (2, 19),
      (3, 44),
      (4, 36),
      (5, 52),
    ];
    final path = (d3.line<(double, double)>()
          ..x = ((p, _, _) => x(p.$1))
          ..y = ((p, _, _) => y(p.$2))
          ..curve = d3.curveMonotoneX)
        .toUiPath(series);

    canvas.drawPath(
      path,
      Paint()
        ..color = d3.interpolateTurbo(0.25).toUiColor()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
  }

  @override
  bool shouldRepaint(covariant _LinePainter oldDelegate) => false;
}
```

## All 30 standalone packages

Every D3 v7.9.0 module is published individually on pub.dev and re-exported by `flutter_d3_port`:

| D3 Module | Upstream | Pub Package | Highlights |
|---|---|---|---|
| `d3-array` (+ `internmap`) | 3.2.4 / 2.0.3 | [`flutter_d3_array_port`](https://pub.dev/packages/flutter_d3_array_port) | Statistics, `fsum`/`Adder`, `bisector`, `quickselect`, `ticks`, `bin`, `group`/`rollup`, `InternMap`/`InternSet`, `blur` |
| `d3-axis` | 3.0.0 | [`flutter_d3_axis_port`](https://pub.dev/packages/flutter_d3_axis_port) | Pure typed `AxisLayout<D>` + `paintAxis` / `D3AxisPainter` with `AxisPaintCache` |
| `d3-brush` | 3.0.0 | [`flutter_d3_brush_port`](https://pub.dev/packages/flutter_d3_brush_port) | 1D/2D brush state machine, 8 resize handles, batch point filtering, `D3BrushView` |
| `d3-chord` | 3.0.1 | [`flutter_d3_chord_port`](https://pub.dev/packages/flutter_d3_chord_port) | `chord`, `chordDirected`, `chordTranspose`, `ribbon`, `ribbonArrow`, direct `toUiPath` |
| `d3-color` | 3.1.0 | [`flutter_d3_color_port`](https://pub.dev/packages/flutter_d3_color_port) | Immutable `Rgb`, `Hsl`, `Lab`, `Hcl`, `Cubehelix` + `toUiColor()` / `toD3Rgb()` |
| `d3-contour` | 4.0.2 | [`flutter_d3_contour_port`](https://pub.dev/packages/flutter_d3_contour_port) | Marching squares `contours` & 2D kernel `contourDensity` |
| `d3-delaunay` (+ `delaunator`, `robust-predicates`) | 6.0.4 / 5.1.0 / 3.0.3 | [`flutter_d3_delaunay_port`](https://pub.dev/packages/flutter_d3_delaunay_port) | Exact `orient2d` Delaunay triangulation, Voronoi cells, direct `toUiPath` |
| `d3-dispatch` | 3.0.1 | [`flutter_d3_dispatch_port`](https://pub.dev/packages/flutter_d3_dispatch_port) | Zero-dependency typed `Dispatch<T>` with namespaced `type.name` callbacks |
| `d3-drag` | 3.0.0 | [`flutter_d3_drag_port`](https://pub.dev/packages/flutter_d3_drag_port) | Multi-touch `DragBehavior<T>`, `D3DragController<T>`, `D3DragGestureDetector<T>` |
| `d3-dsv` | 3.0.1 | [`flutter_d3_dsv_port`](https://pub.dev/packages/flutter_d3_dsv_port) | RFC 4180 CSV/TSV/custom delimiter parser & formatter, `csvParseAs<T>`, sealed `autoType` |
| `d3-ease` | 3.0.1 | [`flutter_d3_ease_port`](https://pub.dev/packages/flutter_d3_ease_port) | All 31 easing functions + Flutter `Curve` / `D3EaseCurve` adapters |
| `d3-fetch` | 3.0.1 | [`flutter_d3_fetch_port`](https://pub.dev/packages/flutter_d3_fetch_port) | Typed HTTP `text`/`bytes`/`blob`/`json`/`csv`/`tsv`/`xml` + `ui.Image` & `AssetBundle` loaders |
| `d3-force` | 3.0.0 | [`flutter_d3_force_port`](https://pub.dev/packages/flutter_d3_force_port) | Velocity Verlet simulation, all 7 forces, flat Barnes-Hut quadtree, `ForceSimulationNotifier` |
| `d3-format` | 3.1.2 | [`flutter_d3_format_port`](https://pub.dev/packages/flutter_d3_format_port) | SI prefixes, precision helpers, and all 59 upstream locales as `const` Dart objects |
| `d3-geo` | 3.1.1 | [`flutter_d3_geo_port`](https://pub.dev/packages/flutter_d3_geo_port) | Spherical math, projections, clipping, graticules, `geoPath`, direct `toUiPath` |
| `d3-hierarchy` | 3.1.2 | [`flutter_d3_hierarchy_port`](https://pub.dev/packages/flutter_d3_hierarchy_port) | `hierarchy`, `stratify`, `tree`, `cluster`, `treemap` (6 tilings), `partition`, `pack` |
| `d3-interpolate` | 3.0.1 | [`flutter_d3_interpolate_port`](https://pub.dev/packages/flutter_d3_interpolate_port) | Typed numeric, color-space, basis, date, array, `interpolateZoom`, and `Matrix4` transform interpolation |
| `d3-path` | 3.1.0 | [`flutter_d3_path_port`](https://pub.dev/packages/flutter_d3_path_port) | Canvas 2D `Path` serializer + direct `UiPathContext` (`dart:ui.Path`) |
| `d3-polygon` | 3.0.1 | [`flutter_d3_polygon_port`](https://pub.dev/packages/flutter_d3_polygon_port) | `polygonArea`, `polygonCentroid`, `polygonHull`, `polygonContains`, `polygonLength` on double records |
| `d3-quadtree` | 3.0.1 | [`flutter_d3_quadtree_port`](https://pub.dev/packages/flutter_d3_quadtree_port) | Typed 2D spatial quadtree with `find`, `visit`, `visitAfter`, and `removeAll` |
| `d3-random` | 3.0.1 | [`flutter_d3_random_port`](https://pub.dev/packages/flutter_d3_random_port) | Bit-exact `randomLcg` plus uniform, normal, logNormal, bates, irwinHall, gamma, beta, Poisson, etc. |
| `d3-scale` | 4.0.2 | [`flutter_d3_scale_port`](https://pub.dev/packages/flutter_d3_scale_port) | Linear, pow, sqrt, log, symlog, radial, time, utc, sequential, diverging, quantize, quantile, threshold, ordinal, band, point |
| `d3-scale-chromatic` | 3.1.0 | [`flutter_d3_scale_chromatic_port`](https://pub.dev/packages/flutter_d3_scale_chromatic_port) | All 76 ColorBrewer, Viridis, Magma, Inferno, Plasma, Cividis, Turbo, Cubehelix, and Rainbow palettes |
| `d3-selection` | 3.0.0 | [`flutter_d3_selection_port`](https://pub.dev/packages/flutter_d3_selection_port) | Retained virtual `D3Node` scene tree, zero-`RegExp` CSS selectors, keyed data joins, `D3ScenePainter`, `D3SceneView` |
| `d3-shape` | 3.2.0 | [`flutter_d3_shape_port`](https://pub.dev/packages/flutter_d3_shape_port) | `arc`, `pie`, `line`, `area`, `stack`, `symbol`, `link`, all 18 curves, direct `toUiPath` |
| `d3-time` | 3.1.0 | [`flutter_d3_time_port`](https://pub.dev/packages/flutter_d3_time_port) | Local & UTC calendar intervals, `floor`/`ceil`/`round`/`offset`/`range`/`count`, `timeTicks` |
| `d3-time-format` | 4.1.0 | [`flutter_d3_time_format_port`](https://pub.dev/packages/flutter_d3_time_format_port) | `timeFormat`/`timeParse`/`utcFormat`/`utcParse`/`isoFormat` + all 34 upstream locales |
| `d3-timer` | 3.0.1 | [`flutter_d3_timer_port`](https://pub.dev/packages/flutter_d3_timer_port) | Drift-corrected `timer`, `timeout`, `interval`, injectable clocks, `FlutterTimerClock` |
| `d3-transition` | 3.0.1 | [`flutter_d3_transition_port`](https://pub.dev/packages/flutter_d3_transition_port) | DOM-free `D3Transition<T>` scheduler, named channels, chained transitions, `TransitionVsync` |
| `d3-zoom` | 3.0.0 | [`flutter_d3_zoom_port`](https://pub.dev/packages/flutter_d3_zoom_port) | Immutable `ZoomTransform`, `rescaleX`/`rescaleY`, `interpolateZoom` flights, `D3ZoomController`, `D3ZoomView` |

## Performance highlights

- **Direct `dart:ui.Path` & `Canvas` rendering:** `d3-path`, `d3-shape`, `d3-chord`, `d3-delaunay`,
  and `d3-geo` emit drawing commands straight into `dart:ui.Path` via `UiPathContext`, bypassing
  SVG string formatting and parsing completely.
- **Allocation-free geometry & spatial indexing:** `d3-polygon`, `d3-delaunay`, `d3-contour`, and
  `d3-force` use typed `Float64List` / `Int32List` buffers, double records, and flat Barnes-Hut
  quadtrees to minimize GC pressure during 60–120 fps updates.
- **Zero-`RegExp` selector & render caching:** `d3-selection` takes zero-`RegExp` ASCII fast paths
  for common selectors (`tag`, `#id`, `.class`, `tag.class`), while `D3AxisPainter` and
  `D3ScenePainter` cache parsed colors, transforms, paths, and `TextPainter`s across frames.
- **Native AOT & Wasm ready:** compiles ahead-of-time on mobile/desktop and to WebAssembly
  (`flutter build web --wasm`) with zero JS interop overhead.

## Upstream & live demos

- Tracks D3 **v7.9.0** (`d3Version`). All 34 upstream pins, licenses, and architecture decision
  records live in the
  [flutter_ports repository](https://github.com/artflutter/flutter_ports/tree/main/packages/flutter_d3_port/doc).
- Interactive live showcase for all 30 modules:
  [D3 for Flutter demo](https://artflutter.github.io/flutter_ports/d3/).

## License

ISC, the license of D3. See [LICENSE](LICENSE). Individual standalone `flutter_d3_*_port`
packages retain their respective upstream licenses and copyright notices (ISC, BSD-3-Clause, MIT,
Apache-2.0, and Unlicense where applicable). This project is not affiliated with the D3 project.
