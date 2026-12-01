"""Collect measured drag benchmark results and write the performance tables."""
from pathlib import Path
import json
import sys

home = Path(__file__).resolve().parents[2]
cli, web = map(Path, sys.argv[1:3])
data = {}
for path in cli.glob('*.jsonl'):
    data[path.stem] = {'lines': [json.loads(line) for line in path.read_text().splitlines()]}
for path in web.glob('*.json'):
    value = json.loads(path.read_text())
    if 'lines' in value:
        data[path.stem] = value
for value in data.values():
    assert len(value['lines']) == 7, value
    assert all(row['ns'] > 0 and row['sink'] == 1 for row in value['lines'])

(home / 'doc/benchmark_results.json').write_text(json.dumps(data, indent=2) + '\n')
targets = [
    ('macOS CLI AOT', 'aot-base', 'aot-opt', 'node'),
    ('dart2js in Node', 'js-base', 'js-opt', 'node'),
    ('dart2wasm in Node', 'wasm-base', 'wasm-opt', 'node'),
]
for target in ['macos', 'ios', 'android']:
    targets.append((f'{target} Flutter release', f'{target}-native-base', f'{target}-native-opt', 'node'))
for target in ['chrome-desktop', 'firefox-desktop', 'safari-desktop', 'chrome-android', 'firefox-android']:
    for mode in ['js', 'wasm']:
        targets.append((f'{target} {mode}', f'{target}-{mode}-base', f'{target}-{mode}-opt', f'{target}-upstream'))

def rows(key):
    return {row['case']: row['ns'] for row in data[key]['lines']}

summary = [
    '| Target | 1 pointer, 1 listener | 2 pointers, 1 listener | Full lifecycle |',
    '|---|---:|---:|---:|',
]
node = rows('node')
summary.append('| Node.js upstream | ' + ' | '.join(
    f'{node[k]:.2f}' for k in ['move.1.listeners.1', 'move.2.listeners.1', 'lifecycle']
) + ' |')
for title, base, opt, upstream in targets:
    if base not in data or opt not in data:
        summary.append(f'| {title} | unavailable | unavailable | unavailable |')
        continue
    b, o = rows(base), rows(opt)
    values = [f'{b[k]:.2f} → {o[k]:.2f}' for k in ['move.1.listeners.1', 'move.2.listeners.1', 'lifecycle']]
    summary.append('| ' + title + ' | ' + ' | '.join(values) + ' |')

text = '''# d3-drag performance

Measured on 2026-12-01. Units are **nanoseconds per operation**, lower is better.
Each workload warms for 150 ms, calibrates batches to approximately 16 ms, then
reports the median of nine measured batches. A checksum consumes every event.
The recorded min/max values expose timing variability; these are workstation
measurements, not guarantees of performance on every device.

The baseline is the first native Dart implementation, frozen before optimization
in `test/port/baseline/`. Its initial AOT measurement is retained separately in
`baseline_first.jsonl`. The optimized implementation adds a dedicated first
pointer slot and scalar coordinate updates. Both versions use the same typed
dispatch package and immutable event snapshots. The single-pointer path avoids
map insertion/removal; extra pointers retain map lookup. No square root is used
for move threshold checks in either implementation, matching upstream.

The upstream column runs **unchanged pinned d3-drag 3.0.0 source**, with pinned
d3-dispatch and d3-selection. A minimal event host supplies native DOM contracts
for the upstream listener wiring. Therefore upstream timing includes the host
event adapter, while Dart invokes the native public pointer methods. This is a
comparison of usable entry points, not an isolated arithmetic comparison.
The move workload measures 1,024 moves per call over already-active pointers;
the lifecycle workload measures down/move/up plus dispatcher copying.

## Environment and interpretation

- Apple M3 Max, macOS 27.0.1, Flutter 3.50.0-0.4.pre, Dart 3.14.0-315.3.beta.
- Node.js 24.22.1; dart2js `-O4`, dart2wasm `-O2`, CLI AOT `dart compile exe`.
- Flutter native applications use `--release` on macOS, Pixel 8a (Android 17),
  and the connected iPhone (iOS 27.3).
- Desktop Chrome, Firefox and Safari; Chrome and Firefox on the Pixel.
  Exact runtime strings are retained below and in the raw JSON.
- Desktop Firefox uses a fresh headless profile to avoid background-tab timer
  throttling from other browser tests. Earlier shared-load measurements remain
  in `benchmark_results_shared_load.json`; zero-duration batches are rejected.
- Results include regressions. The first-pointer specialization benefits the
  common single-pointer lifecycle; its extra branch can cost more for many
  simultaneous pointers. No universal speedup or allocation-free event delivery
  is claimed. Immutable events allocate; internal default-mapper move state uses
  only scalar fields. Custom container callbacks can allocate their own records.
- Desktop runs occurred on a shared development workstation with other builds
  active. Small differences and wide min/max ranges should not be overinterpreted.

## Summary: baseline → optimized

'''
text += '\n'.join(summary) + '\n\n## Full results\n'
for title, base, opt, upstream in targets:
    text += f'\n### {title}\n\n'
    if base not in data or opt not in data:
        text += 'No measurement available; no value is inferred.\n'
        continue
    b, o, u = rows(base), rows(opt), rows(upstream)
    text += '| Case | Upstream | Baseline | Optimized | Baseline / optimized |\n|---|---:|---:|---:|---:|\n'
    for case in b:
        text += f'| `{case}` | {u[case]:.2f} | {b[case]:.2f} | {o[case]:.2f} | {b[case]/o[case]:.2f}× |\n'

