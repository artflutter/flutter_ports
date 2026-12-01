// Original code, not ported from d3-force: the tables of the benchmark.
// The tool prints Markdown.
// ignore_for_file: avoid_print

/// `dart run tool/bench/report.dart <dir>...`: reads each `<target>.jsonl`
/// of a `cli` folder and each `<label>-<mode>.json` of a `web` folder of
/// run_bench.dart, and prints the table of each target: the baseline and the
/// optimized milliseconds per tick of each case, the speedup, and upstream.
/// It also fails when the checksum of a case differs between two runs.
library;

import 'dart:convert';
import 'dart:io';

/// The results of one target: mode (`base`, `opt`, `upstream`) to case to
/// the record of the case.
typedef _Target = Map<String, Map<String, Map<String, Object?>>>;

void main(List<String> args) {
  final targets = <String, _Target>{};
  final checksums = <String, double>{};
  var mismatches = 0;

  void add(String target, String mode, List<Object?> lines) {
    final cases = targets.putIfAbsent(target, () => {})[mode] ??= {};
    for (final line in lines.cast<Map<String, Object?>>()) {
      final name = line['case']! as String;
      cases[name] = line;
      final sum = (line['checksum']! as num).toDouble();
      final known = checksums.putIfAbsent(name, () => sum);
      if (known != sum) {
        mismatches++;
        stderr.writeln('checksum of $name in $target $mode: $sum != $known');
      }
    }
  }

  for (final path in args) {
    for (final file in Directory(path).listSync().whereType<File>()) {
      final name = file.uri.pathSegments.last;
      if (name.endsWith('.jsonl')) {
        final stem = name.substring(0, name.length - 6);
        final lines = [
          for (final line in const LineSplitter().convert(
            file.readAsStringSync(),
          ))
            if (line.startsWith('{')) jsonDecode(line),
        ];
        // node, aot-base, js-opt, ...: the CLI targets run in Node.js.
        final dash = stem.lastIndexOf('-');
        if (dash < 0) {
          add('node', 'upstream', lines);
        } else {
          add(
            'cli ${stem.substring(0, dash)}',
            stem.substring(dash + 1),
            lines,
          );
        }
      } else if (name.endsWith('.json')) {
        final data =
            jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
        if (data['error'] != null || data['mode'] == 'frames') continue;
        final label = data['label']! as String;
        final mode = data['mode']! as String;
        final lines = data['lines']! as List<Object?>;
        if (mode == 'upstream') {
          add('$label js', 'upstream', lines);
          add('$label wasm', 'upstream', lines);
        } else {
          final [build, version] = mode.split('-');
          add('$label $build', version, lines);
        }
      }
    }
  }

  String ms(Map<String, Object?>? line) {
    if (line == null) return '–';
    final v = (line['ms']! as num).toDouble();
    return v >= 1 ? v.toStringAsFixed(2) : v.toStringAsPrecision(3);
  }

  print(
    '| Target | Case | Baseline, ms | Optimized, ms | Speedup | '
    'Upstream, ms |',
  );
  print('|---|---|---:|---:|---:|---:|');
  for (final MapEntry(key: target, value: modes)
      in targets.entries.toList()..sort((a, b) => a.key.compareTo(b.key))) {
    final base = modes['base'] ?? const {};
    final opt = modes['opt'] ?? const {};
    final upstream = modes['upstream'] ?? const {};
    final names = {...base.keys, ...opt.keys, ...upstream.keys};
    for (final name in names) {
      final b = base[name];
      final o = opt[name];
      final speedup = b != null && o != null
          ? '${((b['ms']! as num) / (o['ms']! as num)).toStringAsFixed(1)}x'
          : '–';
      print(
        '| $target | $name | ${ms(b)} | ${ms(o)} | $speedup | '
        '${ms(upstream[name])} |',
      );
    }
  }
  if (mismatches > 0) {
    stderr.writeln('$mismatches checksum mismatches');
    exit(1);
  }
}
