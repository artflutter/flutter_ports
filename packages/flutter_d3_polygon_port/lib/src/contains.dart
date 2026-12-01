// Ported from d3-polygon v3.0.1 src/contains.js (ISC, Mike Bostock).

import 'package:flutter_d3_polygon_port/d3_polygon.dart';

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