text += '\n## Reproduction\n\nRun from the package directory with the pinned SDK:\n\n```text\ndart run tool/bench/run_bench.dart cli /tmp/drag-cli\ndart run tool/bench/run_bench.dart web /tmp/drag-web\ndart run tool/bench/run_bench.dart native /tmp/drag-native\ndart run tool/bench/run_bench.dart demo /tmp/drag-profile\npython3 tool/bench/report.py /tmp/drag-cli /tmp/drag-web\n```\n\nThe web driver serves port 18797. Open `/?label=<browser>` to run both Dart\ncompilers and upstream; results POST to the local server. For Android, use\n`adb reverse tcp:18797 tcp:18797`. Build the generated native app with Flutter\n`--release`; its JSON records print to the console and are also uploaded when\nthe host is reachable. On iOS, configure a development signing identifier and\nuse `--dart-define=BENCH_HOST=<host-address>` or collect console output. No\nJavaScript dependencies are downloaded: the loader resolves the pinned sources.\n\n## Demo isolation and frame timings\n\n`apps/d3_demo/test/drag_page_test.dart` drives two simultaneous pointers through\n60 move events at 8,333 µs pump intervals and asserts **zero page, slider or toggle\nrebuilds**. The canvas is a `RepaintBoundary` with `CustomPainter(repaint: scene)`.\nPositions and the bounded vector history use `Float64List`; paint reuses all\nPaint, Path and TextPainter objects without temporary lists or styles. The static\ngrid path is constructed once, outside paint(). A narrow\nValueListenableBuilder updates the readout. The test verifies rebuild isolation,\nnot hardware frame deadlines. `main_drag_profile.dart` separately measures\n600 frames after a 120-frame warmup with two moving pointers.\n'
profile = home / 'doc/demo_frame_timings.json'
if profile.exists():
    timing = json.loads(profile.read_text())
    text += f'\nMeasured macOS profile run: {timing["frames"]} recorded frames.\n\n| Phase | p50 (µs) | p95 (µs) | max (µs) | >8,333 µs | >16,667 µs |\n|---|---:|---:|---:|---:|---:|\n'
    for key in ['build', 'raster']:
        t = timing[key]
        text += f'| {key} | {t["p50_us"]} | {t["p95_us"]} | {t["max_us"]} | {t["over_8333_us"]} | {t["over_16667_us"]} |\n'
    text += '\nFrame timings describe this run only; they do not prove zero jank on every\nhardware/display combination. Build and raster phases are separately pipelined.\n'
text += '\n## Runtime identification\n\n'
seen = set()
for key, value in data.items():
    agent = value.get('userAgent')
    if agent and agent not in seen:
        seen.add(agent)
        text += f'- **{value.get("label", key)}:** `{agent}`\n'
text += '\nRaw measurements: [benchmark_results.json](benchmark_results.json).\n'
(home / 'doc/performance.md').write_text(text)
readme = home / 'README.md'
s = readme.read_text()
start = s.index('## Performance')
end = s.index('## Validation', start)
s = s[:start] + '''## Performance

Measured ns/op, **baseline → optimized** (lower is better):

''' + '\n'.join(summary) + '''

Full upstream comparisons, methodology, regressions and exact runtime versions:
[doc/performance.md](doc/performance.md). Desktop timings came from a shared
workstation; small differences are noise-sensitive. The first-pointer slot
avoids map churn, and default-mapper updates use scalar doubles. Immutable
event snapshots still allocate.

''' + s[end:]
readme.write_text(s)
