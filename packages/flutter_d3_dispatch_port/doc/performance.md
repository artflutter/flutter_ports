# d3-dispatch performance

Measured on 2026-11-30. These are microbenchmarks of the same typed payload workload against
upstream d3-dispatch 3.0.1. Numbers are **nanoseconds per operation**, median of nine batches
of 200,000 operations after at least 200 ms warmup per case; lower is better. `call.8` and
`apply.8` deliver to eight listeners. Reads, replacement and copy use the same two-channel
bus. A checksum consumes callbacks and reads. Each target runs the baseline before the
optimized implementation. The first CLI baseline was measured before applying optimizations;
`test/port/baseline_dispatch.dart` preserves that implementation for all subsequent builds
and the faster-form twin tests.

## Environment and interpretation

- Apple M3 Max, macOS 27.0.1; Flutter 3.50.0-0.4.pre / Dart 3.14.0-315.3.beta.
- Node.js v24.22.1, V8 13.6.233.17-node.58, darwin-arm64, pinned upstream JavaScript.
- Native builds use Flutter `--release`; CLI uses `dart compile exe`.
- Browser builds use `dart compile js -O4` and `dart compile wasm -O2` (standalone Dart,
  without a Flutter rendering engine). Desktop Chrome and Firefox use isolated headless
  profiles; Safari and Android browsers use visible tabs.
- Pixel 8a runs Android 17. Browser user agents and native Dart versions are preserved in
  [raw results](benchmark_results.json), together with batch minima, maxima and checksums.
- The Node column is the **desktop** Node baseline, including in mobile tables. It is a
  reference workload, not a same-hardware comparison for mobile devices. Some desktop
  measurements overlapped builds/tests; inspect ranges and rerun on an idle host before
  using small differences to choose an implementation. No universal speed claim is made.

## Implementation

The fast single-type path scans code units and does a direct map lookup, without a RegExp,
split, substring, record or list allocation. General parsing uses exact ECMAScript whitespace
and validates every typename before reads or mutation. Listener arrays are compact and
ordinary replacement/removal edits them in place. During active removal a tombstone suppresses
the pending callback and a copied array becomes current. Appends reuse storage, with invocation
length captured in advance, preserving upstream nested mutation semantics. `call`/`apply`
allocate no internal objects. `copy` duplicates arrays and shares immutable listener records.

The active count and `try/finally` are necessary for exceptions and reentrancy. Invocation can
therefore be slower on some engines even when lookup and mutation improve substantially.
All regressions are retained in the tables. The frozen baseline is test/benchmark tooling;
it is never exported by the package library.

## Full results

### macOS CLI AOT

| Workload | Node desktop | Baseline | Optimized | Baseline / optimized |
|---|---:|---:|---:|---:|
| `call.8` | 67.24 | 59.42 | 55.79 | 1.07× |
| `apply.8` | 41.44 | 61.80 | 56.47 | 1.09× |
| `get.single` | 73.81 | 313.49 | 22.57 | 13.89× |
| `get.namespace` | 118.83 | 464.10 | 105.31 | 4.41× |
| `replace` | 215.00 | 642.50 | 109.14 | 5.89× |
| `copy` | 110.02 | 360.80 | 115.59 | 3.12× |

### macOS Flutter release

| Workload | Node desktop | Baseline | Optimized | Baseline / optimized |
|---|---:|---:|---:|---:|
| `call.8` | 67.24 | 61.72 | 53.72 | 1.15× |
| `apply.8` | 41.44 | 59.51 | 54.99 | 1.08× |
| `get.single` | 73.81 | 268.15 | 23.28 | 11.52× |
| `get.namespace` | 118.83 | 469.86 | 110.19 | 4.26× |
| `replace` | 215.00 | 653.16 | 112.79 | 5.79× |
| `copy` | 110.02 | 372.51 | 121.44 | 3.07× |

### iOS Flutter release

