// Ported from d3-polygon v3.0.1 test/centroid-test.js (ISC, Mike Bostock).
// ignore_for_file: lines_longer_than_80_chars
import 'package:flutter_d3_polygon_port/d3_polygon.dart';

import 'package:test/test.dart';

void main() {
  test('polygonCentroid(points) returns the expected value for closed counterclockwise polygons', () {
    expect(
      polygonCentroid([
        (0.0, 0.0),
        (0.0, 1.0),
        (1.0, 1.0),
        (1.0, 0.0),
        (0.0, 0.0),
      ]),
      (0.5, 0.5),
    );
  });

  test('polygonCentroid(points) returns the expected value for closed clockwise polygons', () {
    expect(
      polygonCentroid([
        (0.0, 0.0),
        (1.0, 0.0),
        (1.0, 1.0),
        (0.0, 1.0),
        (0.0, 0.0),
      ]),
      (0.5, 0.5),
    );
    expect(polygonCentroid([(1.0, 1.0), (3.0, 2.0), (2.0, 3.0), (1.0, 1.0)]), (
      2.0,
      2.0,
    ));
  });

  test('polygonCentroid(points) returns the expected value for open counterclockwise polygons', () {
    expect(polygonCentroid([(0.0, 0.0), (0.0, 1.0), (1.0, 1.0), (1.0, 0.0)]), (
      0.5,
      0.5,
    ));
  });

  test('polygonCentroid(points) returns the expected value for open counterclockwise polygons', () {
    expect(polygonCentroid([(0.0, 0.0), (1.0, 0.0), (1.0, 1.0), (0.0, 1.0)]), (
      0.5,
      0.5,
    ));
    expect(polygonCentroid([(1.0, 1.0), (3.0, 2.0), (2.0, 3.0)]), (2.0, 2.0));
  });

  test('polygonCentroid(polygon) returns the expected value for a very large polygon', () {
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
    expect(polygonCentroid(points), (49999999.75000187, 49999999.75001216));
  });
}
