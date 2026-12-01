// Original code, not ported from d3-ease: the benchmark matrix driver.
// The tool prints the progress of the matrix.
// ignore_for_file: avoid_print

/// `dart run tool/bench/run_bench.dart <mode> <dir>`, from the package
/// folder, with the pinned SDK of `.fvmrc`. The modes:
///
/// - `cli <dir>`: upstream d3-ease in Node.js, then the baseline and the
///   optimized port with `dart compile exe`, `js -O4` (run in Node.js) and
///   `wasm -O2` (run in Node.js). Each run writes `<dir>/<target>.jsonl`.
/// - `web <dir>`: compiles the baseline and the optimized port with
///   `js -O4` and `wasm -O2`, writes `<dir>/index.html` and the upstream
///   page `<dir>/upstream.html`, and serves `<dir>` on port 8776. Open
///   `http://<host>:8776/?label=<name>` in a browser: the page runs the four
///   builds and then upstream, and posts each result to `<dir>/<name>-<mode>.json`.
///   The same server takes the results of the native harness.
/// - `native <dir>`: makes a new Flutter app in `<dir>` (macOS, iOS and
///   Android) that runs the baseline and the optimized cases in a release
///   build and posts them to `http://$BENCH_HOST:8776/results`
///   (`--dart-define=BENCH_HOST=<ip>`).
/// - `demo <dir>`: adds to the harness of `native` the Ease page of
///   `apps/d3_demo` and the entry `lib/demo_profile.dart`. The entry shows
///   the page with the elastic easing, records the `FrameTiming` of 600
///   frames after 120 frames of warmup, and posts the summary as the mode
///   `frames`. The widget tests count the rebuilds. Run it with
///   `flutter run --profile` or `--release -t lib/demo_profile.dart`.
///
/// No shell is involved: each command runs with `Process.run`.
library;

import 'dart:convert';
import 'dart:io';

final String _dart = Platform.resolvedExecutable;
final String _package = Directory.current.path;

Future<void> main(List<String> args) async {
  if (args.length != 2) {
    stderr.writeln('Usage: run_bench.dart cli|web|native|demo <dir>');
    exit(2);
  }
  final dir = Directory(args[1]).absolute;
  switch (args[0]) {
    case 'cli':
      await _cli(dir);
    case 'web':
      await _web(dir);
    case 'native':
      await _native(dir);
    case 'demo':
      _demo(dir);
    default:
      stderr.writeln('Unknown mode ${args[0]}');
      exit(2);
  }
}

Future<String> _run(String exe, List<String> args) async {
  final result = await Process.run(exe, args, workingDirectory: _package);
  if (result.exitCode != 0) {
    stderr
      ..writeln('Failed: $exe ${args.join(' ')}')
      ..writeln(result.stderr);
    exit(result.exitCode);
  }
  return result.stdout as String;
}

String _js(String s) => jsonEncode(s);

Future<void> _compile(Directory build, String name, String source) async {
  await _run(_dart, [
    'compile',
    'js',
    '-O4',
    '-o',
    '${build.path}/$name.js',
    'tool/bench/$source',
  ]);
  await _run(_dart, [
    'compile',
    'wasm',
    '-O2',
    '-o',
    '${build.path}/$name.wasm',
    'tool/bench/$source',
  ]);
}

Future<void> _cli(Directory dir) async {
  final build = Directory('${dir.path}/build')..createSync(recursive: true);
  Future<void> save(String target, String output) async {
    File('${dir.path}/$target.jsonl').writeAsStringSync(output);
    print('$target: ${const LineSplitter().convert(output).length} cases');
  }

  await save('node', await _run('node', ['tool/bench/ease_bench.mjs']));
  for (final (name, source) in const [
    ('base', 'baseline_bench.dart'),
    ('opt', 'ease_bench.dart'),
  ]) {
    final exe = '${build.path}/$name.exe';
    await _run(_dart, ['compile', 'exe', '-o', exe, 'tool/bench/$source']);
    await save('aot-$name', await _run(exe, const []));
    await _compile(build, name, source);
    final jsRunner = File('${build.path}/run_$name.cjs')
      ..writeAsStringSync(
        'globalThis.self = globalThis;\n'
        'globalThis.window = globalThis;\n'
        'require(${_js('${build.path}/$name.js')});\n',
      );
    await save('js-$name', await _run('node', [jsRunner.path]));
    final wasmRunner = File('${build.path}/run_$name.mjs')
      ..writeAsStringSync(
        'import * as m from ${_js('${build.path}/$name.mjs')};\n'
        'import {readFileSync} from "node:fs";\n'
        'const bytes = readFileSync(${_js('${build.path}/$name.wasm')});\n'
        'const app = await (await m.compile(bytes)).instantiate({});\n'
        'app.invokeMain();\n',
      );
    await save('wasm-$name', await _run('node', [wasmRunner.path]));
  }
}

