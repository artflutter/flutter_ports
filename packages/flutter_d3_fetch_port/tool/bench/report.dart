// Original code, not ported from d3-fetch: benchmark report generator.
// Prints report generation status to stdout.
// ignore_for_file: avoid_print

import 'dart:convert';
import 'dart:io';

const List<String> _cases = [
  'text.small',
  'text.64k',
  'buffer.64k',
  'blob.64k',
  'json.small',
  'json.1000',
  'json.204',
  'csv.500',
  'csvAs.500',
  'tsv.500',
  'xml.200',
];

const List<String> _summaryCases = [
  'buffer.64k',
  'blob.64k',
  'text.64k',
  'json.1000',
  'json.204',
  'csv.500',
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
  final out = <String, Map<String, Object?>>{};
  for (final raw in doc['lines']! as List<Object?>) {
    final row = raw! as Map<String, Object?>;
    out[row['case']! as String] = row;
  }
  return (userAgent: (doc['userAgent'] ?? '') as String, rows: out);
}

double? _us(Map<String, Map<String, Object?>> rows, String c) {
  final row = rows[c];
  if (row == null) return null;
  return (row['ns']! as num).toDouble() / 1000.0;
}

String _fmt(double? v) => v == null ? 'n/a' : v.toStringAsFixed(2);

String _ratio(double? base, double? opt) {
  if (base == null || opt == null || opt == 0) return 'n/a';
  return '${(base / opt).toStringAsFixed(2)}×';
}

String _pair(
  Map<String, Map<String, Object?>> base,
  Map<String, Map<String, Object?>> opt,
  String c,
) => '${_fmt(_us(base, c))} → ${_fmt(_us(opt, c))}';

void _writeSection(
  StringBuffer sb,
  String title,
  Map<String, Map<String, Object?>> upstream,
  String upstreamCol,
  Map<String, Map<String, Object?>> base,
  Map<String, Map<String, Object?>> opt,
) {
  sb
    ..writeln('### $title')
    ..writeln()
    ..writeln('| Case | $upstreamCol | Baseline | Optimized | Speedup |')
    ..writeln('|---|---:|---:|---:|---:|');
  for (final c in _cases) {
    final u = _us(upstream, c);
    final b = _us(base, c);
    final o = _us(opt, c);
    sb.writeln(
      '| `$c` | ${_fmt(u)} | ${_fmt(b)} | ${_fmt(o)} | ${_ratio(b, o)} |',
    );
  }
  sb.writeln();
}

