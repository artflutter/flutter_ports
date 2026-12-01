// Ported from d3-polygon v3.0.1 test/area-test.js (ISC, Mike Bostock).
// ignore_for_file: lines_longer_than_80_chars
import 'package:flutter_d3_polygon_port/d3_polygon.dart';

import 'package:test/test.dart';

void main() {
  test('polygonArea(polygon) returns the expected value for closed counterclockwise polygons', () {
    expect(
      polygonArea([(0.0, 0.0), (0.0, 1.0), (1.0, 1.0), (1.0, 0.0), (0.0, 0.0)]),
      1,
    );
  });

  test('polygonArea(polygon) returns the expected value for closed clockwise polygons', () {
    expect(
      polygonArea([(0.0, 0.0), (1.0, 0.0), (1.0, 1.0), (0.0, 1.0), (0.0, 0.0)]),
      -1,
    );
    expect(polygonArea([(1.0, 1.0), (3.0, 2.0), (2.0, 3.0), (1.0, 1.0)]), -1.5);
  });

  test('polygonArea(polygon) returns the expected value for open counterclockwise polygons', () {
    expect(polygonArea([(0.0, 0.0), (0.0, 1.0), (1.0, 1.0), (1.0, 0.0)]), 1);
  });

  test('polygonArea(polygon) returns the expected value for open clockwise polygons', () {
    expect(polygonArea([(0.0, 0.0), (1.0, 0.0), (1.0, 1.0), (0.0, 1.0)]), -1);
    expect(polygonArea([(1.0, 1.0), (3.0, 2.0), (2.0, 3.0)]), -1.5);
  });

  test(
    'polygonArea(polygon) returns the expected value for a very large polygon',
    () {
      const stop = 1e8;
      const step = 1e4;
      final points = <PolygonPoint>[];
      for (var value = 0.0; value < stop; value += step) {
        points.add((0, value));
      }
      for (var value = 0.0; value < stop; value += step) {
        points.add((value, stop));
      }
      for (var value = stop - step; value >= 0; value -= step) {
        points.add((stop, value));
      }
      for (var value = stop - step; value >= 0; value -= step) {
        points.add((value, 0));
      }
      expect(polygonArea(points), 1e16 - 5e7);
    },
  );
}