const String _page = '''
<!doctype html><meta charset="utf-8">
<meta name="viewport" content="width=device-width">
<pre id="status">Running the d3-ease benchmarks…</pre>
<script type="module">
const params = new URLSearchParams(location.search);
const label = params.get('label') || 'browser';
const modes = ['js-base', 'js-opt', 'wasm-base', 'wasm-opt'];
const mode = params.get('mode') || modes[0];
const [target, version] = mode.split('-');
const lines = [];
const log = console.log;
console.log = (...args) => {
  log(...args);
  if (String(args[0]).startsWith('{"case":')) lines.push(JSON.parse(args[0]));
};
const status = document.querySelector('#status');
try {
  if (target === 'js') {
    await new Promise((ok, fail) => {
      const s = document.createElement('script');
      s.src = version + '.js'; s.onload = ok; s.onerror = fail;
      document.body.append(s);
    });
  } else {
    const m = await import('./' + version + '.mjs');
    const app = await (await m.compileStreaming(fetch(version + '.wasm'))).instantiate({});
    app.invokeMain();
  }
  await fetch('/results', {method: 'POST', body: JSON.stringify({label, mode, userAgent: navigator.userAgent, lines})});
  status.textContent = label + ' ' + mode + ' done';
  const next = modes[modes.indexOf(mode) + 1];
  location.href = next ? '?label=' + label + '&mode=' + next : 'upstream.html?label=' + label;
} catch (error) {
  status.textContent = String(error);
  await fetch('/results', {method: 'POST', body: JSON.stringify({label, mode, error: String(error)})});
}
</script>
''';

Future<void> _web(Directory dir) async {
  dir.createSync(recursive: true);
  await _compile(dir, 'base', 'baseline_bench.dart');
  await _compile(dir, 'opt', 'ease_bench.dart');
  File('${dir.path}/index.html').writeAsStringSync(_page);
  // The upstream page: the cases of ease_bench.mjs on the pinned source in
  // the same browser, with performance.now() of the page.
  final mjs = File('$_package/tool/bench/ease_bench.mjs')
      .readAsStringSync()
      .replaceFirst(
        "import * as d3 from '../../../../third_party/d3-ease/src/index.js';",
        "import * as d3 from './d3-ease/index.js';",
      )
      .replaceFirst("import {performance} from 'node:perf_hooks';", '');
  File('${dir.path}/upstream.mjs').writeAsStringSync(mjs);
  final source = Directory('$_package/../../third_party/d3-ease/src');
  final copy = Directory('${dir.path}/d3-ease')..createSync();
  for (final file in source.listSync().whereType<File>()) {
    file.copySync('${copy.path}/${file.uri.pathSegments.last}');
  }
  File('${dir.path}/upstream.html').writeAsStringSync('''
<!doctype html><meta charset="utf-8">
<meta name="viewport" content="width=device-width">
<pre id="status">Running upstream d3-ease…</pre>
<script type="module">
const label = new URLSearchParams(location.search).get('label') || 'browser';
const lines = [];
const log = console.log;
console.log = (...args) => { log(...args); lines.push(JSON.parse(args[0])); };
await import('./upstream.mjs');
await fetch('/results', {method: 'POST', body: JSON.stringify({label, mode: 'upstream', userAgent: navigator.userAgent, lines})});
document.querySelector('#status').textContent = label + ' upstream done: all modes recorded';
</script>
''');
  final server = await HttpServer.bind(InternetAddress.anyIPv4, 8776);
  print('Serving ${dir.path} on port 8776');
  await for (final request in server) {
    await _serve(dir, request);
  }
}

