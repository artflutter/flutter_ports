// Ported from d3-polygon v3.0.1 test/length-test.js (ISC, Mike Bostock).
// ignore_for_file: lines_longer_than_80_chars
import 'dart:math' as math;

import 'package:flutter_d3_polygon_port/d3_polygon.dart';

import 'package:test/test.dart';

void main() {
  test('polygonLength(polygon) returns the expected value for closed counterclockwise polygons', () {
    expect(
      polygonLength([
        (0.0, 0.0),
        (0.0, 1.0),
        (1.0, 1.0),
        (1.0, 0.0),
        (0.0, 0.0),
      ]),
      4,
    );
  });

  test('polygonLength(polygon) returns the expected value for closed clockwise polygons', () {
    expect(
      polygonLength([
        (0.0, 0.0),
        (1.0, 0.0),
        (1.0, 1.0),
        (0.0, 1.0),
        (0.0, 0.0),
      ]),
      4,
    );
    expect(
      polygonLength([(1.0, 1.0), (3.0, 2.0), (2.0, 3.0), (1.0, 1.0)]),
      math.sqrt(20) + math.sqrt(2),
    );
  });

  test('polygonLength(polygon) returns the expected value for open counterclockwise polygons', () {
    expect(polygonLength([(0.0, 0.0), (0.0, 1.0), (1.0, 1.0), (1.0, 0.0)]), 4);
  });

  test('polygonLength(polygon) returns the expected value for open clockwise polygons', () {
    expect(polygonLength([(0.0, 0.0), (1.0, 0.0), (1.0, 1.0), (0.0, 1.0)]), 4);
    expect(
      polygonLength([(1.0, 1.0), (3.0, 2.0), (2.0, 3.0)]),
      math.sqrt(20) + math.sqrt(2),
    );
  });
}
