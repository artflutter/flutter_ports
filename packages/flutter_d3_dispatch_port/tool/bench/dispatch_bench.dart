// Original code, not ported from d3-dispatch: reproducible dispatch benchmarks.
// ignore_for_file: avoid_print

import 'dart:convert';

import 'package:flutter_d3_dispatch_port/d3_dispatch.dart';

int _sink = 0;

/// Runs identical workloads to dispatch_bench.mjs, in nanoseconds per
/// operation.
List<String> runBenchmarks() {
  final d = dispatch<int>(['tick', 'end']);
  void listener(int value) => _sink = (_sink + value) & 0x7fffffff;
  for (var i = 0; i < 8; i++) {
    d.on('tick.$i', listener);
  }
  d.on('end', listener);
  final cases = <String, void Function()>{
    'call.8': () => d.call('tick', 1),
    'apply.8': () => d.apply('tick', 1),
    'get.single': () {
      if (d.onGet('end') != null) _sink++;
    },
    'get.namespace': () {
      if (d.onGet('tick.7') != null) _sink++;
    },
    'replace': () => d.on('tick.7', listener),
    'copy': () {
      if (d.copy().onGet('end') != null) _sink++;
    },
  };
  final results = <String>[];
  for (final entry in cases.entries) {
    final warm = Stopwatch()..start();
    while (warm.elapsedMilliseconds < 200) {
      for (var i = 0; i < 1000; i++) {
        entry.value();
      }
    }
    final samples = <double>[];
    const count = 200000;
    for (var batch = 0; batch < 9; batch++) {
      final timer = Stopwatch()..start();
      for (var i = 0; i < count; i++) {
        entry.value();
      }
      timer.stop();
      samples.add(timer.elapsedMicroseconds * 1000 / count);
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
  return results;
}

void main() => runBenchmarks().forEach(print);
