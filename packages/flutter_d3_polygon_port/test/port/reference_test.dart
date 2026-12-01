// Original code, not ported from d3-polygon: Node reference parity and API types.
// ignore_for_file: lines_longer_than_80_chars, omit_local_variable_types
import 'package:flutter_d3_polygon_port/d3_polygon.dart';
import 'package:test/test.dart';

import 'polygon_reference.dart';

void _number(double actual, double expected) {
  if (expected.isNaN) {
    expect(actual.isNaN, isTrue);
  } else if (expected.isInfinite) {
    expect(actual, expected);
  } else {
    expect(actual, closeTo(expected, expected.abs() * 1e-12 + 1e-12));
  }
}

void main() {
  for (final (i, ref) in polygonReferences.indexed) {
    test('Node reference $i', () {
      final (points, area, centroid, hull, length, probes) = ref;
      final copy = List<PolygonPoint>.of(points);
      _number(polygonArea(points), area);
      final actual = polygonCentroid(points);
      _number(actual.$1, centroid.$1);
      _number(actual.$2, centroid.$2);
      expect(polygonHull(points), hull);
      _number(polygonLength(points), length);
      for (final (point, inside) in probes) {
        expect(polygonContains(points, point), inside);
      }
      expect(points, copy);
    });
  }

  test('native signatures are statically assignable', () {
    const double Function(List<PolygonPoint>) area = polygonArea;
    const PolygonPoint Function(List<PolygonPoint>) centroid = polygonCentroid;
    const List<PolygonPoint>? Function(List<PolygonPoint>) hull = polygonHull;
    const bool Function(List<PolygonPoint>, PolygonPoint) contains =
        polygonContains;
    const double Function(List<PolygonPoint>) length = polygonLength;
    expect(area([]), 0);
    expect(centroid([]).$1.isNaN, isTrue);
    expect(hull([]), isNull);
    expect(() => contains([], (0, 0)), throwsRangeError);
    expect(() => length([]), throwsRangeError);
  });

  test('sqrt perimeter preserves finite extreme magnitudes', () {
    expect(polygonLength([(0, 0), (1e200, 0)]), closeTo(2e200, 1e185));
    expect(polygonLength([(0, 0), (1e-200, 0)]), closeTo(2e-200, 1e-215));
    expect(polygonLength([(1, 1)]), 0);
  });
}
