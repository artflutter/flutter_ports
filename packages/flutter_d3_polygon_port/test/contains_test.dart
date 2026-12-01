// Ported from d3-polygon v3.0.1 test/contains-test.js (ISC, Mike Bostock).
// ignore_for_file: lines_longer_than_80_chars
import 'package:flutter_d3_polygon_port/d3_polygon.dart';

import 'package:test/test.dart';

void main() {
  test('polygonContains(polygon, point) returns the expected value for closed counterclockwise polygons', () {
    expect(
      polygonContains(
        [(0.0, 0.0), (0.0, 1.0), (1.0, 1.0), (1.0, 0.0), (0.0, 0.0)],
        (0.5, 0.5),
      ),
      true,
    );
    expect(
      polygonContains(
        [(0.0, 0.0), (0.0, 1.0), (1.0, 1.0), (1.0, 0.0), (0.0, 0.0)],
        (1.5, 0.5),
      ),
      false,
    );
    expect(
      polygonContains(
        [(0.0, 0.0), (0.0, 1.0), (1.0, 1.0), (1.0, 0.0), (0.0, 0.0)],
        (-0.5, 0.5),
      ),
      false,
    );
    expect(
      polygonContains(
        [(0.0, 0.0), (0.0, 1.0), (1.0, 1.0), (1.0, 0.0), (0.0, 0.0)],
        (0.5, 1.5),
      ),
      false,
    );
    expect(
      polygonContains(
        [(0.0, 0.0), (0.0, 1.0), (1.0, 1.0), (1.0, 0.0), (0.0, 0.0)],
        (0.5, -0.5),
      ),
      false,
    );
  });

  test('polygonContains(polygon, point) returns the expected value for closed clockwise polygons', () {
    expect(
      polygonContains(
        [(0.0, 0.0), (1.0, 0.0), (1.0, 1.0), (0.0, 1.0), (0.0, 0.0)],
        (0.5, 0.5),
      ),
      true,
    );
    expect(
      polygonContains(
        [(1.0, 1.0), (3.0, 2.0), (2.0, 3.0), (1.0, 1.0)],
        (1.5, 1.5),
      ),
      true,
    );
  });

  test('polygonContains(polygon, point) returns the expected value for open counterclockwise polygons', () {
    expect(
      polygonContains(
        [(0.0, 0.0), (0.0, 1.0), (1.0, 1.0), (1.0, 0.0)],
        (0.5, 0.5),
      ),
      true,
    );
  });

  test('polygonContains(polygon, point) returns the expected value for open clockwise polygons', () {
    expect(
      polygonContains(
        [(0.0, 0.0), (1.0, 0.0), (1.0, 1.0), (0.0, 1.0)],
        (0.5, 0.5),
      ),
      true,
    );
    expect(
      polygonContains([(1.0, 1.0), (3.0, 2.0), (2.0, 3.0)], (1.5, 1.5)),
      true,
    );
  });
}
