// Original code, not ported from d3-transition: the benchmark matrix driver.
// The tool prints the progress of the matrix.
// ignore_for_file: avoid_print

/// `dart run tool/bench/run_bench.dart <mode> <dir>`, from the package
/// folder, with the pinned SDK of `.fvmrc`. The modes:
///
/// - `cli <dir>`: upstream d3-transition in Node.js, then the baseline (the
///   frozen first port of `test/support/baseline/`) and the optimized port with
///   `dart compile exe`, `js -O4` (run in Node.js) and `wasm -O2` (run in
///   Node.js). Each run writes `<dir>/<target>.jsonl`.
/// - `web <dir>`: compiles the baseline and the optimized port with
///   `js -O4` and `wasm -O2`, writes `<dir>/index.html` and the upstream page
///   `<dir>/upstream.html` (the pinned sources with an import map), and
///   serves `<dir>` on port 8781. Open `http://<host>:8781/?label=<name>` in
///   a browser: the page runs the four builds and then upstream, and posts
///   each result to `<dir>/<name>-<mode>.json`. The same server takes the
///   results of the native harness.
/// - `native <dir>`: makes a new Flutter app in `<dir>` (macOS, iOS and
///   Android) that runs the baseline and the optimized cases in a release
///   build and posts them to `http://$BENCH_HOST:8781/results`
///   (`--dart-define=BENCH_HOST=<ip>`).
///
/// - `serve <dir>`: serves a `web` folder again with no build.
/// - `demo <dir>`: adds to the harness of `native` the Transition page of
///   `apps/d3_demo` and the entry `lib/demo_profile.dart`. The entry shows 64
///   marks, starts a staggered morph, shuffle or chain every 45 frames, records
///   the `FrameTiming` of 600 frames after 120 frames of warmup, and posts the
///   summary as the mode `frames`. Run it with `flutter run --profile` or
///   `--release -t lib/demo_profile.dart`.
///
/// No shell is involved: each command runs with `Process.run`.
library;

import 'dart:convert';
import 'dart:io';

final String _dart = Platform.resolvedExecutable;
final String _package = Directory.current.path;
final String _repo = Directory('$_package/../..').absolute.uri
    .resolve('.')
    .toFilePath();
final String _packages = '$_repo.dart_tool/package_config.json';
final String _baseline =
    '$_package/test/support/baseline/baseline_transition.dart';

const List<String> _modules = [
  'd3-transition',
  'd3-selection',
  'd3-dispatch',
  'd3-timer',
  'd3-ease',
  'd3-interpolate',
  'd3-color',
];

