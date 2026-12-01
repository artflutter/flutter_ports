// Original code, not ported from d3-drag: shared benchmark timing runner.

import 'dart:convert';
import 'dart:math' as math;

/// One benchmark workload returning a checksum to avoid dead-code elimination.
typedef DragBenchCase = double Function();

double _sink = 0;

/// Runs each workload with 150 ms warmup and 9 measured batches, reporting
/// median, min, and max nanoseconds per operation as JSONL.
List<String> runDragCases(Map<String, (int opsPerCall, DragBenchCase)> cases) {
  final results = <String>[];
  for (final entry in cases.entries) {
    final (opsPerCall, run) = entry.value;
    // Calibrate iterations per batch so each batch takes >= 16 ms on fast hosts
    // (crucial for Firefox/Safari 1 ms performance.now() timer clamping).
    final warm = Stopwatch()..start();
    var warmCalls = 0;
    while (warm.elapsedMilliseconds < 150) {
      _sink += run();
      warmCalls++;
    }
    final warmMs = warm.elapsedMilliseconds;
    final callsPerMs = warmCalls / (warmMs > 0 ? warmMs : 1);
    var batchCalls = math.max(1, (callsPerMs * 16).round());

    final samples = <double>[];
    for (var batch = 0; batch < 9; batch++) {
      final timer = Stopwatch();
      // Recalibrate short batches after JIT warmup or scheduling stalls.
      // This also prevents zero medians under coarse browser clocks.
      while (true) {
        timer
          ..reset()
          ..start();
        for (var i = 0; i < batchCalls; i++) {
          _sink += run();
        }
        timer.stop();
        if (timer.elapsedMicroseconds >= 16000) break;
        batchCalls *= 2;
      }
      final ns = timer.elapsedMicroseconds * 1000.0 / (batchCalls * opsPerCall);
      samples.add(ns);
    }
    samples.sort();
    results.add(
      jsonEncode({
        'case': entry.key,
        'ns': samples[4],
        'min': samples.first,
        'max': samples.last,
        'sink': _sink.isFinite ? 1 : 0,
      }),
    );
  }
  return results;
}
