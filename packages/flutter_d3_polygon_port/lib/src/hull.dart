// Ported from d3-polygon v3.0.1 src/hull.js (ISC, Mike Bostock).

import 'dart:typed_data';

import 'package:flutter_d3_polygon_port/d3_polygon.dart';

// DIVERGES(d3-polygon): adapt-polygon-typed-hull, packed buffers.
/// Convex hull in upstream order, or null for fewer than three input points.
/// Collinear inputs of three or more points return their two endpoints.
/// The input is never mutated. Coordinates should be finite.
List<PolygonPoint>? polygonHull(List<PolygonPoint> points) {
  final n = points.length;
  if (n < 3) return null;
  final xy = Float64List(n * 2);
  var order = Int32List(n);
  var scratch = Int32List(n);
  for (var i = 0; i < n; i++) {
    xy[i * 2] = points[i].$1;
    xy[i * 2 + 1] = points[i].$2;
    order[i] = i;
  }
  for (var width = 1; width < n; width *= 2) {
    for (var start = 0; start < n; start += width * 2) {
      final mid = start + width < n ? start + width : n;
      final end = mid + width < n ? mid + width : n;
      var left = start;
      var right = mid;
      for (var out = start; out < end; out++) {
        if (left < mid &&
            (right == end || _before(xy, order[left], order[right]))) {
          scratch[out] = order[left++];
        } else {
          scratch[out] = order[right++];
        }
      }
    }
    final swap = order;
    order = scratch;
    scratch = swap;
  }
  final upper = scratch;
  final lower = Int32List(n);
  upper[0] = lower[0] = order[0];
  upper[1] = lower[1] = order[1];
  var u = 2;
  var l = 2;
  for (var i = 2; i < n; i++) {
    final c = order[i];
    while (u > 1 && _cross(xy, upper[u - 2], upper[u - 1], c) <= 0) {
      u--;
    }
    upper[u++] = c;
    while (l > 1 && _cross(xy, lower[l - 2], lower[l - 1], c) >= 0) {
      l--;
    }
    lower[l++] = c;
  }
  final left = lower[0] == upper[0] ? 1 : 0;
  final right = lower[l - 1] == upper[u - 1] ? l - 1 : l;
  return List<PolygonPoint>.generate(
    u + right - left,
    (i) => points[i < u ? upper[u - 1 - i] : lower[left + i - u]],
    growable: false,
  );
}

@pragma('vm:prefer-inline')
@pragma('dart2js:tryInline')
@pragma('wasm:prefer-inline')
bool _before(Float64List xy, int a, int b) {
  final x = xy[a * 2] - xy[b * 2];
  return x < 0 || (x == 0 && xy[a * 2 + 1] <= xy[b * 2 + 1]);
}

@pragma('vm:prefer-inline')
@pragma('dart2js:tryInline')
@pragma('wasm:prefer-inline')
double _cross(Float64List xy, int a, int b, int c) {
  final ax = xy[a * 2];
  final ay = xy[a * 2 + 1];
  return (xy[b * 2] - ax) * (xy[c * 2 + 1] - ay) -
      (xy[b * 2 + 1] - ay) * (xy[c * 2] - ax);
}
