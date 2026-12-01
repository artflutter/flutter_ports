// Original code, not ported from d3-ease: the shared benchmark runner.
// The same timing loop as ease_bench.mjs: 200 ms of warmup for each case,
// then nine batches of 2000 sweeps over 1024 values of t. The result of each
// case is nanoseconds per evaluation, the median of the nine batches.

import 'dart:convert';
import 'dart:typed_data';

/// A benchmark case: one sweep over [ts], with a checksum as its result.
typedef BenchCase = double Function(Float64List ts);

/// The values of t of a sweep: 1024 points from 0 to 1, both included.
final Float64List benchTs = Float64List.fromList([
  for (var i = 0; i < 1024; i++) i / 1023,
]);

double _sink = 0;

/// Runs each case of [cases] and returns one JSON line for each case.
List<String> runCases(Map<String, BenchCase> cases) {
  final ts = benchTs;
  const sweeps = 2000;
  final results = <String>[];
  for (final entry in cases.entries) {
    final run = entry.value;
    final warm = Stopwatch()..start();
    while (warm.elapsedMilliseconds < 200) {
      _sink += run(ts);
    }
    final samples = <double>[];
    for (var batch = 0; batch < 9; batch++) {
      final timer = Stopwatch()..start();
      for (var i = 0; i < sweeps; i++) {
        _sink += run(ts);
      }
      timer.stop();
      samples.add(timer.elapsedMicroseconds * 1000 / (sweeps * ts.length));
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
