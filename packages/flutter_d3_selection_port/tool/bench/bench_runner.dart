// Original code, not ported from d3-selection: shared benchmark timing runner.

import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter_d3_selection_port/d3_selection.dart';

/// One benchmark workload returning an integer checksum to prevent DCE.
typedef SelectionBenchCase = int Function();

/// Builds a 100-leaf virtual SVG scene tree (4 groups × 25 rects).
D3Node buildBenchSceneTree() {
  final root = D3Node.svg();
  for (var g = 0; g < 4; g++) {
    final group = root.appendChild(
      D3Node.svg('g')
        ..id = 'g-$g'
        ..addClass(g.isEven ? 'even' : 'odd')
        ..setAttribute('data-group', '$g'),
    );
    for (var i = 0; i < 25; i++) {
      final rect = D3Node.svg('rect')
        ..id = 'r-$g-$i'
        ..addClass('bar')
        ..setAttribute('data-idx', '$i');
      if (i % 3 == 0) rect.addClass('highlight');
      if (i % 5 == 0) rect.addClass('enter');
      group.appendChild(rect);
    }
  }
  return root;
}

/// Pre-generated 200-item key sets A and B with 50% overlap and shuffled order.
final List<String> benchKeysA = List<String>.generate(200, (i) => 'item-$i');

/// Second 200-item key set overlapping `100..199` and adding `200..299`.
final List<String> benchKeysB = <String>[
  for (var i = 199; i >= 100; i--) 'item-$i',
  for (var i = 200; i < 300; i++) 'item-$i',
];

/// Pre-generated 100-item GUP frames with 60% overlap.
final List<String> benchGupA = List<String>.generate(100, (i) => 'k-$i');

/// Second 100-item GUP frame.
final List<String> benchGupB = <String>[for (var i = 40; i < 140; i++) 'k-$i'];

int _sink = 0;

/// Runs each workload with 150 ms warmup and 9 measured batches (>= 16 ms
/// each), returning median, min, and max nanoseconds per operation as JSONL.
List<String> runSelectionCases(
  Map<String, (int opsPerCall, SelectionBenchCase)> cases,
) {
  final results = <String>[];
  for (final entry in cases.entries) {
    final (opsPerCall, run) = entry.value;
    final warm = Stopwatch()..start();
    var warmCalls = 0;
    while (warm.elapsedMilliseconds < 150) {
      _sink ^= run();
      warmCalls++;
    }
    final warmMs = warm.elapsedMilliseconds;
    final callsPerMs = warmCalls / (warmMs > 0 ? warmMs : 1);
    final batchCalls = math.max(1, (callsPerMs * 16).round());

    final samples = <double>[];
    for (var batch = 0; batch < 9; batch++) {
      final timer = Stopwatch()..start();
      for (var i = 0; i < batchCalls; i++) {
        _sink ^= run();
      }
      timer.stop();
      final ns = timer.elapsedMicroseconds * 1000.0 / (batchCalls * opsPerCall);
      samples.add(ns);
    }
    samples.sort();
    results.add(
      jsonEncode(<String, Object>{
        'case': entry.key,
        'ns': samples[4],
        'min': samples.first,
        'max': samples.last,
        'sink': _sink & 1,
      }),
    );
  }
  return results;
}
