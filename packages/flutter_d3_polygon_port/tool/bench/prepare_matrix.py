# Reproducible browser and native release benchmark preparation.
from pathlib import Path
import subprocess
import argparse, shutil
parser = argparse.ArgumentParser()
parser.add_argument('output', type=Path)
parser.add_argument('native_app', type=Path)
parser.add_argument('--flutter', default=shutil.which('flutter'))
parser.add_argument('--ios-bundle-id', help='Reuse an existing development benchmark identity when App ID quota is exhausted')
args = parser.parse_args()
if not args.flutter: parser.error('Flutter must be on PATH or supplied with --flutter')
r = Path(__file__).resolve().parents[4]
p = r / 'packages/flutter_d3_polygon_port'
out = args.output.resolve(); out.mkdir(parents=True, exist_ok=True)
flutter = Path(args.flutter).resolve()
dart = str(flutter.parent / 'cache/dart-sdk/bin/dart')
for mode, source in [('base', 'baseline_bench.dart'), ('opt', 'polygon_bench.dart')]:
    for target, ext, opt in [('js', 'js', '-O4'), ('wasm', 'wasm', '-O2')]:
        subprocess.run([dart, 'compile', target, opt, str(p / 'tool/bench' / source), '-o', str(out / f'{mode}.{ext}')], check=True)
out.joinpath('index.html').write_text('''<!doctype html><meta charset="utf-8"><meta name="viewport" content="width=device-width"><pre id="status">Running polygon benchmarks…</pre>
<script type="module">
const params = new URLSearchParams(location.search), label = params.get('label') || 'browser';
const modes = ['js-base','js-opt','wasm-base','wasm-opt'];
const mode = params.get('mode') || modes[0]; const [target, version] = mode.split('-');
const lines = []; const original = console.log;
console.log = (...args) => { original(...args); if (String(args[0]).startsWith('{"case":')) lines.push(JSON.parse(args[0])); };
try {
  if (target === 'js') { await new Promise((ok, fail) => { const s = document.createElement('script'); s.src = version + '.js'; s.onload = ok; s.onerror = fail; document.body.append(s); }); }
  else { const m = await import('./' + version + '.mjs'); const app = await (await m.compileStreaming(fetch(version + '.wasm'))).instantiate({}); app.invokeMain(); }
  await fetch('/results', {method:'POST', body:JSON.stringify({label, mode, userAgent:navigator.userAgent, lines})});
  document.querySelector('#status').textContent = JSON.stringify({label, mode, lines},null,2);
  const next = modes[modes.indexOf(mode)+1];
  if (next) location.href = '?label=' + label + '&mode=' + next;
} catch (error) { document.querySelector('#status').textContent = String(error); await fetch('/results', {method:'POST', body:JSON.stringify({label,mode,error:String(error)})}); }
</script>''')
a = args.native_app.resolve()
if a.exists(): raise SystemExit('Choose a new native_app directory to avoid overwriting a harness.')
subprocess.run([str(flutter), 'create', '--platforms=macos,ios,android', '--project-name=polygon_bench', '--org=dev.artflutter', str(a)], check=True)
f = a / 'pubspec.yaml'
s = f.read_text().replace('material_ui: ^1.1.0', 'material_ui: 1.10.0').replace('dependencies:', 'dependencies:\n  flutter_d3_polygon_port:\n    path: '+str(p), 1)
f.write_text(s)
for name in ['baseline.dart', 'baseline_bench.dart', 'polygon_bench.dart']:
    (a / 'lib' / name).write_text((p / ('test/port' if name == 'baseline.dart' else 'tool/bench') / name).read_text().replace('../../test/port/baseline.dart', 'baseline.dart'))
(a / 'lib/main.dart').write_text('''import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'baseline_bench.dart' as baseline;
import 'polygon_bench.dart' as optimized;
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MaterialApp(home: Scaffold(body: Center(child: Text('Polygon release benchmark')))));
  await Future<void>.delayed(const Duration(seconds: 2));
  final captured = <String>[];
  for (final base in [true, false]) {
    final lines = base ? baseline.runBenchmarks() : optimized.runBenchmarks();
    final text = jsonEncode({'label': Platform.operatingSystem, 'mode': base ? 'native-base' : 'native-opt', 'userAgent': Platform.version, 'lines': lines.map(jsonDecode).toList()});
    print(text);
    captured.add(text);
    File("${Directory.systemTemp.path}/polygon-results.json").writeAsStringSync("[${captured.join(',')}]");
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 2);
    try { final req = await client.postUrl(Uri.parse('http://${const String.fromEnvironment("BENCH_HOST", defaultValue: "127.0.0.1")}:8784/results')); req.write(text); await (await req.close()).drain<void>(); }
    catch(e) { print('UPLOAD_ERROR $e'); }
    client.close();
  }
  print('POLYGON_NATIVE_DONE');
}
''')
for path in ['macos/Runner/Release.entitlements','macos/Runner/DebugProfile.entitlements']:
    f=a/path; s=f.read_text().replace('</dict>', '<key>com.apple.security.network.client</key><true/>\n</dict>'); f.write_text(s)
f=a/'android/app/src/main/AndroidManifest.xml';s=f.read_text().replace('<application','<uses-permission android:name="android.permission.INTERNET"/>\n    <application android:usesCleartextTraffic="true"');f.write_text(s)
f=a/'ios/Runner/Info.plist';s=f.read_text().replace('</dict>','<key>NSAppTransportSecurity</key><dict><key>NSAllowsArbitraryLoads</key><true/></dict>\n</dict>');f.write_text(s)

print('Prepared browser builds in', out, 'and native harness in', a)
if args.ios_bundle_id:
    f = a / 'ios/Runner.xcodeproj/project.pbxproj'
    f.write_text(f.read_text().replace('dev.artflutter.polygonBench', args.ios_bundle_id))

(a / 'lib/main_profile.dart').write_text((p / 'tool/bench/profile_main.dart.template').read_text())
(a / 'lib/polygon_page.dart').write_text((r / 'apps/d3_demo/lib/pages/polygon_page.dart').read_text())
