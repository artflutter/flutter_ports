// Ported from d3-polygon v3.0.1 src/centroid.js (ISC, Mike Bostock).

import 'package:flutter_d3_polygon_port/d3_polygon.dart';

/// Area-weighted centroid; degenerate polygons retain IEEE NaN/infinity.
PolygonPoint polygonCentroid(List<PolygonPoint> polygon) {
  if (polygon.isEmpty) return (double.nan, double.nan);
  // DIVERGES(d3-polygon): adapt-polygon-scalar-loops, carry scalar coordinates.
  var x0 = polygon.last.$1;
  var y0 = polygon.last.$2;
  var x = 0.0;
  var y = 0.0;
  var k = 0.0;
  for (var i = 0; i < polygon.length; i++) {
    final p = polygon[i];
    final x1 = p.$1;
    final y1 = p.$2;
    final c = x0 * y1 - x1 * y0;
    k += c;
    x += (x0 + x1) * c;
    y += (y0 + y1) * c;
    x0 = x1;
    y0 = y1;
  }
  k *= 3;
  return (x / k, y / k);
}
