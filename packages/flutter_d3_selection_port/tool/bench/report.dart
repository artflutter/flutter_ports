// Original code, not ported from d3-selection: benchmark report generator.
// Prints report generation status to stdout.
// ignore_for_file: avoid_print

import 'dart:convert';
import 'dart:io';

const List<String> _cases = <String>[
  'selector.tag.100',
  'selector.class.100',
  'selector.id.100',
  'selector.compound.100',
  'data.keyed.200',
  'data.index.200',
  'order.sorted.200',
  'order.reverse.200',
  'sort.200',
  'merge.200',
  'gup.cycle.100',
];

const List<String> _summaryCases = <String>[
  'selector.tag.100',
  'selector.class.100',
  'data.keyed.200',
  'order.sorted.200',
  'gup.cycle.100',
];

Map<String, Map<String, Object?>> _readJsonl(File file) {
  final out = <String, Map<String, Object?>>{};
  for (final line in file.readAsLinesSync()) {
    if (line.trim().isEmpty) continue;
    final row = jsonDecode(line) as Map<String, Object?>;
    out[row['case']! as String] = row;
  }
  return out;
}

({String userAgent, Map<String, Map<String, Object?>> rows})? _readJsonOpt(
  File file,
) {
  if (!file.existsSync()) return null;
  final doc = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
  final lines = doc['lines'] as List<Object?>?;
  if (lines == null || lines.isEmpty) return null;
  final out = <String, Map<String, Object?>>{};
  for (final raw in lines) {
    final row = raw! as Map<String, Object?>;
    out[row['case']! as String] = row;
  }
  return (userAgent: (doc['userAgent'] ?? '') as String, rows: out);
}

double _ns(Map<String, Map<String, Object?>> rows, String c) =>
    (rows[c]!['ns']! as num).toDouble();

String _fmt(double v) => v.toStringAsFixed(0);

String _ratio(double base, double opt) => '${(base / opt).toStringAsFixed(2)}×';

