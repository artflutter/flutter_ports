// Original code, not ported from d3-axis: benchmark report generator.
// ignore_for_file: avoid_print

/// Aggregates raw CLI, native (`--release`), and browser benchmark outputs
/// into `doc/benchmark_results.json` and `doc/performance.md`.
///
/// Usage:
///   `dart run tool/bench/report.dart <cli_dir> <web_dir>`
library;

import 'dart:convert';
import 'dart:io';

const List<String> _caseOrder = <String>[
  'linear.layout',
  'log.layout',
  'band.layout',
  'time.layout',
  'explicit50.layout',
  'linear.positions',
  'band.positions',
  'linear.drawPath',
  'band.drawPath',
  'four.axes.frame',
];

Map<String, double> _readJsonl(File file) {
  final out = <String, double>{};
  for (final line in const LineSplitter().convert(file.readAsStringSync())) {
    if (line.trim().isEmpty) continue;
    final map = jsonDecode(line) as Map<String, Object?>;
    out[map['case']! as String] = (map['ns']! as num).toDouble();
  }
  return out;
}

Map<String, double> _extractLines(Map<String, Object?> doc) {
  final out = <String, double>{};
  final lines = doc['lines']! as List<Object?>;
  for (final item in lines) {
    final map = item! as Map<String, Object?>;
    out[map['case']! as String] = (map['ns']! as num).toDouble();
  }
  return out;
}

String _fmt(double? ns) {
  if (ns == null) return '—';
  if (ns >= 10000) return '${ns.round()}';
  if (ns >= 100) return ns.toStringAsFixed(0);
  return ns.toStringAsFixed(1);
}

String _ratio(double? numVal, double? denVal) {
  if (numVal == null || denVal == null || denVal == 0) return '—';
  return '${(numVal / denVal).toStringAsFixed(2)}×';
}