Future<void> _serve(Directory dir, HttpRequest request) async {
  final response = request.response;
  if (request.method == 'POST' && request.uri.path == '/results') {
    final body = await utf8.decoder.bind(request).join();
    final data = jsonDecode(body) as Map<String, Object?>;
    final name = '${data['label']}-${data['mode']}';
    if (!RegExp(r'^[A-Za-z0-9_-]+$').hasMatch(name)) {
      response.statusCode = 400;
    } else {
      File('${dir.path}/$name.json')
          .writeAsStringSync(const JsonEncoder.withIndent('  ').convert(data));
      print('RESULT $name');
    }
    await response.close();
    return;
  }
  final path = request.uri.path == '/' ? '/index.html' : request.uri.path;
  final file = File('${dir.path}$path');
  if (path.contains('..') || !file.existsSync()) {
    response.statusCode = 404;
    await response.close();
    return;
  }
  final type = switch (path.split('.').last) {
    'html' => 'text/html',
    'js' || 'mjs' => 'text/javascript',
    'wasm' => 'application/wasm',
    _ => 'application/octet-stream',
  };
  response.headers
    ..set('Content-Type', type)
    ..set('Cache-Control', 'no-store');
  await response.addStream(file.openRead());
  await response.close();
}

const String _nativeMain = r'''
// Original code, not ported from d3-ease: the release benchmark harness.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';

import 'baseline_bench.dart' as baseline;
import 'ease_bench.dart' as optimized;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MaterialApp(
    home: Scaffold(body: Center(child: Text('d3-ease release benchmark'))),
  ));
  await Future<void>.delayed(const Duration(seconds: 2));
  for (final base in [true, false]) {
    final lines = base ? baseline.runBenchmarks() : optimized.runBenchmarks();
    final text = jsonEncode({
      'label': Platform.operatingSystem,
      'mode': base ? 'native-base' : 'native-opt',
      'userAgent': Platform.version,
      'lines': lines.map(jsonDecode).toList(),
    });
    print(text);
    // iOS asks for the local network permission before the first upload,
    // so the results also go to tmp/ of the app container, which
    // `xcrun devicectl device copy from` reads.
    File('${Directory.systemTemp.path}/ease_results.jsonl')
        .writeAsStringSync('$text\n', mode: FileMode.append);
    final client = HttpClient();
    try {
      const host = String.fromEnvironment('BENCH_HOST', defaultValue: '127.0.0.1');
      final request = await client.postUrl(Uri.parse('http://$host:8776/results'));
      request.write(text);
      await (await request.close()).drain<void>();
    } on Object catch (error) {
      print('UPLOAD_ERROR $error');
    }
    client.close();
  }
  print('EASE_NATIVE_DONE');
}
''';

Future<void> _native(Directory dir) async {
  if (dir.existsSync()) {
    stderr.writeln('${dir.path} exists: choose a new folder.');
    exit(2);
  }
  final flutter = '${File(_dart).parent.parent.parent.parent.path}/flutter';
  await _run(flutter, [
    'create',
    '--platforms=macos,ios,android',
    '--org=dev.artflutter',
    '--project-name=ease_bench',
    dir.path,
  ]);
  final pubspec = File('${dir.path}/pubspec.yaml');
  pubspec.writeAsStringSync(
    pubspec.readAsStringSync().replaceFirst(
      'dependencies:',
      'dependencies:\n  flutter_d3_ease_port:\n    path: $_package',
    ),
  );
  final lib = '${dir.path}/lib';
  File('$_package/test/port/baseline_ease.dart')
      .copySync('$lib/baseline_ease.dart');
  File('$_package/tool/bench/bench_runner.dart')
      .copySync('$lib/bench_runner.dart');
  File('$lib/baseline_bench.dart').writeAsStringSync(
    File('$_package/tool/bench/baseline_bench.dart')
        .readAsStringSync()
        .replaceFirst(
          '../../test/port/baseline_ease.dart',
          'baseline_ease.dart',
        ),
  );
  File('$_package/tool/bench/ease_bench.dart').copySync('$lib/ease_bench.dart');
  File('$lib/main.dart').writeAsStringSync(_nativeMain);
  void patch(String path, String from, String to) {
    final file = File('${dir.path}/$path');
    file.writeAsStringSync(file.readAsStringSync().replaceFirst(from, to));
  }

  for (final path in const [
    'macos/Runner/Release.entitlements',
    'macos/Runner/DebugProfile.entitlements',
  ]) {
    patch(
      path,
      '</dict>',
      '<key>com.apple.security.network.client</key><true/>\n</dict>',
    );
  }
  patch(
    'android/app/src/main/AndroidManifest.xml',
    '<application',
    '<uses-permission android:name="android.permission.INTERNET"/>\n'
        '    <application android:usesCleartextTraffic="true"',
  );
  patch(
    'ios/Runner/Info.plist',
    '</dict>',
    '<key>NSAppTransportSecurity</key><dict>'
        '<key>NSAllowsArbitraryLoads</key><true/></dict>\n</dict>',
  );
  print('Prepared the native harness in ${dir.path}');
}

