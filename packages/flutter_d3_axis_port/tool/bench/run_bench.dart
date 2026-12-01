// Original code, not ported from d3-axis: benchmark matrix driver.
// ignore_for_file: avoid_print

/// `dart run tool/bench/run_bench.dart <mode> <dir>`, from the package folder.
///
/// - `cli <dir>`: upstream d3-axis in Node.js, plus baseline and optimized port
///   via `dart compile exe`, `dart compile js -O4` (in Node.js), and
///   `dart compile wasm -O2` (in Node.js).
/// - `web <dir>`: compiles baseline and optimized with `js -O4` and `wasm -O2`,
///   serves `<dir>` on port 8778, and collects browser results via POST
///   `/results`.
/// - `native <dir>`: generates a Flutter release benchmark app for macOS, iOS,
///   and Android.
library;

import 'dart:convert';
import 'dart:io';

final String _dart = Platform.resolvedExecutable;
final String _package = Directory.current.path;

Future<void> main(List<String> args) async {
  if (args.length != 2) {
    stderr.writeln('Usage: run_bench.dart cli|web|native <dir>');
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
  void save(String target, String output) {
    File('${dir.path}/$target.jsonl').writeAsStringSync(output);
    print('$target: ${const LineSplitter().convert(output).length} cases');
  }

  save('node', await _run('node', ['tool/bench/axis_bench.mjs']));
  for (final (name, source) in const [
    ('base', 'baseline_bench.dart'),
    ('opt', 'axis_bench.dart'),
  ]) {
    final exe = '${build.path}/$name.exe';
    await _run(_dart, ['compile', 'exe', '-o', exe, 'tool/bench/$source']);
    save('aot-$name', await _run(exe, const []));
    await _compile(build, name, source);
    final jsRunner = File('${build.path}/run_$name.cjs')
      ..writeAsStringSync(
        'globalThis.self = globalThis;\n'
        'globalThis.window = globalThis;\n'
        'require(${_js('${build.path}/$name.js')});\n',
      );
    save('js-$name', await _run('node', [jsRunner.path]));
    final wasmRunner = File('${build.path}/run_$name.mjs')
      ..writeAsStringSync(
        'import * as m from ${_js('${build.path}/$name.mjs')};\n'
        'import {readFileSync} from "node:fs";\n'
        'const bytes = readFileSync(${_js('${build.path}/$name.wasm')});\n'
        'const app = await (await m.compile(bytes)).instantiate({});\n'
        'app.invokeMain();\n',
      );
    save('wasm-$name', await _run('node', [wasmRunner.path]));
  }
}

const String _page = '''
<!doctype html><meta charset="utf-8">
<meta name="viewport" content="width=device-width">
<pre id="status">Running the d3-axis benchmarks…</pre>
<script type="module">
const params = new URLSearchParams(location.search);
const label = params.get('label') || 'browser';
const modes = ['js-base', 'js-opt', 'wasm-base', 'wasm-opt'];
const mode = params.get('mode') || modes[0];
const single = params.get('single') === '1';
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
  if (!single) {
    const next = modes[modes.indexOf(mode) + 1];
    if (next) location.href = '?label=' + label + '&mode=' + next;
    else status.textContent = label + ' ALL_DONE';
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
  await _compile(dir, 'opt', 'axis_bench.dart');
  File('${dir.path}/index.html').writeAsStringSync(_page);
  final server = await HttpServer.bind(InternetAddress.anyIPv4, 8778);
  print('Serving ${dir.path} on port 8778');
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
// Original code, not ported from d3-axis: native release benchmark harness.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart' hide Axis;

import 'axis_bench.dart' as optimized;
import 'baseline_bench.dart' as baseline;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    const Directionality(
      textDirection: TextDirection.ltr,
      child: Center(child: Text('d3-axis release benchmark')),
    ),
  );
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
    File('${Directory.systemTemp.path}/axis_results.jsonl')
        .writeAsStringSync('$text\n', mode: FileMode.append);
    final client = HttpClient();
    try {
      const host = String.fromEnvironment('BENCH_HOST', defaultValue: '127.0.0.1');
      final request = await client.postUrl(
        Uri.parse('http://$host:8778/results'),
      );
      request.write(text);
      await (await request.close()).drain<void>();
    } on Object catch (error) {
      print('UPLOAD_ERROR $error');
    }
    client.close();
  }
  print('AXIS_NATIVE_DONE');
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
    '--project-name=axis_bench',
    dir.path,
  ]);
  final pubspec = File('${dir.path}/pubspec.yaml');
  pubspec.writeAsStringSync(
    pubspec.readAsStringSync().replaceFirst(
      'dependencies:',
      'dependencies:\n'
          '  flutter_d3_axis_port:\n'
          '    path: $_package\n'
          '  flutter_d3_path_port: ^0.1.2\n'
          '  flutter_d3_scale_port: ^0.1.0',
    ),
  );
  final lib = '${dir.path}/lib';
  File('$_package/test/port/baseline_axis.dart')
      .copySync('$lib/baseline_axis.dart');
  File('$_package/tool/bench/bench_runner.dart')
      .copySync('$lib/bench_runner.dart');
  File('$lib/baseline_bench.dart').writeAsStringSync(
    File('$_package/tool/bench/baseline_bench.dart')
        .readAsStringSync()
        .replaceFirst(
          '../../test/port/baseline_axis.dart',
          'baseline_axis.dart',
        ),
  );
  File('$_package/tool/bench/axis_bench.dart').copySync('$lib/axis_bench.dart');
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
