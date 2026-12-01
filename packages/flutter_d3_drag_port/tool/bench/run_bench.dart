// Original code, not ported from d3-drag: multi-platform benchmark driver.
// Prints benchmark matrix progress to stdout.
// ignore_for_file: avoid_print

import 'dart:convert';
import 'dart:io';

final String _dart = Platform.resolvedExecutable;
final String _package = Directory.current.path;
const int _port = 18797;

Future<void> main(List<String> args) async {
  if (args.length < 2) {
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
      await _demo(dir);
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

  await save(
    'node',
    await _run('node', [
      '--import',
      './tool/reference/loader.mjs',
      'tool/bench/drag_bench.mjs',
    ]),
  );
  for (final (name, source) in const [
    ('base', 'baseline_bench.dart'),
    ('opt', 'drag_bench.dart'),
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
<pre id="status">Running the d3-drag benchmarks…</pre>
<script type="module">
const params = new URLSearchParams(location.search);
const label = params.get('label') || 'browser';
const modes = ['js-base', 'js-opt', 'wasm-base', 'wasm-opt'];
const mode = params.get('mode') || modes[0];
const only = params.get('only') === '1';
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
  if (!only) {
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
  dir.createSync(recursive: true);
  await _compile(dir, 'base', 'baseline_bench.dart');
  await _compile(dir, 'opt', 'drag_bench.dart');
  File('${dir.path}/index.html').writeAsStringSync(_page);
  for (final name in ['d3-drag', 'd3-dispatch', 'd3-selection']) {
    final source = Directory('$_package/../../third_party/$name');
    for (final entity in source.listSync(recursive: true)) {
      if (entity is! File ||
          !entity.path.endsWith('.js') ||
          !entity.path.contains('/src/')) {
        continue;
      }
      final relative = entity.path.substring(source.path.length);
      final target = File('${dir.path}/third_party/$name$relative');
      target.parent.createSync(recursive: true);
      entity.copySync(target.path);
    }
  }
  for (final relative in [
    'tool/bench/drag_bench.mjs',
    'tool/reference/upstream_harness.mjs',
  ]) {
    final target = File('${dir.path}/packages/flutter_d3_drag_port/$relative');
    target.parent.createSync(recursive: true);
    File('$_package/$relative').copySync(target.path);
  }
  File('${dir.path}/upstream.html').writeAsStringSync('''
<!doctype html><meta charset="utf-8">
<meta name="viewport" content="width=device-width">
<pre id="status">Running upstream d3-drag…</pre>
<script type="importmap">{"imports":{"d3-dispatch":"/third_party/d3-dispatch/src/index.js","d3-selection":"/third_party/d3-selection/src/index.js"}}</script>
<script type="module">
const label = new URLSearchParams(location.search).get('label') || 'browser';
const lines = [];
const log = console.log;
console.log = (...args) => { log(...args); if (String(args[0]).startsWith('{"case":')) lines.push(JSON.parse(args[0])); };
await import('./packages/flutter_d3_drag_port/tool/bench/drag_bench.mjs');
await fetch('/results', {method: 'POST', body: JSON.stringify({label, mode: 'upstream', userAgent: navigator.userAgent, lines})});
document.querySelector('#status').textContent = label + ' upstream done: all modes recorded';
</script>
''');
  final server = await HttpServer.bind(InternetAddress.anyIPv4, _port);
  print('Serving ${dir.path} on port $_port');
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
// Original code, not ported from d3-drag: native release benchmark harness.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';

import 'baseline_bench.dart' as baseline;
import 'drag_bench.dart' as optimized;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MaterialApp(
    home: Scaffold(body: Center(child: Text('d3-drag release benchmark'))),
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
    File('${Directory.systemTemp.path}/drag_results.jsonl')
        .writeAsStringSync('$text\n', mode: FileMode.append);
    final client = HttpClient();
    try {
      const host = String.fromEnvironment('BENCH_HOST', defaultValue: '127.0.0.1');
      final request = await client.postUrl(Uri.parse('http://$host:18797/results'));
      request.write(text);
      await (await request.close()).drain<void>();
    } on Object catch (error) {
      print('UPLOAD_ERROR $error');
    }
    client.close();
  }
  print('DRAG_NATIVE_DONE');
}
''';

Future<void> _native(Directory dir) async {
  if (dir.existsSync()) {
    throw StateError('Destination already exists: ${dir.path}');
  }
  final flutter = '${File(_dart).parent.parent.parent.parent.path}/flutter';
  await _run(flutter, [
    'create',
    '--platforms=macos,ios,android',
    '--org=dev.artflutter',
    '--project-name=drag_bench',
    dir.path,
  ]);
  File('${dir.path}/pubspec.yaml').writeAsStringSync('''
name: drag_bench
environment:
  sdk: ^3.13.0
dependencies:
  flutter:
    sdk: flutter
  flutter_d3_drag_port:
    path: $_package
dependency_overrides:
  flutter_d3_dispatch_port:
    path: $_package/../flutter_d3_dispatch_port
''');

  final lib = '${dir.path}/lib';
  final baselineDir = Directory('$lib/baseline')..createSync();
  for (final file in Directory(
    '$_package/test/port/baseline',
  ).listSync().whereType<File>()) {
    file.copySync('${baselineDir.path}/${file.uri.pathSegments.last}');
  }
  File('$_package/tool/bench/bench_runner.dart')
      .copySync('$lib/bench_runner.dart');
  File('$lib/baseline_bench.dart').writeAsStringSync(
    File('$_package/tool/bench/baseline_bench.dart')
        .readAsStringSync()
        .replaceFirst(
          '../../test/port/baseline/baseline.dart',
          'baseline/baseline.dart',
        ),
  );
  File('$_package/tool/bench/drag_bench.dart').copySync('$lib/drag_bench.dart');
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

Future<void> _demo(Directory dir) async {
  await _native(dir);
  final pubspec = File('${dir.path}/pubspec.yaml');
  pubspec.writeAsStringSync(
    pubspec.readAsStringSync().replaceFirst(
      'dependencies:',
      'dependencies:\n  material_ui: 1.10.0',
    ),
  );
  File('$_package/../../apps/d3_demo/lib/pages/drag_page.dart')
      .copySync('${dir.path}/lib/drag_page.dart');
  File('${dir.path}/lib/main.dart').writeAsStringSync(
    File('$_package/../../apps/d3_demo/lib/main_drag_profile.dart')
        .readAsStringSync()
        .replaceFirst('package:d3_demo/pages/drag_page.dart', 'drag_page.dart'),
  );
  print('Prepared the isolated demo profile app in ${dir.path}');
}
