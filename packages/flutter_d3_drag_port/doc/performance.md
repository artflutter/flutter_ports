# d3-drag performance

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

| Target | 1 pointer, 1 listener | 2 pointers, 1 listener | Full lifecycle |
|---|---:|---:|---:|
| Node.js upstream | 5553.59 | 3463.40 | 12173.50 |
| macOS CLI AOT | 81.31 → 69.65 | 84.89 → 57.13 | 595.65 → 500.35 |
| dart2js in Node | 42.45 → 44.40 | 95.56 → 30.76 | 554.59 → 368.60 |
| dart2wasm in Node | 119.25 → 62.45 | 83.78 → 103.17 | 706.96 → 493.99 |
| macos Flutter release | 48.57 → 35.88 | 52.63 → 46.83 | 387.64 → 329.07 |
| ios Flutter release | 23.03 → 22.86 | 24.25 → 25.16 | 203.27 → 186.65 |
| android Flutter release | 66.37 → 54.68 | 61.62 → 58.69 | 411.88 → 368.05 |
| chrome-desktop js | 24.50 → 23.09 | 25.72 → 29.19 | 428.67 → 391.79 |
| chrome-desktop wasm | 63.14 → 47.78 | 60.75 → 51.70 | 341.65 → 265.07 |
| firefox-desktop js | 121.46 → 71.36 | 72.13 → 74.07 | 928.22 → 1859.00 |
| firefox-desktop wasm | 131.46 → 244.14 | 170.33 → 146.07 | 1155.37 → 879.55 |
| safari-desktop js | 30.93 → 20.52 | 30.46 → 22.19 | 486.11 → 434.03 |
| safari-desktop wasm | 56.41 → 55.21 | 61.04 → 63.41 | 394.57 → 337.58 |
| chrome-android js | 51.85 → 51.22 | 51.78 → 57.28 | 792.41 → 743.01 |
| chrome-android wasm | 71.21 → 66.84 | 71.28 → 77.10 | 435.89 → 367.30 |
| firefox-android js | 97.66 → 83.71 | 95.86 → 94.13 | 1183.71 → 1126.13 |
| firefox-android wasm | 130.21 → 110.26 | 129.13 → 121.12 | 834.92 → 723.38 |

## Full results

### macOS CLI AOT

| Case | Upstream | Baseline | Optimized | Baseline / optimized |
|---|---:|---:|---:|---:|
| `move.1.listeners.1` | 5553.59 | 81.31 | 69.65 | 1.17× |
| `move.1.listeners.8` | 2375.26 | 168.95 | 204.68 | 0.83× |
| `move.2.listeners.1` | 3463.40 | 84.89 | 57.13 | 1.49× |
| `move.2.listeners.8` | 5071.90 | 125.62 | 246.54 | 0.51× |
| `move.10.listeners.1` | 4464.60 | 109.19 | 96.79 | 1.13× |
| `move.10.listeners.8` | 3427.86 | 283.26 | 151.52 | 1.87× |
| `lifecycle` | 12173.50 | 595.65 | 500.35 | 1.19× |

### dart2js in Node

| Case | Upstream | Baseline | Optimized | Baseline / optimized |
|---|---:|---:|---:|---:|
| `move.1.listeners.1` | 5553.59 | 42.45 | 44.40 | 0.96× |
| `move.1.listeners.8` | 2375.26 | 56.92 | 50.45 | 1.13× |
| `move.2.listeners.1` | 3463.40 | 95.56 | 30.76 | 3.11× |
| `move.2.listeners.8` | 5071.90 | 72.79 | 47.16 | 1.54× |
| `move.10.listeners.1` | 4464.60 | 42.27 | 30.79 | 1.37× |
| `move.10.listeners.8` | 3427.86 | 89.47 | 48.83 | 1.83× |
| `lifecycle` | 12173.50 | 554.59 | 368.60 | 1.50× |

### dart2wasm in Node

| Case | Upstream | Baseline | Optimized | Baseline / optimized |
|---|---:|---:|---:|---:|
| `move.1.listeners.1` | 5553.59 | 119.25 | 62.45 | 1.91× |
| `move.1.listeners.8` | 2375.26 | 429.57 | 285.00 | 1.51× |
| `move.2.listeners.1` | 3463.40 | 83.78 | 103.17 | 0.81× |
| `move.2.listeners.8` | 5071.90 | 448.20 | 603.50 | 0.74× |
| `move.10.listeners.1` | 4464.60 | 87.07 | 135.96 | 0.64× |
| `move.10.listeners.8` | 3427.86 | 323.78 | 492.61 | 0.66× |
| `lifecycle` | 12173.50 | 706.96 | 493.99 | 1.43× |

