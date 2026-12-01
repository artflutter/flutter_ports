// Original code, not ported from d3-polygon: reproducible geometry workloads.
// ignore_for_file: avoid_print

import 'dart:convert';

import 'package:flutter_d3_polygon_port/d3_polygon.dart' show PolygonPoint;

import '../../test/port/baseline.dart';

/// Runs seven measured batches after warming each operation.
List<String> runBenchmarks() {
  final points = <PolygonPoint>[
    for (var i = 0; i < 1024; i++)
      (((i * 7919) % 1009).toDouble(), ((i * 104729) % 1013).toDouble()),
  ];
  final cases = <String, double Function(int)>{
    'area': (_) => polygonArea(points),
    'centroid': (_) => polygonCentroid(points).$1,
    'contains': (i) =>
        polygonContains(points, ((i % 1024).toDouble(), 501)) ? 1 : 0,
    'length': (_) => polygonLength(points),
    'hull': (_) => polygonHull(points)!.length.toDouble(),
  };
  final results = <String>[];
  for (final entry in cases.entries) {
    final iterations = entry.key == 'hull' ? 1000 : 10000;
    var checksum = 0.0;
    for (var i = 0; i < iterations; i++) {
      checksum += entry.value(i);
    }
    final samples = <double>[];
    for (var sample = 0; sample < 7; sample++) {
      final clock = Stopwatch()..start();
      for (var i = 0; i < iterations; i++) {
        checksum += entry.value(i);
      }
      clock.stop();
      samples.add(clock.elapsedMicroseconds * 1000 / iterations);
    }
    samples.sort();
    results.add(
      jsonEncode({
        'case': entry.key,
        'ns': samples[3],
        'samples': samples,
        'checksum': checksum,
      }),
    );
  }
  return results;
}

void main() => runBenchmarks().forEach(print);
