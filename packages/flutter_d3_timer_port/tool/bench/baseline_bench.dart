// Original code, not ported from d3-timer: baseline benchmarks.
// ignore_for_file: avoid_print

import 'dart:convert';

import 'package:flutter_d3_timer_port/src/clock.dart';

import '../../test/support/baseline_timer.dart';

final class const _Handle() implements TimerHandle {
  @override
  void cancel() {}
}

final class _Clock() implements TimerClock {
  @override
  double now() => 1000;
  @override
  TimerHandle requestFrame(void Function() callback) => const _Handle();
  @override
  TimerHandle schedule(double delay, void Function() callback) =>
      const _Handle();
  @override
  TimerHandle repeat(double delay, void Function() callback) => const _Handle();
}

int _sink = 0;

/// Median of nine batches in ns/op after warming each workload.
List<String> runBenchmarks() {
  final previous = setTimerClock(_Clock());
  final tasks = <D3Timer>[];
  void callback(double elapsed) => _sink++;
  for (var i = 0; i < 1000; i++) {
    tasks.add(timer(callback));
  }
  final cases = <String, void Function()>{
    'flush.1000': timerFlush,
    'now.cached': () {
      if (now() == 1000) _sink++;
    },
    'restart': () => tasks[0].restart(callback),
    'stop.restart': () {
      tasks[0].stop();
      tasks[0].restart(callback);
    },
  };
  final results = <String>[];
  for (final entry in cases.entries) {
    final count = entry.key == 'flush.1000' ? 10000 : 1000000;
    for (var i = 0; i < count; i++) {
      entry.value();
    }
    final samples = <double>[];
    for (var batch = 0; batch < 9; batch++) {
      final watch = Stopwatch()..start();
      for (var i = 0; i < count; i++) {
        entry.value();
      }
      watch.stop();
      samples.add(watch.elapsedMicroseconds * 1000 / count);
    }
    samples.sort();
    results.add(
      jsonEncode({
        'case': entry.key,
        'ns': samples[4],
        'min': samples.first,
        'max': samples.last,
        'sink': _sink,
      }),
    );
  }
  setTimerClock(previous);
  return results;
}

void main() => runBenchmarks().forEach(print);
