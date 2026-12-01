// Original code, not ported from d3-brush: shared benchmark timing runner.

import 'dart:convert';
import 'dart:math' as math;

/// One benchmark workload returning a checksum to avoid dead-code elimination.
typedef BrushBenchCase = double Function();

double _sink = 0;

/// Runs each workload with 150 ms warmup and 9 measured batches, reporting
/// median, min, and max nanoseconds per operation as JSONL.
List<String> runBrushCases(
  Map<String, (int opsPerCall, BrushBenchCase)> cases,
) {
  final results = <String>[];
  for (final entry in cases.entries) {
    final (opsPerCall, run) = entry.value;
    // Calibrate iterations per batch so each batch takes >= 8 ms on fast hosts
    // Browser timer clamping requires long batches.
    final warm = Stopwatch()..start();
    var warmCalls = 0;
    while (warm.elapsedMilliseconds < 150) {
      _sink += run();
      warmCalls++;
    }
    final warmMs = warm.elapsedMilliseconds;
    final callsPerMs = warmCalls / (warmMs > 0 ? warmMs : 1);
    final batchCalls = math.max(1, (callsPerMs * 16).round());

    final samples = <double>[];
    for (var batch = 0; batch < 9; batch++) {
      final timer = Stopwatch()..start();
      for (var i = 0; i < batchCalls; i++) {
        _sink += run();
      }
      timer.stop();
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
