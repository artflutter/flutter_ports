// Original code, not ported from d3-zoom: benchmark report generator.
// Prints report generation status to stdout.
// ignore_for_file: avoid_print

import 'dart:convert';
import 'dart:io';

const List<String> _cases = [
  'apply.batch.1024',
  'invert.batch.1024',
  'apply.scalar',
  'invert.scalar',
  'scale.translate',
  'constrain.bounded',
  'constrain.unbounded',
  'rescaleX.linear',
  'rescaleX.into',
  'gesture.wheel',
  'gesture.pinch',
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

({String userAgent, Map<String, Map<String, Object?>> rows}) _readJson(
  File file,
) {
  final doc = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
  final out = <String, Map<String, Object?>>{};
  for (final raw in doc['lines']! as List<Object?>) {
    final row = raw! as Map<String, Object?>;
    out[row['case']! as String] = row;
  }
  return (userAgent: (doc['userAgent'] ?? '') as String, rows: out);
}

double _ns(Map<String, Map<String, Object?>> rows, String c) =>
    (rows[c]!['ns']! as num).toDouble();

String _fmt(double v) => v.toStringAsFixed(2);

String _ratio(double base, double opt) => '${(base / opt).toStringAsFixed(2)}×';

void main(List<String> args) {
  if (args.isEmpty) {
    stderr.writeln('Usage: dart run tool/bench/report.dart <matrixDir>');
    exit(2);
  }
  final dir = Directory(args[0]).absolute;

  // Split ios_results.jsonl if present.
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

  final macBase = _readJson(File('${dir.path}/macos-native-base.json'));
  final macOpt = _readJson(File('${dir.path}/macos-native-opt.json'));
  final iosBase = _readJson(File('${dir.path}/ios-native-base.json'));
  final iosOpt = _readJson(File('${dir.path}/ios-native-opt.json'));
  final andBase = _readJson(File('${dir.path}/android-native-base.json'));
  final andOpt = _readJson(File('${dir.path}/android-native-opt.json'));

  final browsers = <String, String>{
    'chrome': 'Chrome desktop',
    'firefox': 'Firefox desktop',
    'safari': 'Safari desktop',
    'android-chrome': 'Chrome Android',
    'android-firefox': 'Firefox Android',
  };

  final rawArchive = <String, Object?>{
    'generatedAt': '2026-12-01',
    'node': node,
    'cli': {
      'aot': {'base': aotBase, 'opt': aotOpt},
      'js': {'base': jsBase, 'opt': jsOpt},
      'wasm': {'base': wasmBase, 'opt': wasmOpt},
    },
    'native': {
      'macos': {
        'userAgent': macOpt.userAgent,
        'base': macBase.rows,
        'opt': macOpt.rows,
      },
      'ios': {
        'userAgent': iosOpt.userAgent,
        'base': iosBase.rows,
        'opt': iosOpt.rows,
      },
      'android': {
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
          String ua,
          Map<String, Map<String, Object?>> up,
          Map<String, Map<String, Object?>> jsB,
          Map<String, Map<String, Object?>> jsO,
          Map<String, Map<String, Object?>> wB,
          Map<String, Map<String, Object?>> wO,
        })
      >{};

  for (final key in browsers.keys) {
    final up = _readJson(File('${dir.path}/$key-upstream.json'));
    final jsB = _readJson(File('${dir.path}/$key-js-base.json'));
    final jsO = _readJson(File('${dir.path}/$key-js-opt.json'));
    final wB = _readJson(File('${dir.path}/$key-wasm-base.json'));
    final wO = _readJson(File('${dir.path}/$key-wasm-opt.json'));
    browserData[key] = (
      ua: up.userAgent,
      up: up.rows,
      jsB: jsB.rows,
      jsO: jsO.rows,
      wB: wB.rows,
      wO: wO.rows,
    );
    (rawArchive['browsers']! as Map<String, Object?>)[key] = {
      'userAgent': up.userAgent,
      'upstream': up.rows,
      'js': {'base': jsB.rows, 'opt': jsO.rows},
      'wasm': {'base': wB.rows, 'opt': wO.rows},
    };
  }

  File('doc/benchmark_results.json').writeAsStringSync(
    '${const JsonEncoder.withIndent('  ').convert(rawArchive)}\n',
  );

  final wasmInvRatio = _ratio(
    _ns(wasmBase, 'invert.batch.1024'),
    _ns(wasmOpt, 'invert.batch.1024'),
  );
  final md = StringBuffer()
    ..writeln('# d3-zoom performance')
    ..writeln()
    ..writeln(
      'Measured on 2026-12-01. All values are **nanoseconds per operation** '
      '(lower is better). Each workload warms for 150 ms, calibrates its batch '
      'size to at least 16 ms per batch (limiting timer-quantization noise on '
      'Firefox and Safari), runs 9 measured batches, and reports the median. '
      'A checksum sink consumes every result.',
    )
    ..writeln()
    ..writeln('Three code bases execute the same 11 workloads:')
    ..writeln()
    ..writeln(
      '- **Upstream**: pinned `third_party/d3-zoom` 3.0.0 in Node.js or in '
      'the same browser.',
    )
    ..writeln(
      '- **Baseline**: the first literal native Dart port, frozen in '
      '`test/port/baseline_zoom.dart` (per-point record `apply`/`invert`, '
      'lazy `.map().map().toList()` rescaling, allocating constrain/gesture '
      'steps).',
    )
    ..writeln('- **Optimized**: the shipped `flutter_d3_zoom_port` package.')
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
      '- Mobile native (`flutter build --release`): connected iPhone '
      '(iOS 27.3 `arm64`) and Pixel 8a (Android 17 `arm64`).',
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
      '1. **Batch `Float64List` transforms (`applyInto` / `invertInto`)**: '
      'hoists `k`, `x`, `y` and the reciprocal `1.0 / k` out of tight loops '
      'with zero record allocations. On Wasm, `invert.batch.1024` drops from '
      '${_fmt(_ns(wasmBase, 'invert.batch.1024'))} ns to '
      '${_fmt(_ns(wasmOpt, 'invert.batch.1024'))} ns ($wasmInvRatio).',
    )
    ..writeln(
      '2. **Zero-allocation `defaultZoomConstrain`**: unboxed local doubles, '
      'single FPU zero-product finiteness check for unbounded '
      '`translateExtent`, hoisted `1.0 / k`, and returning the receiver '
      'unchanged when `dx == 0 && dy == 0`.',
    )
    ..writeln(
      '3. **Fast `rescaleX` / `rescaleY` and zero-copy `rescaleXInto` / '
      '`rescaleYInto`**: specializes 2-point domains without lazy `.map()` '
      'chains, and allows frame-rate painters to update a retained scale in '
      'place without copying.',
    )
    ..writeln(
      '4. **Unboxed gesture slots in `ZoomBehavior`**: stores scale extents, '
      'translate extents, static viewport extents, wheel anchor, and active '
      'pointer coordinates in unboxed `double` fields, allocating at most one '
      'final `ZoomTransform` per wheel or pinch event.',
    )
    ..writeln()
    ..writeln('## Summary (key workloads, ns/op: baseline → optimized)')
    ..writeln()
    ..writeln(
      '| Target | `invert.batch.1024` | `constrain.unbounded` | '
      '`rescaleX.into` | `gesture.wheel` | `gesture.pinch` |',
    )
    ..writeln('|---|---:|---:|---:|---:|---:|');

  void summaryRow(
    String label,
    Map<String, Map<String, Object?>> b,
    Map<String, Map<String, Object?>> o,
  ) {
    String pair(String c) => '${_fmt(_ns(b, c))} → ${_fmt(_ns(o, c))}';
    md.writeln(
      '| $label | ${pair('invert.batch.1024')} | '
      '${pair('constrain.unbounded')} | ${pair('rescaleX.into')} | '
      '${pair('gesture.wheel')} | ${pair('gesture.pinch')} |',
    );
  }

  md.writeln(
    '| Node.js upstream | ${_fmt(_ns(node, 'invert.batch.1024'))} | '
    '${_fmt(_ns(node, 'constrain.unbounded'))} | '
    '${_fmt(_ns(node, 'rescaleX.into'))} | '
    '${_fmt(_ns(node, 'gesture.wheel'))} | '
    '${_fmt(_ns(node, 'gesture.pinch'))} |',
  );
  summaryRow('macOS CLI AOT', aotBase, aotOpt);
  summaryRow('macOS CLI dart2js (Node)', jsBase, jsOpt);
  summaryRow('macOS CLI dart2wasm (Node)', wasmBase, wasmOpt);
  summaryRow('macOS Flutter release', macBase.rows, macOpt.rows);
  summaryRow('iOS Flutter release', iosBase.rows, iosOpt.rows);
  summaryRow('Android Flutter release', andBase.rows, andOpt.rows);
  for (final entry in browsers.entries) {
    final b = browserData[entry.key]!;
    summaryRow('${entry.value} JS', b.jsB, b.jsO);
    summaryRow('${entry.value} Wasm', b.wB, b.wO);
  }

  md
    ..writeln()
    ..writeln('## Full results');

  void sectionTable(
    String title,
    String refLabel,
    Map<String, Map<String, Object?>> ref,
    Map<String, Map<String, Object?>> base,
    Map<String, Map<String, Object?>> opt,
  ) {
    md
      ..writeln()
      ..writeln('### $title')
      ..writeln()
      ..writeln('| Case | $refLabel | Baseline | Optimized | Speedup |')
      ..writeln('|---|---:|---:|---:|---:|');
    for (final c in _cases) {
      final b = _ns(base, c);
      final o = _ns(opt, c);
      md.writeln(
        '| `$c` | ${_fmt(_ns(ref, c))} | ${_fmt(b)} | ${_fmt(o)} | '
        '${_ratio(b, o)} |',
      );
    }
  }

  sectionTable('macOS CLI AOT', 'Node.js desktop', node, aotBase, aotOpt);
  sectionTable(
    'macOS CLI dart2js in Node.js',
    'Node.js desktop',
    node,
    jsBase,
    jsOpt,
  );
  sectionTable(
    'macOS CLI dart2wasm in Node.js',
    'Node.js desktop',
    node,
    wasmBase,
    wasmOpt,
  );
  sectionTable(
    'macOS Flutter release',
    'Node.js desktop',
    node,
    macBase.rows,
    macOpt.rows,
  );
  sectionTable(
    'iOS Flutter release',
    'Node.js desktop',
    node,
    iosBase.rows,
    iosOpt.rows,
  );
  sectionTable(
    'Android Flutter release',
    'Node.js desktop',
    node,
    andBase.rows,
    andOpt.rows,
  );

  for (final entry in browsers.entries) {
    final b = browserData[entry.key]!;
    sectionTable('${entry.value} JS', 'Upstream', b.up, b.jsB, b.jsO);
    sectionTable('${entry.value} Wasm', 'Upstream', b.up, b.wB, b.wO);
  }

  md
    ..writeln()
    ..writeln('## Runtime identification')
    ..writeln()
    ..writeln('- **macOS release**: `${macOpt.userAgent}`')
    ..writeln('- **iOS release**: `${iosOpt.userAgent}`')
    ..writeln('- **Android release**: `${andOpt.userAgent}`');
  for (final entry in browsers.entries) {
    md.writeln('- **${entry.value}**: `${browserData[entry.key]!.ua}`');
  }

  File('doc/performance.md').writeAsStringSync(md.toString());
  print('Wrote doc/performance.md and doc/benchmark_results.json');
}