void main(List<String> args) {
  if (args.length != 2) {
    stderr.writeln('Usage: report.dart <cli_dir> <web_dir>');
    exit(2);
  }
  final cliDir = Directory(args[0]);
  final webDir = Directory(args[1]);
  final pkgDir = Directory.current;

  final targets = <String, Map<String, double>>{};
  final raw = <String, Object?>{};

  for (final name in const [
    'node',
    'aot-base',
    'aot-opt',
    'js-base',
    'js-opt',
    'wasm-base',
    'wasm-opt',
  ]) {
    final file = File('${cliDir.path}/$name.jsonl');
    if (file.existsSync()) {
      targets[name] = _readJsonl(file);
      raw[name] = [
        for (final line in const LineSplitter().convert(
          file.readAsStringSync(),
        ))
          if (line.trim().isNotEmpty) jsonDecode(line),
      ];
    }
  }

  // Read JSON result files posted to the web server.
  for (final file in webDir.listSync().whereType<File>()) {
    final base = file.uri.pathSegments.last;
    if (base.endsWith('.json')) {
      final key = base.substring(0, base.length - 5);
      final doc = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
      if (doc['lines'] is List) {
        targets[key] = _extractLines(doc);
        raw[key] = doc;
      }
    } else if (base == 'ios_results.jsonl') {
      for (final line in const LineSplitter().convert(
        file.readAsStringSync(),
      )) {
        if (line.trim().isEmpty) continue;
        final doc = jsonDecode(line) as Map<String, Object?>;
        final key = '${doc['label']}-${doc['mode']}';
        targets[key] = _extractLines(doc);
        raw[key] = doc;
      }
    }
  }

  File(
    '${pkgDir.path}/doc/benchmark_results.json',
  ).writeAsStringSync('${const JsonEncoder.withIndent('  ').convert(raw)}\n');

  final md = StringBuffer()
    ..writeln('# d3-axis performance')
    ..writeln()
    ..writeln(
      'Measured on 2026-12-01. All values are **nanoseconds per operation** '
      '(lower is better): median of 9 batches after 150 ms warmup, with a '
      'checksum consuming every result. The same 10 workloads run on:',
    )
    ..writeln()
    ..writeln(
      '- **Upstream (Node.js)**: pinned `third_party/d3-axis` v3.0.0 + '
      '`third_party/d3-scale` in Node.js (DOM-free mock selection invoking '
      'every upstream callback).',
    )
    ..writeln(
      '- **Baseline**: frozen faithful port (`test/port/baseline_axis.dart`), '
      'calling `scale.copy()`, allocating per-call `center`/`number` closures, '
      'growable tick lists, and SVG string building.',
    )
    ..writeln(
      '- **Optimized**: `packages/flutter_d3_axis_port` (`lib/src/axis.dart`).',
    )
    ..writeln()
    ..writeln('## Environment')
    ..writeln()
    ..writeln(
      '- **Desktop / CLI**: Apple M3 Max, macOS 27.0.1, Flutter 3.50.0 / '
      'Dart 3.14.0, Node.js v24.',
    )
    ..writeln(
      '- **Native mobile (`--release`)**: iPhone (iOS 27.3, `ios_arm64`) and '
      'Pixel 8a (Android 17, `android_arm64`).',
    )
    ..writeln(
      '- **CLI builds**: `dart compile exe`, `dart compile js -O4` (in '
      'Node.js), `dart compile wasm -O2` (in Node.js).',
    )
    ..writeln(
      '- **Browsers**: Desktop Chrome, Firefox, and Safari on macOS; Mobile '
      'Chrome and Firefox on Pixel 8a (same `-O4` JS and `-O2` Wasm builds).',
    )
    ..writeln()
    ..writeln('## Optimizations')
    ..writeln()
    ..writeln('Documented in D3 ADR 0032 (`adapt-axis-fast-forms`):')
    ..writeln()
    ..writeln(
      '1. **Zero-closure tick layout generation**: eliminates per-call '
      '`scale.copy()` (which copied `ScaleBand` hash maps on every frame) and '
      'per-call `center`/`number` closures; computes `bandShift` inline once '
      'and passes `String` labels directly without closure or interpolation.',
    )
    ..writeln(
      '2. **Pre-sized tick lists & single-pass `Float64List`**: allocates a '
      'fixed-length `List<AxisTick<D>>` and `Float64List` together in one pass '
      'inside `layout()`, eliminating list growth and secondary position '
      'extraction.',
    )
    ..writeln(
      '3. **Direct `Float64List` coordinate emission**: '
      '`Axis.computeTickPositions()` writes projected coordinates directly to '
      'a `Float64List` with zero `AxisTick` or label allocations.',
    )
    ..writeln(
      '4. **Single-pass `CanvasPath` / `UiPathContext` batching**: '
      '`Axis.drawTo(context)` and `AxisLayout.draw(context)` emit the domain '
      'spine and all tick segments directly into `CanvasPath` in one pass '
      'without building intermediate SVG strings.',
    )
    ..writeln()
    // Table 1: CLI (Node.js, AOT, dart2js, dart2wasm)
    ..writeln('## CLI (macOS M3 Max — ns/op)')
    ..writeln()
    ..writeln(
      '| Workload | Node.js upstream | AOT base | AOT opt | AOT vs base | '
      'AOT vs Node | JS base | JS opt | Wasm base | Wasm opt |',
    )
    ..writeln('|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|');
  for (final c in _caseOrder) {
    final node = targets['node']?[c];
    final ab = targets['aot-base']?[c];
    final ao = targets['aot-opt']?[c];
    final jb = targets['js-base']?[c];
    final jo = targets['js-opt']?[c];
    final wb = targets['wasm-base']?[c];
    final wo = targets['wasm-opt']?[c];
    md.writeln(
      '| `$c` | ${_fmt(node)} | ${_fmt(ab)} | **${_fmt(ao)}** | '
      '${_ratio(ab, ao)} | ${_ratio(node, ao)} | ${_fmt(jb)} | '
      '**${_fmt(jo)}** | ${_fmt(wb)} | **${_fmt(wo)}** |',
    );
  }
  md
    ..writeln()
    ..writeln('## Native Flutter `--release` (ns/op)')
    ..writeln()
    ..writeln(
      '| Workload | Node.js desktop | macOS base | macOS opt | macOS speedup | '
      'iOS base | iOS opt | iOS speedup | Android base | Android opt | '
      'Android speedup |',
    )
    ..writeln('|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|');
  for (final c in _caseOrder) {
    final node = targets['node']?[c];
    final mb = targets['macos-native-base']?[c];
    final mo = targets['macos-native-opt']?[c];
    final ib = targets['ios-native-base']?[c];
    final io = targets['ios-native-opt']?[c];
    final ab = targets['android-native-base']?[c];
    final ao = targets['android-native-opt']?[c];
    md.writeln(
      '| `$c` | ${_fmt(node)} | ${_fmt(mb)} | **${_fmt(mo)}** | '
      '${_ratio(mb, mo)} | ${_fmt(ib)} | **${_fmt(io)}** | ${_ratio(ib, io)} | '
      '${_fmt(ab)} | **${_fmt(ao)}** | ${_ratio(ab, ao)} |',
    );
  }
  md
    ..writeln()
    ..writeln('## Desktop Browsers — macOS M3 Max (ns/op)')
    ..writeln()
    ..writeln('### dart2js (`-O4`)')
    ..writeln()
    ..writeln(
      '| Workload | Chrome base | Chrome opt | Firefox base | Firefox opt | '
      'Safari base | Safari opt |',
    )
    ..writeln('|---|---:|---:|---:|---:|---:|---:|');
  for (final c in _caseOrder) {
    md.writeln(
      '| `$c` | ${_fmt(targets['desktop-chrome-js-base']?[c])} | '
      '**${_fmt(targets['desktop-chrome-js-opt']?[c])}** | '
      '${_fmt(targets['desktop-firefox-js-base']?[c])} | '
      '**${_fmt(targets['desktop-firefox-js-opt']?[c])}** | '
      '${_fmt(targets['desktop-safari-js-base']?[c])} | '
      '**${_fmt(targets['desktop-safari-js-opt']?[c])}** |',
    );
  }
  md
    ..writeln()
    ..writeln('### dart2wasm (`-O2`)')
    ..writeln()
    ..writeln(
      '| Workload | Chrome base | Chrome opt | Firefox base | Firefox opt | '
      'Safari base | Safari opt |',
    )
    ..writeln('|---|---:|---:|---:|---:|---:|---:|');
  for (final c in _caseOrder) {
    md.writeln(
      '| `$c` | ${_fmt(targets['desktop-chrome-wasm-base']?[c])} | '
      '**${_fmt(targets['desktop-chrome-wasm-opt']?[c])}** | '
      '${_fmt(targets['desktop-firefox-wasm-base']?[c])} | '
      '**${_fmt(targets['desktop-firefox-wasm-opt']?[c])}** | '
      '${_fmt(targets['desktop-safari-wasm-base']?[c])} | '
      '**${_fmt(targets['desktop-safari-wasm-opt']?[c])}** |',
    );
  }
  md
    ..writeln()
    ..writeln('## Mobile Browsers — Pixel 8a (ns/op)')
    ..writeln()
    ..writeln(
      '| Workload | Chrome JS base | Chrome JS opt | Chrome Wasm base | '
      'Chrome Wasm opt | Firefox JS base | Firefox JS opt | '
      'Firefox Wasm base | Firefox Wasm opt |',
    )
    ..writeln('|---|---:|---:|---:|---:|---:|---:|---:|---:|');
  for (final c in _caseOrder) {
    md.writeln(
      '| `$c` | ${_fmt(targets['mobile-chrome-js-base']?[c])} | '
      '**${_fmt(targets['mobile-chrome-js-opt']?[c])}** | '
      '${_fmt(targets['mobile-chrome-wasm-base']?[c])} | '
      '**${_fmt(targets['mobile-chrome-wasm-opt']?[c])}** | '
      '${_fmt(targets['mobile-firefox-js-base']?[c])} | '
      '**${_fmt(targets['mobile-firefox-js-opt']?[c])}** | '
      '${_fmt(targets['mobile-firefox-wasm-base']?[c])} | '
      '**${_fmt(targets['mobile-firefox-wasm-opt']?[c])}** |',
    );
  }
  md
    ..writeln()
    ..writeln('## Demo Page Optimization (`apps/d3_demo`)')
    ..writeln()
    ..writeln(
      'The interactive 4-orientation `d3-axis` studio '
      '(`apps/d3_demo/lib/pages/axis_page.dart`) isolates its chart + 4-axis '
      'canvas inside a `RepaintBoundary` + '
      '`CustomPainter(repaint: controller.revision)`, reuses pre-allocated '
      '`Paint`/`Path` instances and `AxisPaintCache` (`TextPainter` cached by '
      '`(label, TextStyle, TextDirection)`), and scopes numeric readouts and '
      'sliders in narrow `ValueListenableBuilder`s. Verified by '
      '`apps/d3_demo/test/axis_page_test.dart`:',
    )
    ..writeln()
    ..writeln(
      '- Scrubbing domain pan across 30 frames: **0** page rebuilds, **0** '
      'scale chip rebuilds, **0** slider rebuilds.',
    )
    ..writeln(
      '- Scrubbing tick padding across 20 frames (unchanged labels): **0** '
      'redundant `TextPainter.layout()` calls.',
    )
    ..writeln(
      '- Scrubbing domain zoom across 15 frames: **0** page or chip rebuilds '
      '(only the active zoom slider and readout update).',
    );

  File('${pkgDir.path}/doc/performance.md').writeAsStringSync(md.toString());
  print(
    'Wrote doc/performance.md and doc/benchmark_results.json '
    '(${targets.length} targets)',
  );
}
