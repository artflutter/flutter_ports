// Ported from d3-polygon v3.0.1 test/hull-test.js (ISC, Mike Bostock).
import 'package:flutter_d3_polygon_port/d3_polygon.dart';

import 'package:test/test.dart';

void main() {
  test(
    'polygonHull(points) returns null if points has fewer than three elements',
    () {
      expect(polygonHull([]), null);
      expect(polygonHull([(0.0, 1.0)]), null);
      expect(polygonHull([(0.0, 1.0), (1.0, 0.0)]), null);
    },
  );

  test(
    'polygonHull(points) returns the convex hull of the specified points',
    () {
      expect(polygonHull([(200.0, 200.0), (760.0, 300.0), (500.0, 500.0)]), [
        (760.0, 300.0),
        (200.0, 200.0),
        (500.0, 500.0),
      ]);
      expect(
        polygonHull([
          (200.0, 200.0),
          (760.0, 300.0),
          (500.0, 500.0),
          (400.0, 400.0),
        ]),
        [(760.0, 300.0), (200.0, 200.0), (500.0, 500.0)],
      );
    },
  );

  test('polygonHull(points) handles points with duplicate ordinates', () {
    expect(
      polygonHull([(-10.0, -10.0), (10.0, 10.0), (10.0, -10.0), (-10.0, 10.0)]),
      [(10.0, 10.0), (10.0, -10.0), (-10.0, -10.0), (-10.0, 10.0)],
    );
  });

  test('polygonHull(points) handles overlapping upper and lower hulls', () {
    expect(
      polygonHull([
        (0.0, -10.0),
        (0.0, 10.0),
        (0.0, 0.0),
        (10.0, 0.0),
        (-10.0, 0.0),
      ]),
      [(10.0, 0.0), (0.0, -10.0), (-10.0, 0.0), (0.0, 10.0)],
    );
  });

  // Cases below taken from http://uva.onlinejudge.org/external/6/681.html
  test('polygonHull(points) handles various non-trivial hulls', () {
    expect(
      polygonHull([
        (60.0, 20.0),
        (250.0, 140.0),
        (180.0, 170.0),
        (79.0, 140.0),
        (50.0, 60.0),
        (60.0, 20.0),
      ]),
      [
        (250.0, 140.0),
        (60.0, 20.0),
        (50.0, 60.0),
        (79.0, 140.0),
        (180.0, 170.0),
      ],
    );
    expect(
      polygonHull([
        (50.0, 60.0),
        (60.0, 20.0),
        (70.0, 45.0),
        (100.0, 70.0),
        (125.0, 90.0),
        (200.0, 113.0),
        (250.0, 140.0),
        (180.0, 170.0),
        (105.0, 140.0),
        (79.0, 140.0),
        (60.0, 85.0),
        (50.0, 60.0),
      ]),
      [
        (250.0, 140.0),
        (60.0, 20.0),
        (50.0, 60.0),
        (79.0, 140.0),
        (180.0, 170.0),
      ],
    );
    expect(
      polygonHull([
        (30.0, 30.0),
        (50.0, 60.0),
        (60.0, 20.0),
        (70.0, 45.0),
        (86.0, 39.0),
        (112.0, 60.0),
        (200.0, 113.0),
        (250.0, 50.0),
        (300.0, 200.0),
        (130.0, 240.0),
        (76.0, 150.0),
        (47.0, 76.0),
        (36.0, 40.0),
        (33.0, 35.0),
        (30.0, 30.0),
      ]),
      [
        (300.0, 200.0),
        (250.0, 50.0),
        (60.0, 20.0),
        (30.0, 30.0),
        (47.0, 76.0),
        (76.0, 150.0),
        (130.0, 240.0),
      ],
    );
  });
}
