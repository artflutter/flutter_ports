// Original code, not ported from d3-drag: pointer throughput benchmark.
// ignore_for_file: avoid_print

import 'package:flutter_d3_drag_port/d3_drag.dart';

import 'bench_runner.dart';

/// Runs identical workloads in native and web release harnesses.
List<String> runBenchmarks() {
  final cases = <String, (int, DragBenchCase)>{};
  for (final pointers in [1, 2, 10]) {
    for (final listeners in [1, 8]) {
      final behavior = drag<DragSubject>(subjectPosition: (s) => (s.x, s.y));
      var sink = 0.0;
      for (var n = 0; n < listeners; n++) {
        behavior.on('drag.$n', (e) => sink += e.x + e.dy);
      }
      for (var n = 0; n < pointers; n++) {
        behavior.handlePointerDown(
          identifier: n,
          x: 0,
          y: 0,
          datum: const DragSubject(3, 5),
        );
      }
      cases['move.$pointers.listeners.$listeners'] = (
        1024,
        () {
          for (var i = 0; i < 1024; i++) {
            behavior.handlePointerMove(
              identifier: i % pointers,
              x: (i & 63).toDouble(),
              y: (i & 31).toDouble(),
            );
          }
          return sink;
        },
      );
    }
  }
  final lifecycle = drag<DragSubject>(subjectPosition: (s) => (s.x, s.y));
  var checksum = 0.0;
  lifecycle.on('start drag end', (e) => checksum += e.x + e.dx);
  cases['lifecycle'] = (
    128,
    () {
      for (var i = 0; i < 128; i++) {
        lifecycle
          ..handlePointerDown(
            identifier: 1,
            x: 0,
            y: 0,
            datum: const DragSubject(3, 5),
          )
          ..handlePointerMove(identifier: 1, x: 10, y: 20)
          ..handlePointerUp(identifier: 1, x: 10, y: 20);
      }
      return checksum;
    },
  );
  return runDragCases(cases);
}

void main() => runBenchmarks().forEach(print);
