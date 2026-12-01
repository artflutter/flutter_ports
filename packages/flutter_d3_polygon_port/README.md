# flutter_d3_polygon_port

Native, fully statically typed Dart port of **d3-polygon 3.0.1**. Zero runtime
dependencies, no Flutter dependency and no JavaScript runtime. Runs on the Dart
VM, AOT, dart2js and WebAssembly.

```dart
import 'package:flutter_d3_polygon_port/d3_polygon.dart';

const polygon = <PolygonPoint>[(0, 0), (0, 1), (1, 1), (1, 0)];
final area = polygonArea(polygon); // 1.0
final center = polygonCentroid(polygon); // (0.5, 0.5)
final hull = polygonHull(polygon);
final inside = polygonContains(polygon, (0.5, 0.5)); // true
final perimeter = polygonLength(polygon); // 4.0
```

`PolygonPoint` is `(double x, double y)`: access coordinates with `.$1` and `.$2`.
All operations accept `List<PolygonPoint>`. Open polygons close implicitly.
Area is positive for counterclockwise screen coordinates (y down), negative for
the reverse; this is clockwise in Cartesian coordinates (y up).
The hull preserves upstream vertex order and never changes the input.
It returns `null` for fewer than three input points; collinear inputs of three
or more points produce two endpoints, including coincident endpoints for an
all-identical input. Degenerate centroids retain IEEE NaN/infinity.
Containment follows upstream's half-open edge rule, not a separate on-edge test.
Empty area is zero and empty centroid is `(NaN, NaN)`; empty containment and
perimeter throw `RangeError` (upstream throws `TypeError`). Use finite coordinates
for hulls. Perimeter uses a direct square root with a scaled fallback for extreme
magnitudes; last-bit differences from JavaScript `Math.hypot` are possible.

[Interactive demo](https://artflutter.github.io/flutter_ports/d3/) — select
Polygon, or append `?tab=polygon` to a channel's demo URL. Tap to add vertices,
drag to reshape, inspect the convex hull and centroid, and move to test containment.

All 23 upstream cases, Node-generated references and frozen-baseline twins run on
VM, Chrome JS and Chrome Wasm. See
[parity](https://github.com/artflutter/flutter_ports/blob/main/packages/flutter_d3_polygon_port/doc/parity.md),
[native API decision](https://github.com/artflutter/flutter_ports/blob/main/packages/flutter_d3_port/doc/adr/0033-polygon-native-forms.md)
and [performance](https://github.com/artflutter/flutter_ports/blob/main/packages/flutter_d3_polygon_port/doc/performance.md).

ISC license; copyright 2010–2021 Mike Bostock.

## Performance

Median time for a 1,024-point hull; seven batches after warmup.

| Target | Baseline hull µs | Optimized hull µs | Speedup |
|---|---:|---:|---:|
| macOS release | 109.32 | 36.24 | 3.02× |
| iOS release | 79.28 | 27.07 | 2.93× |
| Android release | 187.25 | 47.33 | 3.96× |
| Chrome JS | 114.60 | 47.50 | 2.41× |
| Chrome Wasm | 152.70 | 39.20 | 3.90× |
| Firefox JS | 447.00 | 54.00 | 8.28× |
| Firefox Wasm | 316.00 | 58.00 | 5.45× |
| Safari JS | 219.00 | 34.00 | 6.44× |
| Safari Wasm | 195.00 | 55.00 | 3.55× |
| Android Chrome JS | 196.60 | 113.00 | 1.74× |
| Android Chrome Wasm | 248.80 | 57.60 | 4.32× |
| Android Firefox JS | 1050.00 | 78.00 | 13.46× |
| Android Firefox Wasm | 581.00 | 86.00 | 6.76× |

Full per-operation timings, Node.js comparison, raw samples, environment and
reproduction commands are in the [performance report](https://github.com/artflutter/flutter_ports/blob/main/packages/flutter_d3_polygon_port/doc/performance.md).
Perimeter includes a finite extreme-value safeguard and can be slower than the
unchecked baseline; small kernel differences can be noise.
