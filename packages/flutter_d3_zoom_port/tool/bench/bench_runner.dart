// Original code, not ported from d3-zoom: shared benchmark timing runner.

import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

/// One benchmark workload returning a checksum to avoid dead-code elimination.
typedef ZoomBenchCase = double Function();

/// Pre-seeded interleaved `(x, y)` coordinates for 1024 points.
final Float64List benchPointsSrc = () {
  final rng = math.Random(42);
  final list = Float64List(2048);
  for (var i = 0; i < list.length; i++) {
    list[i] = (rng.nextDouble() - 0.5) * 1600;
  }
  return list;
}();

/// Pre-allocated destination buffer for 1024 points.
final Float64List benchPointsDst = Float64List(2048);

/// Pre-seeded wheel deltas (1024 values).
final Float64List benchWheelDeltas = () {
  final rng = math.Random(101);
  final list = Float64List(1024);
  for (var i = 0; i < list.length; i++) {
    list[i] = (rng.nextDouble() - 0.5) * 240;
  }
  return list;
}();

double _sink = 0;

/// Runs each workload with 150 ms warmup and 9 measured batches, reporting
/// median, min, and max nanoseconds per operation as JSONL.
List<String> runZoomCases(Map<String, (int opsPerCall, ZoomBenchCase)> cases) {
  final results = <String>[];
  for (final entry in cases.entries) {
    final (opsPerCall, run) = entry.value;
    // Calibrate iterations per batch so each batch takes >= 8 ms on fast hosts
    // (crucial for Firefox/Safari 1 ms performance.now() timer clamping).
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