| Workload | Node desktop | Baseline | Optimized | Baseline / optimized |
|---|---:|---:|---:|---:|
| `call.8` | 67.24 | 43.38 | 39.43 | 1.10× |
| `apply.8` | 41.44 | 45.57 | 38.38 | 1.19× |
| `get.single` | 73.81 | 196.66 | 17.00 | 11.57× |
| `get.namespace` | 118.83 | 370.95 | 73.51 | 5.05× |
| `replace` | 215.00 | 511.08 | 77.61 | 6.59× |
| `copy` | 110.02 | 274.66 | 93.25 | 2.95× |

### Android Flutter release

| Workload | Node desktop | Baseline | Optimized | Baseline / optimized |
|---|---:|---:|---:|---:|
| `call.8` | 67.24 | 95.99 | 93.28 | 1.03× |
| `apply.8` | 41.44 | 98.19 | 102.84 | 0.95× |
| `get.single` | 73.81 | 345.69 | 42.45 | 8.14× |
| `get.namespace` | 118.83 | 562.62 | 167.41 | 3.36× |
| `replace` | 215.00 | 825.42 | 174.56 | 4.73× |
| `copy` | 110.02 | 519.33 | 197.56 | 2.63× |

### Chrome desktop (headless) js

| Workload | Node desktop | Baseline | Optimized | Baseline / optimized |
|---|---:|---:|---:|---:|
| `call.8` | 67.24 | 15.00 | 21.00 | 0.71× |
| `apply.8` | 41.44 | 12.00 | 22.50 | 0.53× |
| `get.single` | 73.81 | 53.00 | 14.00 | 3.79× |
| `get.namespace` | 118.83 | 89.50 | 87.50 | 1.02× |
| `replace` | 215.00 | 204.50 | 131.50 | 1.56× |
| `copy` | 110.02 | 218.50 | 168.50 | 1.30× |

### Chrome desktop (headless) wasm

| Workload | Node desktop | Baseline | Optimized | Baseline / optimized |
|---|---:|---:|---:|---:|
| `call.8` | 67.24 | 82.00 | 73.50 | 1.12× |
| `apply.8` | 41.44 | 82.00 | 72.00 | 1.14× |
| `get.single` | 73.81 | 250.50 | 43.51 | 5.76× |
| `get.namespace` | 118.83 | 313.50 | 202.50 | 1.55× |
| `replace` | 215.00 | 489.00 | 209.50 | 2.33× |
| `copy` | 110.02 | 318.50 | 107.50 | 2.96× |

### Firefox desktop (headless) js

| Workload | Node desktop | Baseline | Optimized | Baseline / optimized |
|---|---:|---:|---:|---:|
| `call.8` | 67.24 | 20.00 | 40.00 | 0.50× |
| `apply.8` | 41.44 | 20.00 | 40.00 | 0.50× |
| `get.single` | 73.81 | 80.00 | 25.00 | 3.20× |
| `get.namespace` | 118.83 | 110.00 | 135.00 | 0.81× |
| `replace` | 215.00 | 360.00 | 185.00 | 1.95× |
| `copy` | 110.02 | 335.00 | 275.00 | 1.22× |

### Firefox desktop (headless) wasm

| Workload | Node desktop | Baseline | Optimized | Baseline / optimized |
|---|---:|---:|---:|---:|
| `call.8` | 67.24 | 195.00 | 180.00 | 1.08× |
| `apply.8` | 41.44 | 195.00 | 185.00 | 1.05× |
| `get.single` | 73.81 | 405.00 | 80.00 | 5.06× |
| `get.namespace` | 118.83 | 535.00 | 380.00 | 1.41× |
| `replace` | 215.00 | 895.00 | 385.00 | 2.32× |
| `copy` | 110.02 | 565.00 | 220.00 | 2.57× |

### Safari desktop js