### macos Flutter release

| Case | Upstream | Baseline | Optimized | Baseline / optimized |
|---|---:|---:|---:|---:|
| `move.1.listeners.1` | 5553.59 | 48.57 | 35.88 | 1.35× |
| `move.1.listeners.8` | 2375.26 | 122.94 | 115.43 | 1.07× |
| `move.2.listeners.1` | 3463.40 | 52.63 | 46.83 | 1.12× |
| `move.2.listeners.8` | 5071.90 | 132.91 | 124.55 | 1.07× |
| `move.10.listeners.1` | 4464.60 | 55.70 | 50.86 | 1.10× |
| `move.10.listeners.8` | 3427.86 | 137.40 | 136.84 | 1.00× |
| `lifecycle` | 12173.50 | 387.64 | 329.07 | 1.18× |

### ios Flutter release

| Case | Upstream | Baseline | Optimized | Baseline / optimized |
|---|---:|---:|---:|---:|
| `move.1.listeners.1` | 5553.59 | 23.03 | 22.86 | 1.01× |
| `move.1.listeners.8` | 2375.26 | 55.65 | 59.84 | 0.93× |
| `move.2.listeners.1` | 3463.40 | 24.25 | 25.16 | 0.96× |
| `move.2.listeners.8` | 5071.90 | 65.01 | 66.33 | 0.98× |
| `move.10.listeners.1` | 4464.60 | 26.03 | 28.21 | 0.92× |
| `move.10.listeners.8` | 3427.86 | 63.74 | 67.97 | 0.94× |
| `lifecycle` | 12173.50 | 203.27 | 186.65 | 1.09× |

### android Flutter release

| Case | Upstream | Baseline | Optimized | Baseline / optimized |
|---|---:|---:|---:|---:|
| `move.1.listeners.1` | 5553.59 | 66.37 | 54.68 | 1.21× |
| `move.1.listeners.8` | 2375.26 | 141.56 | 131.53 | 1.08× |
| `move.2.listeners.1` | 3463.40 | 61.62 | 58.69 | 1.05× |
| `move.2.listeners.8` | 5071.90 | 142.39 | 137.95 | 1.03× |
| `move.10.listeners.1` | 4464.60 | 62.69 | 63.15 | 0.99× |
| `move.10.listeners.8` | 3427.86 | 143.96 | 145.67 | 0.99× |
| `lifecycle` | 12173.50 | 411.88 | 368.05 | 1.12× |

### chrome-desktop js

| Case | Upstream | Baseline | Optimized | Baseline / optimized |
|---|---:|---:|---:|---:|
| `move.1.listeners.1` | 1420.45 | 24.50 | 23.09 | 1.06× |
| `move.1.listeners.8` | 1503.91 | 48.13 | 47.63 | 1.01× |
| `move.2.listeners.1` | 1456.71 | 25.72 | 29.19 | 0.88× |
| `move.2.listeners.8` | 1552.73 | 51.74 | 52.69 | 0.98× |
| `move.10.listeners.1` | 1342.77 | 31.15 | 34.49 | 0.90× |
| `move.10.listeners.8` | 1582.03 | 62.18 | 55.75 | 1.12× |
| `lifecycle` | 6015.63 | 428.67 | 391.79 | 1.09× |

### chrome-desktop wasm

| Case | Upstream | Baseline | Optimized | Baseline / optimized |
|---|---:|---:|---:|---:|
| `move.1.listeners.1` | 1420.45 | 63.14 | 47.78 | 1.32× |
| `move.1.listeners.8` | 1503.91 | 215.93 | 213.71 | 1.01× |
| `move.2.listeners.1` | 1456.71 | 60.75 | 51.70 | 1.17× |
| `move.2.listeners.8` | 1552.73 | 211.38 | 225.47 | 0.94× |
| `move.10.listeners.1` | 1342.77 | 63.03 | 58.59 | 1.08× |
| `move.10.listeners.8` | 1582.03 | 221.82 | 225.47 | 0.98× |
| `lifecycle` | 6015.63 | 341.65 | 265.07 | 1.29× |

### firefox-desktop js

| Case | Upstream | Baseline | Optimized | Baseline / optimized |
|---|---:|---:|---:|---:|
| `move.1.listeners.1` | 2441.41 | 121.46 | 71.36 | 1.70× |
| `move.1.listeners.8` | 2441.41 | 168.79 | 144.26 | 1.17× |
| `move.2.listeners.1` | 2278.65 | 72.13 | 74.07 | 0.97× |
| `move.2.listeners.8` | 3906.25 | 98.41 | 274.41 | 0.36× |
| `move.10.listeners.1` | 2441.41 | 82.24 | 87.45 | 0.94× |
| `move.10.listeners.8` | 2929.69 | 145.16 | 135.87 | 1.07× |
| `lifecycle` | 15625.00 | 928.22 | 1859.00 | 0.50× |