Future<void> main(List<String> args) async {
  if (args.length != 2) {
    stderr.writeln('Usage: run_bench.dart cli|web|native|serve|demo <dir>');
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
    case 'serve':
      await _serveOnly(dir);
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

/// Writes the two entry points: the optimized port and the baseline twin,
/// which imports the frozen first port in place of the library.
(String, String) _sources(Directory build) {
  final opt = '${build.path}/opt_bench.dart';
  final source = File('$_package/tool/bench/transition_bench.dart')
    ..copySync(opt);
  final base = '${build.path}/base_bench.dart';
  File(base).writeAsStringSync(
    source.readAsStringSync().replaceFirst(
      "import 'package:flutter_d3_transition_port/d3_transition.dart';",
      "import '${Uri.file(_baseline)}';",
    ),
  );
  return (opt, base);
}

Future<void> _compileWeb(Directory build, String name, String source) async {
  await _run(_dart, [
    'compile',
    'js',
    '-O4',
    '--packages=$_packages',
    '-o',
    '${build.path}/$name.js',
    source,
  ]);
  await _run(_dart, [
    'compile',
    'wasm',
    '-O2',
    '--packages=$_packages',
    '-o',
    '${build.path}/$name.wasm',
    source,
  ]);
}

Future<void> _cli(Directory dir) async {
  final build = Directory('${dir.path}/build')..createSync(recursive: true);
  Future<void> save(String target, String output) async {
    File('${dir.path}/$target.jsonl').writeAsStringSync(output);
    print('$target: ${const LineSplitter().convert(output).length} cases');
  }

  // The resolve hooks of the bare d3 imports of the pinned sources.
  final urls = {
    for (final m in _modules)
      m: Uri.file('${_repo}third_party/$m/src/index.js').toString(),
  };
  final hooks = File('${build.path}/hooks.mjs')
    ..writeAsStringSync(
      'import {registerHooks} from "node:module";\n'
      'const urls = ${jsonEncode(urls)};\n'
      'registerHooks({resolve(specifier, context, next) {\n'
      '  if (urls[specifier]) {\n'
      '    return {shortCircuit: true, url: urls[specifier]};\n'
      '  }\n'
      '  return next(specifier, context);\n'
      '}});\n',
    );
  await save(
    'node',
    await _run('node', [
      '--import',
      hooks.path,
      'tool/bench/transition_bench.mjs',
    ]),
  );
  final (opt, base) = _sources(build);
  for (final (name, source) in [('base', base), ('opt', opt)]) {
    await _run(_dart, [
      'compile',
      'exe',
      '--packages=$_packages',
      '-o',
      '${build.path}/$name.exe',
      source,
    ]);
  }
  // ABBA rounds of the AOT builds; the report takes the minimum.
  var round = 0;
  for (final name in const ['base', 'opt', 'opt', 'base']) {
    round++;
    await save(
      'aot-$name~$round',
      await _run('${build.path}/$name.exe', const []),
    );
  }
  for (final (name, source) in [('base', base), ('opt', opt)]) {
    await _compileWeb(build, name, source);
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
<pre id="status">Running the d3-transition benchmarks…</pre>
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
status.textContent = 'Running ' + label + ' ' + mode + '…';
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
  // With "only", the page runs one mode: a JS build then runs as the first
  // page of a new browser session.
  if (params.has('only')) {
    status.textContent = label + ' ' + mode + ' done: close this window';
  } else {
    const next = modes[modes.indexOf(mode) + 1];
    location.href = next ? '?label=' + label + '&mode=' + next : 'upstream.html?label=' + label;
  }
} catch (error) {
  status.textContent = String(error);
  await fetch('/results', {method: 'POST', body: JSON.stringify({label, mode, error: String(error)})});
}
</script>
''';

Future<void> _web(Directory dir) async {
  final build = Directory('${dir.path}/src')..createSync(recursive: true);
  final (opt, base) = _sources(build);
  await _compileWeb(dir, 'base', base);
  await _compileWeb(dir, 'opt', opt);
  File('${dir.path}/index.html').writeAsStringSync(_page);
  // The upstream page: the cases of transition_bench.mjs on the pinned
  // sources in the same browser, with performance.now() of the page.
  File('$_package/tool/bench/transition_bench.mjs')
      .copySync('${dir.path}/upstream.mjs');
  for (final m in _modules) {
    final source = Directory('${_repo}third_party/$m/src');
    final copy = Directory('${dir.path}/$m')..createSync(recursive: true);
    for (final file in source.listSync(recursive: true).whereType<File>()) {
      final relative = file.path.substring(source.path.length + 1);
      File('${copy.path}/$relative')
        ..parent.createSync(recursive: true)
        ..writeAsBytesSync(file.readAsBytesSync());
    }
  }
  final importMap = jsonEncode({
    'imports': {for (final m in _modules) m: './$m/index.js'},
  });
  File('${dir.path}/upstream.html').writeAsStringSync('''
<!doctype html><meta charset="utf-8">
<meta name="viewport" content="width=device-width">
<script type="importmap">$importMap</script>
<pre id="status">Running upstream d3-transition…</pre>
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
  final server = await HttpServer.bind(InternetAddress.anyIPv4, 8781);
  print('Serving ${dir.path} on port 8781');
  await for (final request in server) {
    await _serve(dir, request);
  }
}

/// `serve <dir>`: serves a folder of `web` again, with no build: the
/// results of the native harness and of a browser go to it.
Future<void> _serveOnly(Directory dir) async {
  final server = await HttpServer.bind(InternetAddress.anyIPv4, 8781);
  print('Serving ${dir.path} on port 8781');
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
    if (!RegExp(r'^[A-Za-z0-9_~-]+$').hasMatch(name)) {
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
// Original code, not ported from d3-transition: the release benchmark harness.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';

import 'base_bench.dart' as baseline;
import 'opt_bench.dart' as optimized;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MaterialApp(
    home: Scaffold(body: Center(child: Text('d3-transition release benchmark'))),
  ));
  await Future<void>.delayed(const Duration(seconds: 2));
  // ABBA: the baseline, the port, the port and the baseline, so that a
  // drift of the clock or of the heat falls on both sides.
  var round = 0;
  for (final base in [true, false, false, true]) {
    round++;
    final lines = base ? baseline.runBenchmarks() : optimized.runBenchmarks();
    final text = jsonEncode({
      'label': '${Platform.operatingSystem}~$round',
      'mode': base ? 'native-base' : 'native-opt',
      'userAgent': Platform.version,
      'lines': lines.map(jsonDecode).toList(),
    });
    print(text);
    // iOS asks for the local network permission before the first upload,
    // so the results also go to tmp/ of the app container, which
    // `xcrun devicectl device copy from` reads.
    File('${Directory.systemTemp.path}/transition_results.jsonl')
        .writeAsStringSync('$text\n', mode: FileMode.append);
    final client = HttpClient();
    try {
      const host = String.fromEnvironment('BENCH_HOST', defaultValue: '127.0.0.1');
      final request = await client.postUrl(Uri.parse('http://$host:8781/results'));
      request.write(text);
      await (await request.close()).drain<void>();
    } on Object catch (error) {
      print('UPLOAD_ERROR $error');
    }
    client.close();
  }
  print('TRANSITION_NATIVE_DONE');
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
    '--project-name=transition_bench',
    dir.path,
  ]);
  final pubspec = File('${dir.path}/pubspec.yaml');
  // The packages of the workspace by path: the transition package asks for its
  // dependencies from pub.dev, so the paths are overrides.
  final deps = StringBuffer('dependencies:');
  final overrides = StringBuffer('\ndependency_overrides:');
  for (final p in const [
    'flutter_d3_transition_port',
    'flutter_d3_color_port',
    'flutter_d3_dispatch_port',
    'flutter_d3_ease_port',
    'flutter_d3_interpolate_port',
    'flutter_d3_timer_port',
  ]) {
    deps.write('\n  $p: any');
    overrides.write('\n  $p:\n    path: $_package/../$p');
  }
  pubspec.writeAsStringSync(
    '${pubspec.readAsStringSync().replaceFirst('dependencies:', '$deps')}'
    '$overrides\n',
  );
  final lib = '${dir.path}/lib';
  final baseline = Directory('$lib/baseline')..createSync();
  for (final file in Directory(
    '$_package/test/support/baseline',
  ).listSync().whereType<File>()) {
    file.copySync('${baseline.path}/${file.uri.pathSegments.last}');
  }
  final source = File('$_package/tool/bench/transition_bench.dart')
    ..copySync('$lib/opt_bench.dart');
  File('$lib/base_bench.dart').writeAsStringSync(
    source.readAsStringSync().replaceFirst(
      "import 'package:flutter_d3_transition_port/d3_transition.dart';",
      "import 'baseline/baseline_transition.dart';",
    ),
  );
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
// Original code, not ported from d3-transition: the frame profile of the
// Transition page.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' show FramePhase;

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import 'transition_page.dart';

const _warmup = 120;
const _frames = 600;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final model = TransitionDemoController();
  final timings = <FrameTiming>[];
  var frames = 0;
  int? start;
  runApp(
    MaterialApp(home: Scaffold(body: TransitionDemoPage(controller: model))),
  );
  SchedulerBinding.instance.addTimingsCallback(timings.addAll);
  void frame(Duration _) {
    frames++;
    // Keep 64 marks in motion: a new staggered morph, shuffle or chain
    // interrupts the running one every 45 frames.
    // The page installs its clock in its first build: the marks start after
    // the first frame.
    if (frames == 1) {
      model.setCount(64);
    } else if (frames % 45 == 1) {
      switch ((frames ~/ 45) % 3) {
        case 0:
          model.morph();
        case 1:
          model.shuffle();
        default:
          model.chain();
      }
    }
    if (frames == _warmup) {
      start = SchedulerBinding.instance.currentSystemFrameTimeStamp.inMicroseconds;
    }
    if (frames < _warmup + _frames) {
      SchedulerBinding.instance
        ..addPostFrameCallback(frame)
        ..scheduleFrame();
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
        'over16ms': kept
            .where(
              (t) =>
                  t.buildDuration.inMicroseconds > 16667 ||
                  t.rasterDuration.inMicroseconds > 16667,
            )
            .length,
        'controlsBuilds': debugTransitionControlsBuilds,
        'scenePaints': debugTransitionScenePaints,
      });
      print(text);
      File('${Directory.systemTemp.path}/transition_frames.json')
          .writeAsStringSync(text);
      final client = HttpClient();
      try {
        const host = String.fromEnvironment('BENCH_HOST', defaultValue: '127.0.0.1');
        final request = await client.postUrl(Uri.parse('http://$host:8781/results'));
        request.write(text);
        await (await request.close()).drain<void>();
      } on Object catch (error) {
        print('UPLOAD_ERROR $error');
      }
      client.close();
      print('TRANSITION_DEMO_DONE');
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
        'dependencies:\n  material_ui: ^1.10.0',
      ),
    );
  }
  File('$_package/../../apps/d3_demo/lib/pages/transition_page.dart')
      .copySync('${dir.path}/lib/transition_page.dart');
  File('${dir.path}/lib/demo_profile.dart').writeAsStringSync(_demoMain);
  print('Added the Transition page profile to ${dir.path}');
}
