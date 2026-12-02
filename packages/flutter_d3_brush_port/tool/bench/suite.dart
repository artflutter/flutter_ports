// Original code, not ported from d3-brush: paired benchmark workloads.

import 'dart:typed_data';

import 'package:flutter_d3_brush_port/d3_brush.dart';

import '../../test/support/baseline/index.dart' as base;
import 'bench_runner.dart';

/// Compares identical pointer inputs and point buffers in both forms.
List<String> runBrushBenchmarks({required bool baseline}) {
  final b = brush()
    ..extent = const BrushExtent(0, 0, 100, 100)
    ..move(const BrushSelection2D(20, 20, 80, 80));
  final old = base.brush()
    ..extent = const base.BrushExtent(0, 0, 100, 100)
    ..move(const base.BrushSelection2D(20, 20, 80, 80));
  b.handlePointerDown(80, 80);
  old.handlePointerDown(80, 80);
  final points = Float64List(4800);
  for (var i = 0; i < points.length; i++) {
    points[i] = (i * 37 % 101).toDouble();
  }
  // The period of 101 lets the branch predictor learn the filter tests:
  // filter.2400.random scans seeded Park-Miller points in [0, 100), which
  // brush_bench.mjs makes bit for bit.
  final randomPoints = Float64List(4800);
  var seed = 42;
  for (var i = 0; i < randomPoints.length; i++) {
    seed = seed * 16807 % 2147483647;
    randomPoints[i] = seed / 2147483647 * 100;
  }
  final mask = Uint8List(2400);
  return runBrushCases({
    'resize.pointer': (
      1024,
      () {
        var sum = 0.0;
        for (var i = 0; i < 1024; i++) {
          final x = 30.0 + i % 100;
          if (baseline) {
            old.handlePointerMove(x, x);
            sum += old.x1;
          } else {
            b.handlePointerMove(x, x);
            sum += b.x1;
          }
        }
        return sum;
      },
    ),
    'hitTest': (
      1024,
      () {
        var sum = 0.0;
        for (var i = 0; i < 1024; i++) {
          final x = (i % 120).toDouble();
          sum += baseline ? old.hitTest(x, x).index : b.hitTest(x, x).index;
        }
        return sum;
      },
    ),
    'filter.2400': (
      2400,
      () =>
          (baseline ? old.filterInto(points, mask) : b.filterInto(points, mask))
              .toDouble(),
    ),
    'filter.2400.random': (
      2400,
      () =>
          (baseline
                  ? old.filterInto(randomPoints, mask)
                  : b.filterInto(randomPoints, mask))
              .toDouble(),
    ),
  });
}
