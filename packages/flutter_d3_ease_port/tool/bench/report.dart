// Original code, not ported from d3-ease: the report of the benchmark matrix.
// The tool prints the Markdown tables of doc/performance.md.
// ignore_for_file: avoid_print

/// `dart run tool/bench/report.dart <cli dir> <web dir> <raw json>`.
///
/// Reads the `.jsonl` files of `run_bench.dart cli` and the `.json` files of
/// the result server, writes all results to `<raw json>`, and prints one
/// Markdown table for each target and the summary table of the README.
library;

import 'dart:convert';
import 'dart:io';

/// The targets of the tables: the title, the baseline file, the optimized
/// file and the upstream file (the same browser, or Node.js on the desktop).
///
/// In a browser, the optimized dart2js build is the result of a first page
/// in a new browser session (`<browser>-first-js-opt`, the URL
/// `?label=<browser>-first&mode=js-opt`): the second dart2js page of one
/// session ran up to 8 times slower in Chrome, also with the same code. The
/// baseline dart2js build is always the first page of its session.
const _targets = [
  ('macOS CLI AOT', 'cli:aot-base', 'cli:aot-opt', 'cli:node'),
  ('macOS CLI dart2js in Node.js', 'cli:js-base', 'cli:js-opt', 'cli:node'),
  (
    'macOS CLI dart2wasm in Node.js',
    'cli:wasm-base',
    'cli:wasm-opt',
    'cli:node',
  ),
  (
    'macOS Flutter release',
    'macos-native-base',
    'macos-native-opt',
    'cli:node',
  ),
  ('iOS Flutter release', 'ios-native-base', 'ios-native-opt', 'cli:node'),
  (
    'Android Flutter release',
    'android-native-base',
    'android-native-opt',
    'cli:node',
  ),
  (
    'Chrome desktop JS',
    'desktop-chrome-js-base',
    'desktop-chrome-first-js-opt',
    'desktop-chrome-upstream',
  ),
  (
    'Chrome desktop Wasm',
    'desktop-chrome-wasm-base',
    'desktop-chrome-wasm-opt',
    'desktop-chrome-upstream',
  ),
  (
    'Firefox desktop JS',
    'desktop-firefox-js-base',
    'desktop-firefox-first-js-opt',
    'desktop-firefox-upstream',
  ),
  (
    'Firefox desktop Wasm',
    'desktop-firefox-wasm-base',
    'desktop-firefox-wasm-opt',
    'desktop-firefox-upstream',
  ),
  (
    'Safari desktop JS',
    'desktop-safari-js-base',
    'desktop-safari-first-js-opt',
    'desktop-safari-upstream',
  ),
  (
    'Safari desktop Wasm',
    'desktop-safari-wasm-base',
    'desktop-safari-wasm-opt',
    'desktop-safari-upstream',
  ),
  (
    'Chrome Android JS',
    'android-chrome-js-base',
    'android-chrome-first-js-opt',
    'android-chrome-upstream',
  ),
  (
    'Chrome Android Wasm',
    'android-chrome-wasm-base',
    'android-chrome-wasm-opt',
    'android-chrome-upstream',
  ),
  (
    'Firefox Android JS',
    'android-firefox-js-base',
    'android-firefox-first-js-opt',
    'android-firefox-upstream',
  ),
  (
    'Firefox Android Wasm',
    'android-firefox-wasm-base',
    'android-firefox-wasm-opt',
    'android-firefox-upstream',
  ),
];

/// The cases of the summary table of the README.
const _summary = ['poly.in.3', 'back.inOut', 'elastic.out', 'create.elastic'];

void main(List<String> args) {
  if (args.length != 3) {
    stderr.writeln('Usage: report.dart <cli dir> <web dir> <raw json>');
    exit(2);
  }
  final runs = <String, Map<String, Object?>>{};
  for (final file in Directory(args[0]).listSync().whereType<File>()) {
    final name = file.uri.pathSegments.last;
    if (!name.endsWith('.jsonl')) continue;
    runs['cli:${name.replaceAll('.jsonl', '')}'] = {
      'lines': [
        for (final line in file.readAsLinesSync())
          if (line.startsWith('{')) jsonDecode(line),
      ],
    };
  }
  for (final file in Directory(args[1]).listSync().whereType<File>()) {
    final name = file.uri.pathSegments.last;
    if (!name.endsWith('.json')) continue;
    runs[name.replaceAll('.json', '')] =
        jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
  }
  final sorted = Map.fromEntries(
    runs.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
  );
  File(
    args[2],
  ).writeAsStringSync('${const JsonEncoder.withIndent(' ').convert(sorted)}\n');

  Map<String, double> ns(String key) => {
    for (final line
        in (runs[key]!['lines']! as List).cast<Map<String, Object?>>())
      line['case']! as String: (line['ns']! as num).toDouble(),
  };
  String f(double v) => v.toStringAsFixed(2);

  for (final (title, base, opt, upstream) in _targets) {
    final b = ns(base);
    final o = ns(opt);
    final u = ns(upstream);
    final reference = upstream == 'cli:node' ? 'Node.js desktop' : 'Upstream';
    print('### $title\n');
    print(
      '| Case | $reference | Baseline | Optimized | Baseline / optimized |',
    );
    print('|---|---:|---:|---:|---:|');
    for (final key in o.keys) {
      print(
        '| `$key` | ${f(u[key]!)} | ${f(b[key]!)} | ${f(o[key]!)} | '
        '${(b[key]! / o[key]!).toStringAsFixed(2)}× |',
      );
    }
    print('');
  }

  print('### Summary\n');
  print('| Target | ${_summary.map((c) => '`$c`').join(' | ')} |');
  print('|---|${_summary.map((_) => '---:').join('|')}|');
  final node = ns('cli:node');
  print(
    '| Node.js upstream | ${_summary.map((c) => f(node[c]!)).join(' | ')} |',
  );
  for (final (title, base, opt, _) in _targets) {
    final b = ns(base);
    final o = ns(opt);
    print(
      '| $title | '
      '${_summary.map((c) => '${f(b[c]!)} → ${f(o[c]!)}').join(' | ')} |',
    );
  }
}
