// Original code, not ported from d3-polygon: a standalone geometry example.
// ignore_for_file: avoid_print
import 'package:flutter_d3_polygon_port/d3_polygon.dart';

void main() {
  const polygon = <PolygonPoint>[(0, 0), (0, 1), (1, 1), (1, 0)];
  print(polygonArea(polygon));
  print(polygonCentroid(polygon));
  print(polygonHull(polygon));
  print(polygonContains(polygon, (0.5, 0.5)));
  print(polygonLength(polygon));
}
