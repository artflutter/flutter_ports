// Original code, not ported from d3-dsv: reproducible benchmark workloads.
// ignore_for_file: avoid_print

import 'dart:collection';

import 'package:flutter_d3_dsv_port/d3_dsv.dart' as optimized;

import '../../test/port/baseline.dart' as baseline;

const _baseline = bool.fromEnvironment('d3_dsv.baseline');

int _sink = 0;

/// Runs identical warmed workloads on native and browser targets.
List<String> runBenchmarks({
  String target = 'dart',
  int batches = 7,
  bool baselineMode = _baseline,
}) {
  final csvParseRows = baselineMode
      ? baseline.dsvFormat(',').parseRows
      : optimized.csvParseRows;
  final csvParse = baselineMode
      ? baseline.dsvFormat(',').parse
      : optimized.csvParse;
  final csvFormatRows = baselineMode
      ? baseline.dsvFormat(',').formatRows
      : optimized.csvFormatRows;
  final csvFormat = baselineMode
      ? baseline.dsvFormat(',').format
      : optimized.csvFormat;
  final autoTypeLength = baselineMode
      ? _baselineAutoTypeLength
      : _optimizedAutoTypeLength;

  final rows = [
    for (var i = 0; i < 1000; i++) ['$i', 'name$i', '2026-01-01', 'true'],
  ];
  final plain = rows.map((r) => r.join(',')).join('\n');
  final quoted = rows
      .map((r) => '"${r[0]}","say ""hello""", "${r[2]}"')
      .join('\n');
  final records = [
    for (final r in rows)
      {'id': r[0], 'name': r[1], 'date': r[2], 'active': r[3]},
  ];
  final cases = <String, int Function()>{
    'parseRows.plain1000': () => csvParseRows(plain).length,
    'parseRows.quoted1000': () => csvParseRows(quoted).length,
    'parse.records1000': () => csvParse('id,name,date,active\n$plain').length,
    'formatRows.1000': () => csvFormatRows(rows).length,
    'format.records1000': () => csvFormat(records).length,
    'autoType.1000': () {
      var n = 0;
      for (final r in records) {
        n += autoTypeLength(r);
      }
      return n;
    },
  };
  final output = <String>[];
  for (final entry in cases.entries) {
    final warm = Stopwatch()..start();
    var count = 0;
    while (warm.elapsedMilliseconds < 200) {
      _sink += entry.value();
      count++;
    }
    final ops = (count ~/ 4).clamp(1, 100000);
    final samples = <double>[];
    for (var b = 0; b < batches; b++) {
      final sw = Stopwatch()..start();
      for (var i = 0; i < ops; i++) {
        _sink += entry.value();
      }
      samples.add(sw.elapsedMicroseconds * 1000 / ops);
    }
    samples.sort();
    output.add(
      'BENCH {"target":"$target", "case":"${entry.key}", '
      '"ns":${samples[batches ~/ 2]}, "ops":$ops}',
    );
  }
  if (_sink == -1) print(_sink);
  return output;
}

void main(List<String> args) {
  final target =
      args.where((a) => a.startsWith('--target=')).firstOrNull?.substring(9) ??
      'dart';
  runBenchmarks(target: target).forEach(print);
}

int _baselineAutoTypeLength(Map<String, String> row) =>
    baseline.autoType(row).length;
int _optimizedAutoTypeLength(Map<String, String> row) =>
    optimized.autoType(row).length;
