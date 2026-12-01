// Original code, not ported from d3-polygon: frozen initial straightforward port for benchmark twins.
// ignore_for_file: lines_longer_than_80_chars
import 'dart:math' as math;

import 'package:flutter_d3_polygon_port/d3_polygon.dart';

/// Signed area, positive for counterclockwise screen coordinates (y down).
/// Open polygons are implicitly closed; an empty polygon has area zero.
double polygonArea(List<PolygonPoint> polygon) {
  if (polygon.isEmpty) return 0;
  var b = polygon.last;
  var area = 0.0;
  for (var i = 0; i < polygon.length; i++) {
    final a = b;
    b = polygon[i];
    area += a.$2 * b.$1 - a.$1 * b.$2;
  }
  return area / 2;
}

/// Area-weighted centroid; degenerate polygons retain IEEE NaN/infinity.
PolygonPoint polygonCentroid(List<PolygonPoint> polygon) {
  if (polygon.isEmpty) return (double.nan, double.nan);
  var b = polygon.last;
  var x = 0.0;
  var y = 0.0;
  var k = 0.0;
  for (var i = 0; i < polygon.length; i++) {
    final a = b;
    b = polygon[i];
    final c = a.$1 * b.$2 - b.$1 * a.$2;
    k += c;
    x += (a.$1 + b.$1) * c;
    y += (a.$2 + b.$2) * c;
  }
  k *= 3;
  return (x / k, y / k);
}

/// Whether [point] is inside, with upstream's half-open edge convention.
/// An empty polygon throws [RangeError], as upstream rejects empty input.
bool polygonContains(List<PolygonPoint> polygon, PolygonPoint point) {
  var p = polygon[polygon.length - 1];
  final x = point.$1;
  final y = point.$2;
  var x0 = p.$1;
  var y0 = p.$2;
  var inside = false;
  for (var i = 0; i < polygon.length; i++) {
    p = polygon[i];
    final x1 = p.$1;
    final y1 = p.$2;
    if ((y1 > y) != (y0 > y) && x < (x0 - x1) * (y - y1) / (y0 - y1) + x1) {
      inside = !inside;
    }
    x0 = x1;
    y0 = y1;
  }
  return inside;
}

/// Cross product of AB and AC; positive for a Cartesian left turn.
double polygonCross(PolygonPoint a, PolygonPoint b, PolygonPoint c) =>
    (b.$1 - a.$1) * (c.$2 - a.$2) - (b.$2 - a.$2) * (c.$1 - a.$1);

List<int> _upper(List<PolygonPoint> points) {
  final indexes = <int>[0, 1];
  for (var i = 2; i < points.length; i++) {
    while (indexes.length > 1 &&
        polygonCross(
              points[indexes[indexes.length - 2]],
              points[indexes.last],
              points[i],
            ) <=
            0) {
      indexes.removeLast();
    }
    indexes.add(i);
  }
  return indexes;
}

/// Convex hull in upstream order, or null for fewer than three input points.
/// Collinear inputs of three or more points return their two endpoints.
/// The input is never mutated. Coordinates should be finite.
List<PolygonPoint>? polygonHull(List<PolygonPoint> points) {
  final n = points.length;
  if (n < 3) return null;
  final sorted = List<int>.generate(n, (i) => i)
    ..sort((a, b) {
      final x = points[a].$1.compareTo(points[b].$1);
      final y = x == 0 ? points[a].$2.compareTo(points[b].$2) : x;
      return y == 0 ? a.compareTo(b) : y;
    });
  final ordered = [for (final i in sorted) points[i]];
  final flipped = [for (final p in ordered) (p.$1, -p.$2)];
  final upper = _upper(ordered);
  final lower = _upper(flipped);
  final skipLeft = lower.first == upper.first;
  final skipRight = lower.last == upper.last;
  return [
    for (var i = upper.length - 1; i >= 0; i--) points[sorted[upper[i]]],
    for (var i = skipLeft ? 1 : 0; i < lower.length - (skipRight ? 1 : 0); i++)
      points[sorted[lower[i]]],
  ];
}

/// Perimeter including the closing edge; empty input throws [RangeError].
double polygonLength(List<PolygonPoint> polygon) {
  var b = polygon[polygon.length - 1];
  var xb = b.$1;
  var yb = b.$2;
  var perimeter = 0.0;
  for (var i = 0; i < polygon.length; i++) {
    var xa = xb;
    var ya = yb;
    b = polygon[i];
    xb = b.$1;
    yb = b.$2;
    xa -= xb;
    ya -= yb;
    perimeter += math.sqrt(xa * xa + ya * ya);
  }
  return perimeter;
}