void main(List<String> args) {
  if (args.isEmpty) {
    stderr.writeln('Usage: dart run tool/bench/report.dart <matrixDir>');
    exit(2);
  }
  final dir = Directory(args[0]).absolute;

  final iosJsonl = File('${dir.path}/ios_results.jsonl');
  if (iosJsonl.existsSync()) {
    for (final line in iosJsonl.readAsLinesSync()) {
      if (line.trim().isEmpty) continue;
      final obj = jsonDecode(line) as Map<String, Object?>;
      final name = '${obj['label']}-${obj['mode']}.json';
      File('${dir.path}/$name')
          .writeAsStringSync(const JsonEncoder.withIndent('  ').convert(obj));
    }
  }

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
    'unit': 'ns_per_op',
    'node': node,
    'cli': {
      'aot': {'base': aotBase, 'opt': aotOpt},
      'js': {'base': jsBase, 'opt': jsOpt},
      'wasm': {'base': wasmBase, 'opt': wasmOpt},
    },
    'native': {
      if (macBase != null && macOpt != null)
        'macos': {'base': macBase.rows, 'opt': macOpt.rows},
      if (iosBase != null && iosOpt != null)
        'ios': {'base': iosBase.rows, 'opt': iosOpt.rows},
      if (andBase != null && andOpt != null)
        'android': {'base': andBase.rows, 'opt': andOpt.rows},
    },
    'browsers': <String, Object?>{},
  };

  final browserData =
      <
        String,
        ({
          String label,
          String ua,
          Map<String, Map<String, Object?>> up,
          Map<String, Map<String, Object?>> jsB,
          Map<String, Map<String, Object?>> jsO,
          Map<String, Map<String, Object?>> wasmB,
          Map<String, Map<String, Object?>> wasmO,
        })
      >{};

  for (final entry in browsers.entries) {
    final k = entry.key;
    final up = _readJsonOpt(File('${dir.path}/$k-upstream.json'));
    final jsB = _readJsonOpt(File('${dir.path}/$k-js-base.json'));
    final jsO = _readJsonOpt(File('${dir.path}/$k-js-opt.json'));
    final wasmB = _readJsonOpt(File('${dir.path}/$k-wasm-base.json'));
    final wasmO = _readJsonOpt(File('${dir.path}/$k-wasm-opt.json'));
    if (up != null &&
        jsB != null &&
        jsO != null &&
        wasmB != null &&
        wasmO != null) {
      browserData[k] = (
        label: entry.value,
        ua: up.userAgent,
        up: up.rows,
        jsB: jsB.rows,
        jsO: jsO.rows,
        wasmB: wasmB.rows,
        wasmO: wasmO.rows,
      );
      (rawArchive['browsers']! as Map<String, Object?>)[k] = {
        'userAgent': up.userAgent,
        'upstream': up.rows,
        'jsBase': jsB.rows,
        'jsOpt': jsO.rows,
        'wasmBase': wasmB.rows,
        'wasmOpt': wasmO.rows,
      };
    }
  }

  File('doc/benchmark_results.json').writeAsStringSync(
    '${const JsonEncoder.withIndent('  ').convert(rawArchive)}\n',
  );

  String summaryPair(
    Map<String, Map<String, Object?>> base,
    Map<String, Map<String, Object?>> opt,
  ) => _summaryCases.map((c) => _pair(base, opt, c)).join(' | ');

  final sb = StringBuffer()
    ..writeln('# d3-fetch performance')
    ..writeln()
    ..writeln(
      'Measured on 2026-12-01. All values are **microseconds per operation '
      '(µs/op)** (lower is better). Each workload warms for 150 ms, calibrates '
      'its batch size to at least 16 ms per batch (limiting timer-quantization '
      'noise on Firefox and Safari), runs 9 measured batches against an '
      'in-memory mock HTTP client / mock `fetch` with identical pre-encoded '
      'payloads, and reports the median. A checksum sink consumes every '
      'result.',
    )
    ..writeln()
    ..writeln('Three code bases execute the same 11 workloads:')
    ..writeln()
    ..writeln(
      '- **Upstream**: pinned `third_party/d3-fetch` 3.0.1 (with '
      '`third_party/d3-dsv` 3.0.1) in Node.js or in the same browser '
      '(`xml.200` is `n/a` in Node.js, which lacks `DOMParser`, and measured '
      'via native `DOMParser` in all browsers).',
    )
    ..writeln(
      '- **Baseline**: the first literal native Dart port, frozen in '
      '`test/port/baseline_fetch.dart` (`http.Response.fromStream`, defensive '
      '`Uint8List.fromList` copies, two-pass `utf8.decode` + `jsonDecode`, '
      'fresh `dsvFormat(delimiter)` per call, multi-layer `async`/`await`).',
    )
    ..writeln('- **Optimized**: the shipped `flutter_d3_fetch_port` package.')
    ..writeln()
    ..writeln(
      'Raw samples (including min, max, and runtime/user-agent strings in '
      'ns/op) are archived in [benchmark_results.json](benchmark_results.json).',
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
      '- Desktop browsers: Chrome 158, Firefox 161, Safari 27.0.1 (`dart2js '
      '-O4` and `dart2wasm -O2`).',
    )
    ..writeln(
      '- Mobile browsers (Pixel 8a over `adb reverse`): Chrome Android and '
      'Firefox Android.',
    )
    ..writeln()
    ..writeln('## Faster forms')
    ..writeln()
    ..writeln(
      '1. **Zero-copy single-chunk stream extraction (`readStreamZeroCopy`)**: '
      'bypasses `http.Response.fromStream` + `ByteStream.toBytes()` '
      '(`Uint8List.fromList`), returning the underlying `Uint8List` with zero '
      'copies for single-chunk responses in `buffer`, `bytes`, `blob`, `text`, '
      '`json`, `csv`, `tsv`, `dsv`, and `xml`.',
    )
    ..writeln(
      '2. **Single-pass fused `utf8.fuse(json)` on AOT/Wasm + native '
      '`TextDecoder`/`JSON.parse` on dart2js**: parses JSON directly from '
      'UTF-8 bytes without allocating an intermediate UTF-16 `String` on '
      'AOT/Wasm, while preserving V8/SpiderMonkey/JSC native decoding on '
      'dart2js, with monomorphic `utf8BomOffset` BOM skipping.',
    )
    ..writeln(
      '3. **Single-pass UTF-8 decoding + pre-configured `DsvFormat` reuse**: '
      'reuses static `_csvFormat` and `_tsvFormat` singletons and decodes '
      'UTF-8 directly via `const Utf8Decoder()`, bypassing `package:http` '
      '`MediaType.parse` overhead.',
    )
    ..writeln(
      '4. **Flat `.then` continuations & `204`/`205` short-circuiting**: '
      'eliminates nested `async`/`await` state machines and drains empty '
      '`204`/`205` responses without allocating buffers or invoking decoders.',
    )
    ..writeln()
    ..writeln('## Summary (key workloads, µs/op: baseline → optimized)')
    ..writeln();

  final headerCols = _summaryCases.map((c) => '`$c`').join(' | ');
  final sepCols = List<String>.filled(_summaryCases.length, '---:').join('|');
  sb
    ..writeln('| Target | $headerCols |')
    ..writeln('|---|$sepCols|')
    ..writeln(
      '| Node.js upstream | '
      '${_summaryCases.map((c) => _fmt(_us(node, c))).join(' | ')} |',
    )
    ..writeln(
      '| macOS CLI AOT | '
      '${_summaryCases.map((c) => _pair(aotBase, aotOpt, c)).join(' | ')} |',
    )
    ..writeln(
      '| macOS CLI dart2js (Node) | '
      '${_summaryCases.map((c) => _pair(jsBase, jsOpt, c)).join(' | ')} |',
    )
    ..writeln(
      '| macOS CLI dart2wasm (Node) | '
      '${_summaryCases.map((c) => _pair(wasmBase, wasmOpt, c)).join(' | ')} |',
    );
  if (macBase != null && macOpt != null) {
    sb.writeln(
      '| macOS Flutter release | ${summaryPair(macBase.rows, macOpt.rows)} |',
    );
  }
  if (iosBase != null && iosOpt != null) {
    sb.writeln(
      '| iOS Flutter release | ${summaryPair(iosBase.rows, iosOpt.rows)} |',
    );
  }
  if (andBase != null && andOpt != null) {
    sb.writeln(
      '| Android Flutter release | ${summaryPair(andBase.rows, andOpt.rows)} |',
    );
  }
  for (final b in browserData.values) {
    sb
      ..writeln(
        '| ${b.label} upstream | '
        '${_summaryCases.map((c) => _fmt(_us(b.up, c))).join(' | ')} |',
      )
      ..writeln(
        '| ${b.label} JS | '
        '${_summaryCases.map((c) => _pair(b.jsB, b.jsO, c)).join(' | ')} |',
      )
      ..writeln(
        '| ${b.label} Wasm | '
        '${_summaryCases.map((c) => _pair(b.wasmB, b.wasmO, c)).join(' | ')} |',
      );
  }
  sb
    ..writeln()
    ..writeln('## Full results')
    ..writeln();

  _writeSection(sb, 'macOS CLI AOT', node, 'Node.js upstream', aotBase, aotOpt);
  _writeSection(
    sb,
    'macOS CLI dart2js in Node.js',
    node,
    'Node.js upstream',
    jsBase,
    jsOpt,
  );
  _writeSection(
    sb,
    'macOS CLI dart2wasm in Node.js',
    node,
    'Node.js upstream',
    wasmBase,
    wasmOpt,
  );
  if (macBase != null && macOpt != null) {
    _writeSection(
      sb,
      'macOS Flutter release',
      node,
      'Node.js upstream',
      macBase.rows,
      macOpt.rows,
    );
  }
  if (iosBase != null && iosOpt != null) {
    _writeSection(
      sb,
      'iOS Flutter release',
      node,
      'Node.js upstream',
      iosBase.rows,
      iosOpt.rows,
    );
  }
  if (andBase != null && andOpt != null) {
    _writeSection(
      sb,
      'Android Flutter release',
      node,
      'Node.js upstream',
      andBase.rows,
      andOpt.rows,
    );
  }
  for (final b in browserData.values) {
    _writeSection(
      sb,
      '${b.label} (dart2js -O4)',
      b.up,
      '${b.label} upstream',
      b.jsB,
      b.jsO,
    );
    _writeSection(
      sb,
      '${b.label} (dart2wasm -O2)',
      b.up,
      '${b.label} upstream',
      b.wasmB,
      b.wasmO,
    );
  }

  File('doc/performance.md').writeAsStringSync(sb.toString());
  print(
    'Wrote doc/performance.md and doc/benchmark_results.json '
    '(${browserData.length} browsers)',
  );
}