const String _demoMain = r'''
// Original code, not ported from d3-ease: the frame profile of the Ease page.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' show FramePhase;

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import 'ease_page.dart';

const _warmup = 120;
const _frames = 600;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final model = EaseDemoController()..selectFamily(EaseFamily.elastic);
  final timings = <FrameTiming>[];
  var frames = 0;
  int? start;
  runApp(MaterialApp(home: Scaffold(body: EaseDemoPage(controller: model))));
  SchedulerBinding.instance.addTimingsCallback(timings.addAll);
  void frame(Duration _) {
    frames++;
    if (frames == _warmup) {
      start = SchedulerBinding.instance.currentSystemFrameTimeStamp.inMicroseconds;
    }
    if (frames < _warmup + _frames) {
      SchedulerBinding.instance.addPostFrameCallback(frame);
      return;
    }
    Future<void>.delayed(const Duration(seconds: 1), () async {
      final kept = [
        for (final t in timings)
          if (t.timestampInMicroseconds(FramePhase.vsyncStart) >= start!) t,
      ];
      List<int> sorted(int Function(FrameTiming) read) =>
          kept.map(read).toList()..sort();
      int p(List<int> v, double q) => v[((v.length - 1) * q).round()];
      final build = sorted((t) => t.buildDuration.inMicroseconds);
      final raster = sorted((t) => t.rasterDuration.inMicroseconds);
      final total = sorted((t) => t.totalSpan.inMicroseconds);
      final text = jsonEncode({
        'label': Platform.operatingSystem,
        'mode': 'frames',
        'frames': kept.length,
        'warmupFrames': _warmup,
        'buildP50Us': p(build, 0.5),
        'buildP95Us': p(build, 0.95),
        'buildMaxUs': build.last,
        'rasterP50Us': p(raster, 0.5),
        'rasterP95Us': p(raster, 0.95),
        'rasterMaxUs': raster.last,
        'totalP95Us': p(total, 0.95),
        'over8ms': kept
            .where(
              (t) =>
                  t.buildDuration.inMicroseconds > 8333 ||
                  t.rasterDuration.inMicroseconds > 8333,
            )
            .length,
      });
      print(text);
      File('${Directory.systemTemp.path}/ease_frames.json')
          .writeAsStringSync(text);
      final client = HttpClient();
      try {
        const host = String.fromEnvironment('BENCH_HOST', defaultValue: '127.0.0.1');
        final request = await client.postUrl(Uri.parse('http://$host:8776/results'));
        request.write(text);
        await (await request.close()).drain<void>();
      } on Object catch (error) {
        print('UPLOAD_ERROR $error');
      }
      client.close();
      print('EASE_DEMO_DONE');
    });
  }

  SchedulerBinding.instance.addPostFrameCallback(frame);
}
''';

void _demo(Directory dir) {
  final pubspec = File('${dir.path}/pubspec.yaml');
  final text = pubspec.readAsStringSync();
  if (!text.contains('material_ui:')) {
    pubspec.writeAsStringSync(
      text.replaceFirst(
        'dependencies:',
        'dependencies:\n  material_ui: 1.10.0',
      ),
    );
  }
  File('$_package/../../apps/d3_demo/lib/pages/ease_page.dart')
      .copySync('${dir.path}/lib/ease_page.dart');
  File('${dir.path}/lib/demo_profile.dart').writeAsStringSync(_demoMain);
  print('Added the Ease page profile to ${dir.path}');
}
