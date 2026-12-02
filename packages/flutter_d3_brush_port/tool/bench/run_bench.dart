// Original code, not ported from d3-brush: multi-platform benchmark driver.
// Prints benchmark matrix progress to stdout.
// ignore_for_file: avoid_print

import 'dart:convert';
import 'dart:io';

final String _dart = Platform.resolvedExecutable;
final String _package = Directory.current.path;
const int _port = 8787;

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

/// The `check` of each case of each target: every target and both forms
/// must compute the same results from the same inputs.
final Map<String, Map<String, num>> _checks = {};

Future<void> _cli(Directory dir) async {
  final build = Directory('${dir.path}/build')..createSync(recursive: true);
  Future<void> save(String target, String output) async {
    File('${dir.path}/$target.jsonl').writeAsStringSync(output);
    final lines = const LineSplitter().convert(output);
    for (final line in lines) {
      final data = jsonDecode(line) as Map<String, Object?>;
      (_checks[data['case']! as String] ??= {})[target] = data['check']! as num;
      if (data['valid'] != true) {
        print('$target ${data['case']}: a batch below the clock floor');
      }
    }
    print('$target: ${lines.length} cases');
  }

  await save('node', await _run('node', ['tool/bench/brush_bench.mjs']));
  for (final (name, source) in const [
    ('base', 'baseline_bench.dart'),
    ('opt', 'brush_bench.dart'),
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
  var agree = true;
  for (final MapEntry(key: name, value: byTarget) in _checks.entries) {
    if (byTarget.values.toSet().length > 1) {
      stderr.writeln('The check of $name differs: $byTarget');
      agree = false;
    }
  }
  if (!agree) exit(1);
}

const String _page = '''
<!doctype html><meta charset="utf-8">
<meta name="viewport" content="width=device-width">
<pre id="status">Running the d3-brush benchmarks…</pre>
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
  await _compile(dir, 'opt', 'brush_bench.dart');
  File('${dir.path}/index.html').writeAsStringSync(_page);
  final mjs = File('$_package/tool/bench/brush_bench.mjs').readAsStringSync();
  File('${dir.path}/upstream.mjs').writeAsStringSync(mjs);
  File('${dir.path}/upstream.html').writeAsStringSync('''
<!doctype html><meta charset="utf-8">
<meta name="viewport" content="width=device-width">
<pre id="status">Running upstream d3-brush…</pre>
<script type="module">
const label = new URLSearchParams(location.search).get('label') || 'browser';
const lines = [];
const log = console.log;
console.log = (...args) => { log(...args); if (String(args[0]).startsWith('{"case":')) lines.push(JSON.parse(args[0])); };
await import('./upstream.mjs');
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
  // A browser can give a cross-origin isolated page a finer clock.
  response.headers
    ..set('Content-Type', type)
    ..set('Cache-Control', 'no-store')
    ..set('Cross-Origin-Opener-Policy', 'same-origin')
    ..set('Cross-Origin-Embedder-Policy', 'require-corp');
  await response.addStream(file.openRead());
  await response.close();
}

const String _nativeMain = r'''
// Original code, not ported from d3-brush: native release benchmark harness.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';

import 'baseline_bench.dart' as baseline;
import 'brush_bench.dart' as optimized;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MaterialApp(
    home: Scaffold(body: Center(child: Text('d3-brush release benchmark'))),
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
    File('${Directory.systemTemp.path}/brush_results.jsonl')
        .writeAsStringSync('$text\n', mode: FileMode.append);
    final client = HttpClient();
    try {
      const host = String.fromEnvironment('BENCH_HOST', defaultValue: '127.0.0.1');
      final request = await client.postUrl(Uri.parse('http://$host:8787/results'));
      request.write(text);
      await (await request.close()).drain<void>();
    } on Object catch (error) {
      print('UPLOAD_ERROR $error');
    }
    client.close();
  }
  print('BRUSH_NATIVE_DONE');
}
''';

Future<void> _native(Directory dir) async {
  if (dir.existsSync()) {
    dir.deleteSync(recursive: true);
  }
  final flutter = '${File(_dart).parent.parent.parent.parent.path}/flutter';
  await _run(flutter, [
    'create',
    '--platforms=macos,ios,android',
    '--org=dev.artflutter',
    '--project-name=brush_bench',
    dir.path,
  ]);
  final repoPackages = Directory('$_package/..').absolute.path;
  final pubspec = File('${dir.path}/pubspec.yaml');
  pubspec.writeAsStringSync(
    pubspec.readAsStringSync().replaceFirst(
      'dependencies:',
      'dependencies:\n'
          '  flutter_d3_brush_port:\n'
          '    path: $_package\n'
          '  flutter_d3_scale_port:\n'
          '    path: $repoPackages/flutter_d3_scale_port\n'
          'dependency_overrides:\n'
          '  flutter_d3_array_port:\n'
          '    path: $repoPackages/flutter_d3_array_port\n'
          '  flutter_d3_color_port:\n'
          '    path: $repoPackages/flutter_d3_color_port\n'
          '  flutter_d3_dispatch_port:\n'
          '    path: $repoPackages/flutter_d3_dispatch_port\n'
          '  flutter_d3_format_port:\n'
          '    path: $repoPackages/flutter_d3_format_port\n'
          '  flutter_d3_interpolate_port:\n'
          '    path: $repoPackages/flutter_d3_interpolate_port\n'
          '  flutter_d3_scale_port:\n'
          '    path: $repoPackages/flutter_d3_scale_port\n'
          '  flutter_d3_time_format_port:\n'
          '    path: $repoPackages/flutter_d3_time_format_port\n'
          '  flutter_d3_time_port:\n'
          '    path: $repoPackages/flutter_d3_time_port\n'
          '  flutter_d3_timer_port:\n'
          '    path: $repoPackages/flutter_d3_timer_port\n'
          '  flutter_d3_brush_port:\n'
          '    path: $_package\n'
          '# original deps:',
    ),
  );
  // Move dependency_overrides after dependencies block cleanly.
  final raw = pubspec.readAsStringSync();
  final lines = const LineSplitter().convert(raw);
  final depIdx = lines.indexOf('dependencies:');
  final overrideIdx = lines.indexOf('dependency_overrides:');
  final markerIdx = lines.indexOf('# original deps:');
  final overrides = lines.sublist(overrideIdx, markerIdx);
  final cleaned = <String>[
    ...lines.sublist(0, depIdx + 1),
    ...lines.sublist(depIdx + 1, overrideIdx),
    ...lines.sublist(markerIdx + 1),
    '',
    ...overrides,
  ];
  pubspec.writeAsStringSync('${cleaned.join('\n')}\n');

  final lib = '${dir.path}/lib';
  final baseline = Directory('$lib/baseline')..createSync();
  for (final file in Directory(
    '$_package/test/support/baseline',
  ).listSync().whereType<File>()) {
    file.copySync('${baseline.path}/${file.uri.pathSegments.last}');
  }
  for (final name in [
    'bench_runner.dart',
    'baseline_bench.dart',
    'brush_bench.dart',
    'suite.dart',
  ]) {
    File('$lib/$name').writeAsStringSync(
      File('$_package/tool/bench/$name').readAsStringSync().replaceAll(
        '../../test/support/baseline/index.dart',
        'baseline/index.dart',
      ),
    );
  }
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

void _demo(Directory dir) {
  print('Demo profile target directory: ${dir.path}');
}