| Workload | Node desktop | Baseline | Optimized | Baseline / optimized |
|---|---:|---:|---:|---:|
| `call.8` | 67.24 | 10.00 | 20.00 | 0.50× |
| `apply.8` | 41.44 | 15.00 | 15.00 | 1.00× |
| `get.single` | 73.81 | 125.00 | 20.00 | 6.25× |
| `get.namespace` | 118.83 | 220.00 | 100.00 | 2.20× |
| `replace` | 215.00 | 320.00 | 135.00 | 2.37× |
| `copy` | 110.02 | 355.00 | 140.00 | 2.54× |

### Safari desktop wasm

| Workload | Node desktop | Baseline | Optimized | Baseline / optimized |
|---|---:|---:|---:|---:|
| `call.8` | 67.24 | 105.00 | 95.00 | 1.11× |
| `apply.8` | 41.44 | 100.00 | 95.00 | 1.05× |
| `get.single` | 73.81 | 315.00 | 65.00 | 4.85× |
| `get.namespace` | 118.83 | 400.00 | 320.00 | 1.25× |
| `replace` | 215.00 | 630.00 | 335.00 | 1.88× |
| `copy` | 110.02 | 415.00 | 155.00 | 2.68× |

### Chrome Android js

| Workload | Node desktop | Baseline | Optimized | Baseline / optimized |
|---|---:|---:|---:|---:|
| `call.8` | 67.24 | 498.00 | 46.00 | 10.83× |
| `apply.8` | 41.44 | 479.50 | 46.50 | 10.31× |
| `get.single` | 73.81 | 1570.50 | 37.99 | 41.33× |
| `get.namespace` | 118.83 | 296.00 | 199.00 | 1.49× |
| `replace` | 215.00 | 478.00 | 270.00 | 1.77× |
| `copy` | 110.02 | 468.00 | 386.50 | 1.21× |

### Chrome Android wasm

| Workload | Node desktop | Baseline | Optimized | Baseline / optimized |
|---|---:|---:|---:|---:|
| `call.8` | 67.24 | 145.50 | 134.50 | 1.08× |
| `apply.8` | 41.44 | 145.50 | 134.00 | 1.09× |
| `get.single` | 73.81 | 449.00 | 83.50 | 5.38× |
| `get.namespace` | 118.83 | 570.00 | 319.00 | 1.79× |
| `replace` | 215.00 | 898.00 | 352.50 | 2.55× |
| `copy` | 110.02 | 590.00 | 184.50 | 3.20× |

### Firefox Android js

| Workload | Node desktop | Baseline | Optimized | Baseline / optimized |
|---|---:|---:|---:|---:|
| `call.8` | 67.24 | 55.00 | 95.00 | 0.58× |
| `apply.8` | 41.44 | 55.00 | 90.00 | 0.61× |
| `get.single` | 73.81 | 175.00 | 65.00 | 2.69× |
| `get.namespace` | 118.83 | 230.00 | 245.00 | 0.94× |
| `replace` | 215.00 | 790.00 | 360.00 | 2.19× |
| `copy` | 110.02 | 765.00 | 610.00 | 1.25× |

### Firefox Android wasm

| Workload | Node desktop | Baseline | Optimized | Baseline / optimized |
|---|---:|---:|---:|---:|
| `call.8` | 67.24 | 350.00 | 330.00 | 1.06× |
| `apply.8` | 41.44 | 355.00 | 325.00 | 1.09× |
| `get.single` | 73.81 | 850.00 | 150.00 | 5.67× |
| `get.namespace` | 118.83 | 1130.00 | 690.00 | 1.64× |
| `replace` | 215.00 | 1765.00 | 730.00 | 2.42× |
| `copy` | 110.02 | 1125.00 | 410.00 | 2.74× |

## Demo rendering

