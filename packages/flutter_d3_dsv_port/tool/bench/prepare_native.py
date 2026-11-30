"""Prepare an isolated Flutter benchmark app; execute commands without a shell."""
import argparse
from pathlib import Path
import subprocess

parser = argparse.ArgumentParser()
parser.add_argument('destination', type=Path)
parser.add_argument('--flutter', default='flutter')
args = parser.parse_args()
package = Path(__file__).resolve().parents[2]
destination = args.destination.resolve()
if destination.exists():
    raise SystemExit('Choose a new directory; existing apps are never overwritten.')
subprocess.run([args.flutter, 'create', '--platforms=macos,android,ios',
                '--org', 'dev.artflutter', '--project-name', 'dsv_release_bench',
                str(destination)], check=True)
(destination/'pubspec.yaml').write_text(f'''name: dsv_release_bench
publish_to: none
environment:
  sdk: ^3.13.0
dependencies:
  flutter:
    sdk: flutter
  flutter_d3_dsv_port:
    path: {package}
flutter:
  uses-material-design: true
''')
bench=(package/'tool/bench/d3_dsv_bench.dart').read_text()
(destination/'lib/bench.dart').write_text(bench.replace('../../test/port/baseline.dart','baseline.dart'))
(destination/'lib/baseline.dart').write_text((package/'test/port/baseline.dart').read_text())
(destination/'lib/main.dart').write_text((package/'tool/bench/native_main.dart.template').read_text())
for name in ['macos/Runner/Release.entitlements','macos/Runner/DebugProfile.entitlements']:
    path=destination/name
    path.write_text(path.read_text().replace('</dict>', '<key>com.apple.security.network.client</key><true/>\n</dict>'))
path=destination/'android/app/src/main/AndroidManifest.xml'
path.write_text(path.read_text().replace('<application','<uses-permission android:name="android.permission.INTERNET"/>\n<application android:usesCleartextTraffic="true"'))
path=destination/'ios/Runner/Info.plist'
path.write_text(path.read_text().replace('</dict>', '<key>NSAppTransportSecurity</key><dict><key>NSAllowsArbitraryLoads</key><true/></dict>\n</dict>'))
print(destination)
