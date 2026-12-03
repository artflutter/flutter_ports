// Original code, not ported from d3-brush: twins of the faster forms.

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

  test('filterInto equals the one loop of the earlier form in each mode', () {
    final random = Random(7);
    // DDC makes a constant -0.0 a 0: make it at run time.
    final negativeZero = double.parse('-0');
    double bound() => random.nextDouble() * 140 - 20;
    double coordinate(double lo, double hi) => switch (random.nextInt(8)) {
      0 => lo,
      1 => hi,
      2 => double.nan,
      3 => random.nextBool() ? double.infinity : double.negativeInfinity,
      4 => negativeZero,
      _ => bound(),
    };
    for (final mode in BrushMode.values) {
      final b = BrushBehavior(
        mode: mode,
        extent: const BrushExtent(0, 0, 100, 100),
      );
      for (var round = 0; round < 60; round++) {
        if (round % 10 == 0) {
          b.clear();
        } else {
          // A selection of zero width in each tenth round, and bounds
          // outside the extent, which move accepts.
          final p = bound();
          final q = round % 10 == 5 ? p : bound();
          final r = bound();
          final s = bound();
          b.move(switch (mode) {
            BrushMode.xy => BrushSelection2D(
              min(p, q),
              min(r, s),
              max(p, q),
              max(r, s),
            ),
            _ => BrushSelection1D(min(p, q), max(p, q)),
          });
        }
        final n = round == 1 ? 0 : 1 + random.nextInt(300);
        final points = Float64List(2 * n);
        for (var i = 0; i < points.length; i++) {
          points[i] = i.isEven
              ? coordinate(b.x0, b.x1)
              : coordinate(b.y0, b.y1);
        }
        // Four bytes past the points stay as they were.
        final mask = Uint8List(n + 4)..fillRange(0, n + 4, 7);
        final expected = Uint8List(n + 4)..fillRange(0, n + 4, 7);
        expect(
          b.filterInto(points, mask),
          _earlierFilterInto(b, points, expected),
        );
        expect(mask, expected);
      }
      expect(
        () => b.filterInto(Float64List(3), Uint8List(2)),
        throwsArgumentError,
      );
      expect(
        () => b.filterInto(Float64List(4), Uint8List(1)),
        throwsArgumentError,
      );
    }
  });
}

/// The loop of `filterInto` before the loop for each mode: one loop for all
/// the modes, with the presence and the mode tested at each point.
int _earlierFilterInto(
  BrushBehavior brush,
  Float64List points,
  Uint8List mask,
) {
  if (points.length.isOdd || mask.length < points.length ~/ 2) {
    throw ArgumentError('Expected pairs and one output byte per point');
  }
  var count = 0;
  final present = brush.hasSelection;
  final useX = brush.mode != BrushMode.y;
  final useY = brush.mode != BrushMode.x;
  final a = brush.x0;
  final b = brush.y0;
  final c = brush.x1;
  final d = brush.y1;
  for (var i = 0, j = 0; i < points.length; i += 2, j++) {
    final selected =
        present &&
        (!useX || points[i] >= a && points[i] <= c) &&
        (!useY || points[i + 1] >= b && points[i + 1] <= d);
    mask[j] = selected ? 1 : 0;
    if (selected) count++;
  }
  return count;
}
