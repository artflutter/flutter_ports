// Original code, not ported from d3-brush: shared benchmark timing runner.

import 'dart:convert';
import 'dart:math' as math;

/// One benchmark workload returning a checksum to avoid dead-code elimination.
typedef BrushBenchCase = double Function();

double _sink = 0;

/// Warm-up of each workload, in milliseconds.
const int warmUpMs = 300;

/// The shortest timed batch, in microseconds.
const int minBatchMicros = 50000;

/// The fewest clock steps in a timed batch: one step is at most 0.5 % of it.
const int minBatchSteps = 200;

/// Timed batches of each workload.
const int batches = 9;

/// The step of the runtime clock in `Stopwatch` ticks: the median of five
/// full steps. A browser without cross-origin isolation steps in 0.1 to 1 ms.
int clockStepTicks() {
  final watch = Stopwatch()..start();
  final steps = <int>[];
  for (var k = 0; k < 5; k++) {
    final t0 = watch.elapsedTicks;
    var t1 = t0;
    while (t1 == t0) {
      t1 = watch.elapsedTicks;
    }
    var t2 = t1;
    while (t2 == t1) {
      t2 = watch.elapsedTicks;
    }
    steps.add(t2 - t1);
  }
  steps.sort();
  return steps[2];
}

int _time(int calls, BrushBenchCase run) {
  final watch = Stopwatch()..start();
  for (var i = 0; i < calls; i++) {
    _sink += run();
  }
  watch.stop();
  return watch.elapsedTicks;
}

/// Runs each workload and reports one JSON line for each.
///
/// The batch size doubles from one call until a timed batch lasts at least
/// [minBatchMicros] and [minBatchSteps] clock steps; the warm-up average
/// does not size it. Each line has the median, min and max nanoseconds per
/// operation of [batches] batches, `check` (the result of the first call,
/// which each runtime and both forms must agree on), the batch size, the
/// clock step, `steps` (the shortest batch in clock steps) and `valid`
/// (false when a batch lasted fewer than half of [minBatchSteps] steps).
List<String> runBrushCases(
  Map<String, (int opsPerCall, BrushBenchCase)> cases,
) {
  final step = clockStepTicks();
  final frequency = Stopwatch().frequency;
  final minTicks = math.max(
    minBatchMicros * frequency ~/ 1000000,
    minBatchSteps * step,
  );
  final results = <String>[];
  for (final entry in cases.entries) {
    final (opsPerCall, run) = entry.value;
    final check = run();
    final warm = Stopwatch()..start();
    while (warm.elapsedMilliseconds < warmUpMs) {
      _sink += run();
    }
    var calls = 1;
    while (_time(calls, run) < minTicks) {
      calls *= 2;
    }
    final ticks = <int>[for (var b = 0; b < batches; b++) _time(calls, run)]
      ..sort();
    double ns(int t) => t * 1e9 / frequency / (calls * opsPerCall);
    final steps = ticks.first ~/ step;
    results.add(
      jsonEncode({
        'case': entry.key,
        'ns': ns(ticks[batches ~/ 2]),
        'min': ns(ticks.first),
        'max': ns(ticks.last),
        'check': check,
        'calls': calls,
        'batchMs': ticks[batches ~/ 2] * 1000 / frequency,
        'clockStepUs': step * 1e6 / frequency,
        'steps': steps,
        'valid': steps * 2 >= minBatchSteps,
        'sink': _sink.isFinite ? 1 : 0,
      }),
    );
  }
  return results;
}
