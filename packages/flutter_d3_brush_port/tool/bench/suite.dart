// Original code, not ported from d3-brush: paired benchmark workloads.

import 'dart:typed_data';

import 'package:flutter_d3_brush_port/d3_brush.dart';

import '../../test/support/baseline/index.dart' as base;
import 'bench_runner.dart';

/// The listener set that `D3BrushController` installed on its behavior before
/// it became a change listener: an app with start, brush and end listeners.
const String controllerListeners = 'start.flutter brush.flutter end.flutter';

int _events = 0;

void _listen(Object? event) => _events++;

/// Pointer moves per call of each resize workload.
const int resizeMoves = 1024;

/// The x and y of move `i`: 30 to 93 and back, inside the 100 x 100 extent,
/// so each move changes the selection and emits a `brush` event.
double resizeCoordinate(int i) => 30.0 + i % 64;

/// Coordinates in [0, 100) from a 32-bit linear congruential generator
/// (seed 42); `brush_bench.mjs` makes the same values.
Float64List randomCoordinates(int length) {
  final values = Float64List(length);
  var state = 42;
  for (var i = 0; i < length; i++) {
    state = (state * 1664525 + 1013904223) % 4294967296;
    values[i] = state / 4294967296 * 100;
  }
  return values;
}

/// The 32 x 32 hit-test grid from -10 to 110.125 on both axes: outside the
/// extent, the overlay, the selection and each handle region.
(Float64List, Float64List) hitGrid() {
  final xs = Float64List(1024);
  final ys = Float64List(1024);
  for (var i = 0; i < 1024; i++) {
    xs[i] = -10 + (i % 32) * 3.875;
    ys[i] = -10 + (i ~/ 32) * 3.875;
  }
  return (xs, ys);
}

BrushBehavior _brush() => brush()
  ..extent = const BrushExtent(0, 0, 100, 100)
  ..move(const BrushSelection2D(20, 20, 80, 80));

base.BrushBehavior _baseBrush() => base.brush()
  ..extent = const base.BrushExtent(0, 0, 100, 100)
  ..move(const base.BrushSelection2D(20, 20, 80, 80));

/// Drags the south-east handle of a 2D brush; [listeners] is the typename
/// list given to `on`, or null for a brush with no listener.
BrushBenchCase _resize({required bool baseline, String? listeners}) {
  if (baseline) {
    final b = _baseBrush();
    if (listeners != null) b.on(listeners, _listen);
    b.handlePointerDown(80, 80);
    return () {
      var sum = 0.0;
      for (var i = 0; i < resizeMoves; i++) {
        final x = resizeCoordinate(i);
        b.handlePointerMove(x, x);
        sum += b.x1;
      }
      return sum;
    };
  }
  final b = _brush();
  if (listeners != null) b.on(listeners, _listen);
  b.handlePointerDown(80, 80);
  return () {
    var sum = 0.0;
    for (var i = 0; i < resizeMoves; i++) {
      final x = resizeCoordinate(i);
      b.handlePointerMove(x, x);
      sum += b.x1;
    }
    return sum;
  };
}

BrushBenchCase _hitTest({required bool baseline}) {
  final (xs, ys) = hitGrid();
  if (baseline) {
    final b = _baseBrush();
    return () {
      var sum = 0.0;
      for (var i = 0; i < xs.length; i++) {
        sum += b.hitTest(xs[i], ys[i]).index;
      }
      return sum;
    };
  }
  final b = _brush();
  return () {
    var sum = 0.0;
    for (var i = 0; i < xs.length; i++) {
      sum += b.hitTest(xs[i], ys[i]).index;
    }
    return sum;
  };
}

BrushBenchCase _filter({required bool baseline}) {
  final points = randomCoordinates(4800);
  final mask = Uint8List(2400);
  if (baseline) {
    final b = _baseBrush();
    return () => b.filterInto(points, mask).toDouble();
  }
  final b = _brush();
  return () => b.filterInto(points, mask).toDouble();
}

/// Runs the workloads of one form on identical inputs.
///
/// Each workload has its own brush with the selection (20, 20, 80, 80) in
/// the extent (0, 0, 100, 100).
List<String> runBrushBenchmarks({required bool baseline}) {
  final lines = runBrushCases({
    'resize.pointer': (resizeMoves, _resize(baseline: baseline)),
    'resize.pointer.controller': (
      resizeMoves,
      _resize(baseline: baseline, listeners: controllerListeners),
    ),
    'resize.pointer.endOnly': (
      resizeMoves,
      _resize(baseline: baseline, listeners: 'end'),
    ),
    'hitTest.grid': (1024, _hitTest(baseline: baseline)),
    'filter.random.2400': (2400, _filter(baseline: baseline)),
  });
  // The listeners count events; reading the count keeps them observable.
  if (_events < 0) throw StateError('event count overflow');
  return lines;
}
