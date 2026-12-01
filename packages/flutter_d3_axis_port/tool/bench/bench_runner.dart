// Original code, not ported from d3-axis: shared benchmark timing runner.
// The same timing loop as axis_bench.mjs: 150 ms of warmup for each case,
// then nine batches of N iterations (chosen so each batch takes >= 15 ms).
// The result of each case is nanoseconds per operation, the median of the
// nine batches.

import 'dart:convert';

/// One benchmark workload returning a numeric checksum to prevent dead-code
/// elimination.
typedef AxisBenchCase = double Function();

double _sink = 0;

/// Runs each case of [cases] and returns one JSON line per case.
List<String> runAxisCases(
  Map<String, (int iterations, AxisBenchCase fn)> cases,
) {
  final results = <String>[];
  for (final entry in cases.entries) {
    final (iterations, run) = entry.value;
    final warm = Stopwatch()..start();
    while (warm.elapsedMilliseconds < 150) {
      for (var i = 0; i < 64; i++) {
        _sink += run();
      }
    }
    final samples = <double>[];
    for (var batch = 0; batch < 9; batch++) {
      final timer = Stopwatch()..start();
      for (var i = 0; i < iterations; i++) {
        _sink += run();
      }
      timer.stop();
      samples.add(timer.elapsedMicroseconds * 1000 / iterations);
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