Static controls never rebuild on an event. The canvas uses separate repaint boundaries for
cached labels/paths and moving pulses; only the pulse painter listens to animation frames.
The fixed-size readout has its own repaint boundary and a scoped `ValueListenableBuilder`,
sampled at 10 Hz. Its fixed dimensions prevent text changes from relaying out the page.
Paints, paths and text painters are retained; text measures only when labels change.
Coincident opaque pulses are deduplicated with reusable fixed-size storage.

The 128-slot history uses fixed arrays. Every event still dispatches and every callback is
counted; during a synchronous burst, writes for events that cannot survive the bounded ring
are omitted. A twin test verifies the retained event identities and listener order against
one-at-a-time dispatch. There are no per-event strings, full-list copies or unbounded growth.
Copy edits restore both the original subscriptions and visible names on leaving copy mode.

Widget tests verify zero static-control/page rebuilds during a 1,000-event burst, no static
canvas repaint invalidation from pulse frames, exact retained history, and coalesced readouts.
The full app test navigates to the Dispatch tab and fires a burst.

The release workload in `tool/bench/profile_main.dart.template` uses the real demo page and
the workspace's Material UI 1.10.0. It fires 1,000 events in each of 300 scheduled frames
(300,000 events, 600,000 deliveries). A 60-frame warmup is excluded using engine vsync
timestamps, because Flutter can report timings in batches after the warmup has ended.
Raw per-frame samples and startup-inclusive overrun counts are retained. Pixel 8a was
temporarily held at 120 Hz for the final run, then its prior minimum was restored.

| Metric | macOS release | Pixel 8a release |
|---|---:|---:|
| Captured frames | 239 | 239 |
| Build p95 | 0.379 ms | 4.413 ms |
| Build maximum | 1.055 ms | 11.475 ms |
| Raster p95 | 1.012 ms | 3.851 ms |
| Raster maximum | 2.535 ms | 4.590 ms |
| Total p95 | 1.434 ms | 9.409 ms |
| Total maximum | 2.816 ms | 17.281 ms |
| Build or raster over 8 ms | 0 | 1 |
| Startup-inclusive overruns | 1 | 4 |

The warmed macOS sample stays within the 8 ms budget. **The Pixel sample does not establish
zero frame drops:** it retains an over-budget build frame and its total p95 exceeds 8 ms.
The implementation removes per-event rebuilds, unbounded history and repeated static text
measurement, but a universal 120 fps/zero-drop guarantee is not supported by these measurements.
Earlier experiments (startup-inclusive, and with the harness's initially newer Material UI
1.12.0) remain in the raw JSON; they are not interchangeable with the final capture window.

## Reproduction

Run commands individually from the package directory, using the repository-pinned Flutter
and Dart on PATH. No shell script is required.

```text
dart compile exe tool/bench/baseline_bench.dart -o /tmp/dispatch-base
/tmp/dispatch-base
dart compile exe tool/bench/dispatch_bench.dart -o /tmp/dispatch-opt
/tmp/dispatch-opt
node tool/bench/dispatch_bench.mjs
python3 tool/bench/prepare_matrix.py /tmp/dispatch-web /tmp/dispatch-native
python3 tool/bench/serve_matrix.py /tmp/dispatch-web
```

Open `http://127.0.0.1:8773/?label=chrome` (use a distinct label for each browser).
The page runs JS baseline/optimized followed by Wasm baseline/optimized and writes JSON
through the local server. On Android, forward port 8773 with `adb reverse tcp:8773 tcp:8773`.
For native builds, run `flutter pub get` in the generated app and then `flutter run --release`
for each target. On iOS pass `--dart-define=BENCH_HOST=<host LAN address>` and use a provisioned
benchmark identifier. The app uploads both result sets to the server and prints them too.
For frame measurements, copy the template and `apps/d3_demo/lib/pages/dispatch_page.dart`
into that app's `lib/`, use the demo's `material_ui` dependency, and run the template as the
entrypoint in release mode. Keep the device awake and the benchmark in the foreground.
