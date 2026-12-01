// Ported from d3-polygon v3.0.1 src/length.js (ISC, Mike Bostock).

import 'dart:math' as math;

import 'package:flutter_d3_polygon_port/d3_polygon.dart';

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
    // DIVERGES(d3-polygon): adapt-polygon-sqrt, scale extreme magnitudes.
    final squared = xa * xa + ya * ya;
    perimeter += squared.isFinite && squared >= 2.2250738585072014e-308
        ? math.sqrt(squared)
        : _scaledLength(xa.abs(), ya.abs());
  }
  return perimeter;
}

double _scaledLength(double x, double y) {
  if (x.isInfinite || y.isInfinite) return double.infinity;
  if (x.isNaN || y.isNaN) return double.nan;
  final largest = math.max(x, y);
  if (largest == 0) return 0;
  final a = x / largest;
  final b = y / largest;
  return largest * math.sqrt(a * a + b * b);
}
