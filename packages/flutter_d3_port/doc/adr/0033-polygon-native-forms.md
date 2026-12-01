# D3 ADR 0033: Polygon geometry with native double records

- Status: accepted
- Date: 2026-12-01
- Supersedes: nothing
- Related: [D3 ADR 0008](0008-module-packages.md), [D3 ADR 0007](0007-native-dart-forms.md), [D3 ADR 0020](0020-contour-native-forms.md)

## Context

d3-polygon 3.0.1 implements five planar geometry operations over coordinate pairs.
The standalone package must remain framework-free and statically typed, while
preserving winding, hull order and boundary behavior across native and web targets.

## Decision

1. `flutter_d3_polygon_port` has zero runtime dependencies. Both public entry
   points export the same pure Dart library. `PolygonPoint` is the native record
   `typedef PolygonPoint = (double x, double y)`. No coercion layer, JS runtime,
   `dynamic` or untyped object API is introduced.
2. The primary signatures are `double polygonArea(List<PolygonPoint> polygon)`,
   `PolygonPoint polygonCentroid(List<PolygonPoint> polygon)`,
   `List<PolygonPoint>? polygonHull(List<PolygonPoint> points)`,
   `bool polygonContains(List<PolygonPoint> polygon, PolygonPoint point)` and
   `double polygonLength(List<PolygonPoint> polygon)`. `polygonCross` names the
   typed helper from `cross.js` without colliding with other bundle exports.
3. Open and closed polygons use the same closing edge. Signed area is positive
   for clockwise Cartesian coordinates (y up), counterclockwise screen coordinates
   (y down). Reversing winding negates area and preserves centroid and perimeter.
   Self-intersections retain algebraic area; no shape repair is performed.
4. Hulls retain upstream ordering, starting at the lexicographically greatest
   extreme and walking counterclockwise in screen coordinates. Fewer than three
   input points return `null`. Collinear inputs with at least three points retain
   two endpoints; all-identical inputs retain two equal endpoints. Coincident
   points sort stably. Inputs are never mutated. Hull coordinates should be finite.
5. Containment keeps upstream's half-open ray-casting comparisons. No epsilon
   or blanket boundary inclusion changes the result. Empty containment and length
   throw `RangeError` in place of upstream's `TypeError`. Empty area is zero;
   zero-area and empty centroids retain IEEE NaN/infinity.
6. Scalar double loops preserve operation order for area and centroid. Hull
   sorting uses packed `Float64List` coordinates and stable `Int32List` index
   merges, reusing the sort scratch buffer for a chain. The second chain uses
   reversed cross-product comparisons instead of allocating flipped points.
   Length uses `sqrt` with a scaled fallback for overflow and underflow; last-bit
   differences from `Math.hypot` are compared with relative tolerance.
7. The demo caches hull, centroid, area, perimeter and paths when vertices change.
   Hover computes containment alone. A repaint notifier drives the canvas inside
   a `RepaintBoundary`; only a narrow metrics listener rebuilds during interaction.
   Figures: the package's `doc/performance.md`.

## Rejected

- Lists of arbitrary values and numeric coercion: they defeat static typing.
- Returning null for all collinear inputs: it changes upstream behavior.
- Widget state changes per pointer event: they rebuild unrelated controls.

## Consequences

- The five functions are usable without Flutter on all Dart compilation targets.
- No optional flat public API is needed; packed buffers remain implementation details.
- A frozen first port and Node-generated references guard faster forms.

## Tests

`test/{area,centroid,contains,hull,length}_test.dart`,
`test/port/{reference,faster_forms}_test.dart`, `test/upstream_test.dart`,
`apps/d3_demo/test/polygon_page_test.dart`.