### firefox-desktop wasm

| Case | Upstream | Baseline | Optimized | Baseline / optimized |
|---|---:|---:|---:|---:|
| `move.1.listeners.1` | 2441.41 | 131.46 | 244.14 | 0.54× |
| `move.1.listeners.8` | 2441.41 | 1159.67 | 458.69 | 2.53× |
| `move.2.listeners.1` | 2278.65 | 170.33 | 146.07 | 1.17× |
| `move.2.listeners.8` | 3906.25 | 558.04 | 714.98 | 0.78× |
| `move.10.listeners.1` | 2441.41 | 165.15 | 153.19 | 1.08× |
| `move.10.listeners.8` | 2929.69 | 402.11 | 488.28 | 0.82× |
| `lifecycle` | 15625.00 | 1155.37 | 879.55 | 1.31× |

### safari-desktop js

| Case | Upstream | Baseline | Optimized | Baseline / optimized |
|---|---:|---:|---:|---:|
| `move.1.listeners.1` | 651.04 | 30.93 | 20.52 | 1.51× |
| `move.1.listeners.8` | 919.12 | 80.54 | 33.99 | 2.37× |
| `move.2.listeners.1` | 710.23 | 30.46 | 22.19 | 1.37× |
| `move.2.listeners.8` | 861.67 | 78.33 | 49.60 | 1.58× |
| `move.10.listeners.1` | 710.23 | 29.99 | 24.45 | 1.23× |
| `move.10.listeners.8` | 915.53 | 77.35 | 50.57 | 1.53× |
| `lifecycle` | 3551.14 | 486.11 | 434.03 | 1.12× |

### safari-desktop wasm

| Case | Upstream | Baseline | Optimized | Baseline / optimized |
|---|---:|---:|---:|---:|
| `move.1.listeners.1` | 651.04 | 56.41 | 55.21 | 1.02× |
| `move.1.listeners.8` | 919.12 | 212.30 | 240.38 | 0.88× |
| `move.2.listeners.1` | 710.23 | 61.04 | 63.41 | 0.96× |
| `move.2.listeners.8` | 861.67 | 226.45 | 235.72 | 0.96× |
| `move.10.listeners.1` | 710.23 | 57.22 | 72.52 | 0.79× |
| `move.10.listeners.8` | 915.53 | 221.95 | 260.42 | 0.85× |
| `lifecycle` | 3551.14 | 394.57 | 337.58 | 1.17× |

### chrome-android js

| Case | Upstream | Baseline | Optimized | Baseline / optimized |
|---|---:|---:|---:|---:|
| `move.1.listeners.1` | 1839.19 | 51.85 | 51.22 | 1.01× |
| `move.1.listeners.8` | 1989.75 | 79.15 | 80.59 | 0.98× |
| `move.2.listeners.1` | 1904.30 | 51.78 | 57.28 | 0.90× |
| `move.2.listeners.8` | 2087.40 | 80.04 | 84.71 | 0.94× |
| `move.10.listeners.1` | 1928.71 | 52.64 | 60.84 | 0.87× |
| `move.10.listeners.8` | 2062.99 | 80.27 | 88.63 | 0.91× |
| `lifecycle` | 9700.52 | 792.41 | 743.01 | 1.07× |

### chrome-android wasm

| Case | Upstream | Baseline | Optimized | Baseline / optimized |
|---|---:|---:|---:|---:|
| `move.1.listeners.1` | 1839.19 | 71.21 | 66.84 | 1.07× |
| `move.1.listeners.8` | 1989.75 | 254.56 | 302.73 | 0.84× |
| `move.2.listeners.1` | 1904.30 | 71.28 | 77.10 | 0.92× |
| `move.2.listeners.8` | 2087.40 | 264.33 | 321.43 | 0.82× |
| `move.10.listeners.1` | 1928.71 | 73.60 | 83.09 | 0.89× |
| `move.10.listeners.8` | 2062.99 | 258.21 | 336.60 | 0.77× |
| `lifecycle` | 9700.52 | 435.89 | 367.30 | 1.19× |

### firefox-android js

