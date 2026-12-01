// Ported from d3-polygon v3.0.1 src/area.js (ISC, Mike Bostock).

import 'package:flutter_d3_polygon_port/d3_polygon.dart';

/// Signed area, positive for counterclockwise screen coordinates (y down).
/// Open polygons are implicitly closed; an empty polygon has area zero.
double polygonArea(List<PolygonPoint> polygon) {
  if (polygon.isEmpty) return 0;
  // DIVERGES(d3-polygon): adapt-polygon-scalar-loops, carry scalar coordinates.
  var x0 = polygon.last.$1;
  var y0 = polygon.last.$2;
  var area = 0.0;
  for (var i = 0; i < polygon.length; i++) {
    final p = polygon[i];
    final x1 = p.$1;
    final y1 = p.$2;
    area += y0 * x1 - x0 * y1;
    x0 = x1;
    y0 = y1;
  }
  return area / 2;
}