void main(List<String> args) {
  if (args.isEmpty) {
    stderr.writeln('Usage: dart run tool/bench/report.dart <matrixDir>');
    exit(2);
  }
  final dir = Directory(args[0]).absolute;

  final node = _readJsonl(File('${dir.path}/node.jsonl'));
  final aotBase = _readJsonl(File('${dir.path}/aot-base.jsonl'));
  final aotOpt = _readJsonl(File('${dir.path}/aot-opt.jsonl'));
  final jsBase = _readJsonl(File('${dir.path}/js-base.jsonl'));
  final jsOpt = _readJsonl(File('${dir.path}/js-opt.jsonl'));
  final wasmBase = _readJsonl(File('${dir.path}/wasm-base.jsonl'));
  final wasmOpt = _readJsonl(File('${dir.path}/wasm-opt.jsonl'));

  final macBase = _readJsonOpt(File('${dir.path}/macos-native-base.json'));
  final macOpt = _readJsonOpt(File('${dir.path}/macos-native-opt.json'));
  final iosBase = _readJsonOpt(File('${dir.path}/ios-native-base.json'));
  final iosOpt = _readJsonOpt(File('${dir.path}/ios-native-opt.json'));
  final andBase = _readJsonOpt(File('${dir.path}/android-native-base.json'));
  final andOpt = _readJsonOpt(File('${dir.path}/android-native-opt.json'));

  const browsers = <String, String>{
    'chrome': 'Chrome desktop',
    'firefox': 'Firefox desktop',
    'safari': 'Safari desktop',
    'android-chrome': 'Chrome Android',
    'android-firefox': 'Firefox Android',
  };

  final rawArchive = <String, Object?>{
    'generatedAt': '2026-12-01',
    'node': node,
    'cli': <String, Object?>{
      'aot': <String, Object?>{'base': aotBase, 'opt': aotOpt},
      'js': <String, Object?>{'base': jsBase, 'opt': jsOpt},
      'wasm': <String, Object?>{'base': wasmBase, 'opt': wasmOpt},
    },
    'native': <String, Object?>{
      if (macBase != null && macOpt != null)
        'macos': <String, Object?>{
          'userAgent': macOpt.userAgent,
          'base': macBase.rows,
          'opt': macOpt.rows,
        },
      if (iosBase != null && iosOpt != null)
        'ios': <String, Object?>{
          'userAgent': iosOpt.userAgent,
          'base': iosBase.rows,
          'opt': iosOpt.rows,
        },
      if (andBase != null && andOpt != null)
        'android': <String, Object?>{
          'userAgent': andOpt.userAgent,
          'base': andBase.rows,
          'opt': andOpt.rows,
        },
    },
    'browsers': <String, Object?>{},
  };

  final browserData =
      <
        String,
        ({
          String name,
          String ua,
          Map<String, Map<String, Object?>>? upstream,
          Map<String, Map<String, Object?>> jsBase,
          Map<String, Map<String, Object?>> jsOpt,
          Map<String, Map<String, Object?>>? wasmBase,
          Map<String, Map<String, Object?>>? wasmOpt,
        })
      >{};

  for (final entry in browsers.entries) {
    final jb = _readJsonOpt(File('${dir.path}/${entry.key}-js-base.json'));
    final jo = _readJsonOpt(File('${dir.path}/${entry.key}-js-opt.json'));
    if (jb == null || jo == null) continue;
    final wb = _readJsonOpt(File('${dir.path}/${entry.key}-wasm-base.json'));
    final wo = _readJsonOpt(File('${dir.path}/${entry.key}-wasm-opt.json'));
    final up = _readJsonOpt(File('${dir.path}/${entry.key}-upstream.json'));
    browserData[entry.key] = (
      name: entry.value,
      ua: jo.userAgent,
      upstream: up?.rows,
      jsBase: jb.rows,
      jsOpt: jo.rows,
      wasmBase: wb?.rows,
      wasmOpt: wo?.rows,
    );
    (rawArchive['browsers']!
        as Map<String, Object?>)[entry.key] = <String, Object?>{
      'userAgent': jo.userAgent,
      if (up != null) 'upstream': up.rows,
      'jsBase': jb.rows,
      'jsOpt': jo.rows,
      if (wb != null) 'wasmBase': wb.rows,
      if (wo != null) 'wasmOpt': wo.rows,
    };
  }

  File('doc/benchmark_results.json').writeAsStringSync(
    '${const JsonEncoder.withIndent('  ').convert(rawArchive)}\n',
  );

  final md = StringBuffer()
    ..writeln('# d3-selection performance')
    ..writeln()
    ..writeln(
      'Measured on 2026-12-01. All values are **nanoseconds per operation** '
      '(lower is better). Each workload warms for 150 ms, calibrates its batch '
      'size to at least 16 ms per batch (limiting timer-quantization noise on '
      'Firefox and Safari), runs 9 measured batches, and reports the median. A '
      'checksum sink consumes every result.',
    )
    ..writeln()
    ..writeln('Three code bases execute the same 11 workloads:')
    ..writeln()
    ..writeln(
      '- **Upstream**: pinned `third_party/d3-selection` 3.0.0 running on a '
      'minimal in-memory DOM node in Node.js or in the same browser.',
    )
    ..writeln(
      '- **Baseline**: frozen literal Dart baseline in '
      '`test/port/baseline_selection.dart` (`RegExp`-based CSS selector '
      'matching, two-pass `keyValues` list keyed `data()` join, unconditional '
      '`compareDocumentPosition` in `order()`, growable list merges).',
    )
    ..writeln(
      '- **Optimized**: the shipped `flutter_d3_selection_port` package.',
    )
    ..writeln()
    ..writeln(
      'Raw samples (including min, max, and runtime/user-agent strings) are '
      'archived in [benchmark_results.json](benchmark_results.json).',
    )
    ..writeln()
    ..writeln('## Environment')
    ..writeln()
    ..writeln(
      '- Desktop: Apple M3 Max, macOS 27.0.1 (`arm64`), Flutter '
      '`3.50.0-0.4.pre`, Dart `3.14.0-315.3.beta`, Node.js `v24.22.1`.',
    )
    ..writeln(
      '- Mobile native (`flutter build --release`): connected iPhone (iOS 27.3 '
      '`arm64`) and Pixel 8a (Android 17 `arm64`).',
    )
    ..writeln(
      '- Desktop browsers: Chrome 158, Firefox, Safari (`dart2js -O4` and '
      '`dart2wasm -O2`).',
    )
    ..writeln(
      '- Mobile browsers (Pixel 8a over `adb reverse`): Chrome Android and '
      'Firefox Android.',
    )
    ..writeln()
    ..writeln('## Faster forms')
    ..writeln()
    ..writeln(
      '1. **Zero-`RegExp` fast-path CSS selector engine**: ASCII code-unit '
      'classifier + bounded selector cache dispatches `*`, tag, `#id`, '
      '`.class`, and `tag.class` directly without `RegExp`, and parses '
      'compound, attribute, pseudo-class, and descendant/child combinators '
      'via a hand-written character scanner.',
    )
    ..writeln(
      '2. **Single-pass O(n) keyed `data()` join**: stores `key -> groupIndex` '
      'in a `HashMap<String, int>` and removes matched keys on the fly, '
      'eliminating the intermediate `keyValues` list allocation and the second '
      'hash-lookup pass over unmatched nodes.',
    )
    ..writeln(
      '3. **O(n) in-place `order()`, `sort()`, `remove()`, and `merge()`**: '
      'tracks O(1) `childIndex` per `D3Node`, skips already-ordered groups in '
      'O(n), reorders full same-parent permutations in place without repeated '
      'list shifts, compacts batch removals in one pass, and pre-allocates '
      'fixed-length merge lists.',
    )
    ..writeln(
      '4. **Compact lazy storage on `D3Node` & `D3SceneRenderCache`**: '
      'attributes, styles, classes (with lazy `class` attribute sync), '
      'properties, locals, and listeners allocate lazily on first use, while '
      '`D3ScenePainter` caches parsed colors, transforms, `ui.Path`s, and '
      '`TextPainter`s per `node.revision` with pre-allocated `Paint`s.',
    )
    ..writeln()
    ..writeln('## Summary (key workloads, ns/op: baseline → optimized)')
    ..writeln()
    ..writeln('| Target | ${_summaryCases.map((c) => '`$c`').join(' | ')} |')
    ..writeln('|---|${_summaryCases.map((_) => '---:').join('|')}|');

  void writeSummaryRow(
    String label,
    Map<String, Map<String, Object?>> base,
    Map<String, Map<String, Object?>> opt,
  ) {
    final cells = [
      for (final c in _summaryCases)
        '${_fmt(_ns(base, c))} → ${_fmt(_ns(opt, c))}',
    ];
    md.writeln('| $label | ${cells.join(' | ')} |');
  }

  md.writeln(
    '| Node.js upstream | '
    '${_summaryCases.map((c) => _fmt(_ns(node, c))).join(' | ')} |',
  );
  writeSummaryRow('macOS CLI AOT', aotBase, aotOpt);
  writeSummaryRow('macOS CLI dart2js (Node)', jsBase, jsOpt);
  writeSummaryRow('macOS CLI dart2wasm (Node)', wasmBase, wasmOpt);
  if (macBase != null && macOpt != null) {
    writeSummaryRow('macOS Flutter release', macBase.rows, macOpt.rows);
  }
  if (iosBase != null && iosOpt != null) {
    writeSummaryRow('iOS Flutter release', iosBase.rows, iosOpt.rows);
  }
  if (andBase != null && andOpt != null) {
    writeSummaryRow('Android Flutter release', andBase.rows, andOpt.rows);
  }
  for (final b in browserData.values) {
    writeSummaryRow('${b.name} JS', b.jsBase, b.jsOpt);
    if (b.wasmBase != null && b.wasmOpt != null) {
      writeSummaryRow('${b.name} Wasm', b.wasmBase!, b.wasmOpt!);
    }
  }

  md
    ..writeln()
    ..writeln('## Full results');

  void writeSection(
    String title,
    Map<String, Map<String, Object?>> ref,
    String refCol,
    Map<String, Map<String, Object?>> base,
    Map<String, Map<String, Object?>> opt,
  ) {
    md
      ..writeln()
      ..writeln('### $title')
      ..writeln()
      ..writeln('| Case | $refCol | Baseline | Optimized | Speedup |')
      ..writeln('|---|---:|---:|---:|---:|');
    for (final c in _cases) {
      final b = _ns(base, c);
      final o = _ns(opt, c);
      final r = _ns(ref, c);
      md.writeln(
        '| `$c` | ${_fmt(r)} | ${_fmt(b)} | ${_fmt(o)} | ${_ratio(b, o)} |',
      );
    }
  }

  writeSection('macOS CLI AOT', node, 'Node.js desktop', aotBase, aotOpt);
  writeSection(
    'macOS CLI dart2js in Node.js',
    node,
    'Node.js desktop',
    jsBase,
    jsOpt,
  );
  writeSection(
    'macOS CLI dart2wasm in Node.js',
    node,
    'Node.js desktop',
    wasmBase,
    wasmOpt,
  );
  if (macBase != null && macOpt != null) {
    writeSection(
      'macOS Flutter release',
      node,
      'Node.js desktop',
      macBase.rows,
      macOpt.rows,
    );
  }
  if (iosBase != null && iosOpt != null) {
    writeSection(
      'iOS Flutter release',
      node,
      'Node.js desktop',
      iosBase.rows,
      iosOpt.rows,
    );
  }
  if (andBase != null && andOpt != null) {
    writeSection(
      'Android Flutter release',
      node,
      'Node.js desktop',
      andBase.rows,
      andOpt.rows,
    );
  }
  for (final b in browserData.values) {
    final ref = b.upstream ?? node;
    final refCol = b.upstream != null
        ? '${b.name} upstream'
        : 'Node.js desktop';
    writeSection('${b.name} JS', ref, refCol, b.jsBase, b.jsOpt);
    if (b.wasmBase != null && b.wasmOpt != null) {
      writeSection('${b.name} Wasm', ref, refCol, b.wasmBase!, b.wasmOpt!);
    }
  }

  File('doc/performance.md').writeAsStringSync(md.toString());
  print(
    'Wrote doc/performance.md and doc/benchmark_results.json '
    '(${browserData.length} browser targets)',
  );
}