| Case | Upstream | Baseline | Optimized | Baseline / optimized |
|---|---:|---:|---:|---:|
| `move.1.listeners.1` | 2539.06 | 97.66 | 83.71 | 1.17× |
| `move.1.listeners.8` | 2604.17 | 154.70 | 146.03 | 1.06× |
| `move.2.listeners.1` | 2604.17 | 95.86 | 94.13 | 1.02× |
| `move.2.listeners.8` | 2604.17 | 154.70 | 153.19 | 1.01× |
| `move.10.listeners.1` | 2604.17 | 95.86 | 95.86 | 1.00× |
| `move.10.listeners.8` | 2766.93 | 156.25 | 161.08 | 0.97× |
| `lifecycle` | 12500.00 | 1183.71 | 1126.13 | 1.05× |

### firefox-android wasm

| Case | Upstream | Baseline | Optimized | Baseline / optimized |
|---|---:|---:|---:|---:|
| `move.1.listeners.1` | 2539.06 | 130.21 | 110.26 | 1.18× |
| `move.1.listeners.8` | 2604.17 | 473.48 | 459.56 | 1.03× |
| `move.2.listeners.1` | 2604.17 | 129.13 | 121.12 | 1.07× |
| `move.2.listeners.8` | 2604.17 | 457.76 | 488.28 | 0.94× |
| `move.10.listeners.1` | 2604.17 | 131.30 | 132.42 | 0.99× |
| `move.10.listeners.8` | 2766.93 | 488.28 | 488.28 | 1.00× |
| `lifecycle` | 12500.00 | 834.92 | 723.38 | 1.15× |

## Reproduction

Run from the package directory with the pinned SDK:

```text
dart run tool/bench/run_bench.dart cli /tmp/drag-cli
dart run tool/bench/run_bench.dart web /tmp/drag-web
dart run tool/bench/run_bench.dart native /tmp/drag-native
dart run tool/bench/run_bench.dart demo /tmp/drag-profile
python3 tool/bench/report.py /tmp/drag-cli /tmp/drag-web
```

The web driver serves port 18797. Open `/?label=<browser>` to run both Dart
compilers and upstream; results POST to the local server. For Android, use
`adb reverse tcp:18797 tcp:18797`. Build the generated native app with Flutter
`--release`; its JSON records print to the console and are also uploaded when
the host is reachable. On iOS, configure a development signing identifier and
use `--dart-define=BENCH_HOST=<host-address>` or collect console output. No
JavaScript dependencies are downloaded: the loader resolves the pinned sources.

## Demo isolation and frame timings

`apps/d3_demo/test/drag_page_test.dart` drives two simultaneous pointers through
60 move events at 8,333 µs pump intervals and asserts **zero page, slider or toggle
rebuilds**. The canvas is a `RepaintBoundary` with `CustomPainter(repaint: scene)`.
Positions and the bounded vector history use `Float64List`; paint reuses all
Paint, Path and TextPainter objects without temporary lists or styles. The static
grid path is constructed once, outside paint(). A narrow
ValueListenableBuilder updates the readout. The test verifies rebuild isolation,
not hardware frame deadlines. `main_drag_profile.dart` separately measures
600 frames after a 120-frame warmup with two moving pointers.

Measured macOS profile run: 603 recorded frames.

| Phase | p50 (µs) | p95 (µs) | max (µs) | >8,333 µs | >16,667 µs |
|---|---:|---:|---:|---:|---:|
| build | 537 | 1085 | 5235 | 0 | 0 |
| raster | 466 | 529 | 9684 | 1 | 0 |

Frame timings describe this run only; they do not prove zero jank on every
hardware/display combination. Build and raster phases are separately pipelined.

## Runtime identification

- **chrome-desktop:** `Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36`
- **chrome-android:** `Mozilla/5.0 (Linux; Android 10; K) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Mobile Safari/537.36`
- **firefox-desktop:** `Mozilla/5.0 (Macintosh; Intel Mac OS X 10.15; rv:161.0) Gecko/20100101 Firefox/161.0`
- **ios:** `3.14.0-315.3.beta (beta) (Thu Oct 22 14:42:43 2026 -0700) on "ios_arm64"`
- **firefox-android:** `Mozilla/5.0 (Android 17; Mobile; rv:160.0) Gecko/160.0 Firefox/160.0`
- **android:** `3.14.0-315.3.beta (beta) (Thu Oct 22 14:42:43 2026 -0700) on "android_arm64"`
- **safari-desktop:** `Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.0.1 Safari/605.1.15`
- **macos:** `3.14.0-315.3.beta (beta) (Thu Oct 22 14:42:43 2026 -0700) on "macos_arm64"`

Raw measurements: [benchmark_results.json](benchmark_results.json).
