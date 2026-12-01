// Original code, not ported from d3-polygon: twins of the frozen first port.
import 'dart:math';

import 'package:flutter_d3_polygon_port/d3_polygon.dart';
import 'package:test/test.dart';

import 'baseline.dart' as baseline;

void main() {
  test(
    'optimized kernels match the first port on seeded finite point sets',
    () {
      final random = Random(3101);
      for (var n = 1; n <= 1024; n += 7) {
        final points = <PolygonPoint>[
          for (var i = 0; i < n; i++)
            (random.nextInt(51).toDouble(), random.nextInt(51).toDouble()),
        ];
        expect(polygonArea(points), baseline.polygonArea(points));
        final actual = polygonCentroid(points);
        final expected = baseline.polygonCentroid(points);
        expect(actual.$1, expected.$1.isNaN ? isNaN : expected.$1);
        expect(actual.$2, expected.$2.isNaN ? isNaN : expected.$2);
        expect(polygonHull(points), baseline.polygonHull(points));
        expect(polygonLength(points), baseline.polygonLength(points));
        for (var j = 0; j < 20; j++) {
          final point = (random.nextDouble() * 60, random.nextDouble() * 60);
          expect(
            polygonContains(points, point),
            baseline.polygonContains(points, point),
          );
        }
      }
    },
  );
}
