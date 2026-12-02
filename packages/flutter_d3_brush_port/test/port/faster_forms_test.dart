// Original code, not ported from d3-brush: allocating baseline twins.

import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_d3_brush_port/d3_brush.dart';
import 'package:test/test.dart';

import '../support/baseline/index.dart' as base;

void main() {
  test('scalar updates, hit tests and filtering equal allocating forms', () {
    final b = brush()
      ..extent = const BrushExtent(0, 0, 100, 100)
      ..move(const BrushSelection2D(20, 20, 80, 80));
    final old = base.brush()
      ..extent = const base.BrushExtent(0, 0, 100, 100)
      ..move(const base.BrushSelection2D(20, 20, 80, 80));
    b.handlePointerDown(80, 80);
    old.handlePointerDown(80, 80);
    final random = Random(42);
    final points = Float64List(4800);
    final mask = Uint8List(2400);
    final expected = Uint8List(2400);
    for (var i = 0; i < points.length; i++) {
      points[i] = random.nextDouble() * 140 - 20;
    }
    for (var i = 0; i < 200; i++) {
      final x = random.nextDouble() * 140 - 20;
      final y = random.nextDouble() * 140 - 20;
      b.handlePointerMove(x, y);
      old.handlePointerMove(x, y);
      expect([b.x0, b.y0, b.x1, b.y1], [old.x0, old.y0, old.x1, old.y1]);
      // The frozen first form clips its hit test to the extent. Outside it,
      // the hit regions of reference_test.dart pin the rects of upstream.
      if (x >= 0 && x <= 100 && y >= 0 && y <= 100) {
        expect(b.hitTest(x, y).name, old.hitTest(x, y).name);
      }
      expect(b.filterInto(points, mask), old.filterInto(points, expected));
      expect(mask, expected);
    }
  });
}
