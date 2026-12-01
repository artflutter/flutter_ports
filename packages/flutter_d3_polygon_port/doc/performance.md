# Polygon performance

## Method and environment

Measured on 2026-12-01 with Flutter 3.50.0-0.4.pre / Dart
3.14.0-315.3.beta. Desktop: Apple M3 Max, macOS 27.0.1. Mobile:
Pixel 8a, Android 17; connected Home_26+ iPhone, iOS 27.3. Browser versions
and user agents are retained in each raw JSON file in `doc/benchmarks/`.
Node.js v24.22.1 runs the pinned upstream d3-polygon 3.0.1 on the Mac.

Every operation receives the same deterministic 1,024-point list. There is one
warmup batch and seven measured batches, each 10,000 calls (1,000 for hull).
Tables show median microseconds per call, lower is better. The checksum keeps
results observable. All seven samples are retained in the raw JSON files.
Browser JS is dart2js -O4, Wasm is dart2wasm -O2. Native figures are Flutter
`--release` builds, including installation and execution on both physical phones.

The baseline is the frozen first straightforward port in `test/port/baseline.dart`.
Its AOT benchmark was run before optimizing (raw `polygon-baseline.jsonl` and
`polygon-optimized.jsonl`); the full platform matrix compares separately compiled
baseline and optimized entry points. Baseline already uses scalar ray casting and
sqrt because these are native Dart translations, so those rows do not represent
new algorithmic speedups. No timing is inferred from another platform.

These are shared development machines, not thermally controlled benchmark runners.
Small changes can be noise. The Node host reference is not a same-device comparison
for either phone. Browser timer quantization is visible in the raw samples.

## Hull summary

| Target | Baseline hull µs | Optimized hull µs | Speedup |
|---|---:|---:|---:|
| macOS release | 109.32 | 36.24 | 3.02× |
| iOS release | 79.28 | 27.07 | 2.93× |
| Android release | 187.25 | 47.33 | 3.96× |
| Chrome JS | 114.60 | 47.50 | 2.41× |
| Chrome Wasm | 152.70 | 39.20 | 3.90× |
| Firefox JS | 447.00 | 54.00 | 8.28× |
| Firefox Wasm | 316.00 | 58.00 | 5.45× |
| Safari JS | 219.00 | 34.00 | 6.44× |
| Safari Wasm | 195.00 | 55.00 | 3.55× |
| Android Chrome JS | 196.60 | 113.00 | 1.74× |
| Android Chrome Wasm | 248.80 | 57.60 | 4.32× |
| Android Firefox JS | 1050.00 | 78.00 | 13.46× |
| Android Firefox Wasm | 581.00 | 86.00 | 6.76× |

The packed stable merge sort and monotone chains improve hull performance on
every measured target. They allocate one coordinate buffer, two sort/index buffers
(one reused for the upper chain), one lower-chain buffer and the result list.
No flipped point list or boxed tuple sort is needed. The input is untouched.

## Full baseline versus optimized results

| Target | Operation | Baseline µs | Optimized µs | Baseline / optimized |
|---|---|---:|---:|---:|
| macOS release | area | 1.000 | 0.881 | 1.13× |
| macOS release | centroid | 1.031 | 1.130 | 0.91× |
| macOS release | contains | 1.403 | 1.408 | 1.00× |
| macOS release | length | 0.772 | 1.122 | 0.69× |
| macOS release | hull | 109.323 | 36.238 | 3.02× |
| iOS release | area | 0.989 | 0.706 | 1.40× |
| iOS release | centroid | 0.838 | 0.895 | 0.94× |
| iOS release | contains | 0.973 | 1.004 | 0.97× |
| iOS release | length | 0.647 | 0.909 | 0.71× |
| iOS release | hull | 79.280 | 27.073 | 2.93× |
| Android release | area | 2.041 | 1.838 | 1.11× |
| Android release | centroid | 2.114 | 2.086 | 1.01× |
| Android release | contains | 2.086 | 2.138 | 0.98× |
| Android release | length | 1.821 | 2.440 | 0.75× |
| Android release | hull | 187.253 | 47.325 | 3.96× |
| Chrome JS | area | 0.830 | 0.800 | 1.04× |
| Chrome JS | centroid | 1.000 | 0.900 | 1.11× |
| Chrome JS | contains | 2.550 | 2.540 | 1.00× |
| Chrome JS | length | 0.820 | 0.980 | 0.84× |
| Chrome JS | hull | 114.599 | 47.500 | 2.41× |
| Chrome Wasm | area | 0.930 | 0.910 | 1.02× |
| Chrome Wasm | centroid | 1.160 | 1.070 | 1.08× |
| Chrome Wasm | contains | 1.900 | 1.930 | 0.98× |
| Chrome Wasm | length | 1.020 | 1.330 | 0.77× |
| Chrome Wasm | hull | 152.700 | 39.200 | 3.90× |
| Firefox JS | area | 2.200 | 1.900 | 1.16× |
| Firefox JS | centroid | 3.200 | 2.900 | 1.10× |
| Firefox JS | contains | 2.700 | 2.700 | 1.00× |
| Firefox JS | length | 1.900 | 2.300 | 0.83× |
| Firefox JS | hull | 447.000 | 54.000 | 8.28× |
| Firefox Wasm | area | 1.700 | 1.300 | 1.31× |
| Firefox Wasm | centroid | 1.700 | 1.200 | 1.42× |
| Firefox Wasm | contains | 2.200 | 2.300 | 0.96× |
| Firefox Wasm | length | 1.300 | 1.600 | 0.81× |
| Firefox Wasm | hull | 316.000 | 58.000 | 5.45× |
| Safari JS | area | 1.900 | 1.800 | 1.06× |
| Safari JS | centroid | 3.100 | 3.000 | 1.03× |
| Safari JS | contains | 1.900 | 1.900 | 1.00× |
| Safari JS | length | 1.600 | 1.800 | 0.89× |
| Safari JS | hull | 219.000 | 34.000 | 6.44× |
| Safari Wasm | area | 1.100 | 1.000 | 1.10× |
| Safari Wasm | centroid | 1.100 | 1.000 | 1.10× |
| Safari Wasm | contains | 1.700 | 1.800 | 0.94× |
| Safari Wasm | length | 0.900 | 1.200 | 0.75× |
| Safari Wasm | hull | 195.000 | 55.000 | 3.55× |
| Android Chrome JS | area | 2.460 | 1.950 | 1.26× |
| Android Chrome JS | centroid | 2.830 | 2.810 | 1.01× |
| Android Chrome JS | contains | 8.000 | 8.030 | 1.00× |
| Android Chrome JS | length | 2.120 | 7.820 | 0.27× |
| Android Chrome JS | hull | 196.599 | 113.000 | 1.74× |
| Android Chrome Wasm | area | 1.360 | 1.330 | 1.02× |
| Android Chrome Wasm | centroid | 1.770 | 3.210 | 0.55× |
| Android Chrome Wasm | contains | 3.210 | 3.220 | 1.00× |
| Android Chrome Wasm | length | 1.830 | 2.330 | 0.79× |
| Android Chrome Wasm | hull | 248.801 | 57.600 | 4.32× |
| Android Firefox JS | area | 3.900 | 3.700 | 1.05× |
| Android Firefox JS | centroid | 6.100 | 6.000 | 1.02× |
| Android Firefox JS | contains | 4.600 | 4.600 | 1.00× |
| Android Firefox JS | length | 3.700 | 4.300 | 0.86× |
| Android Firefox JS | hull | 1050.000 | 78.000 | 13.46× |
| Android Firefox Wasm | area | 2.800 | 2.300 | 1.22× |
| Android Firefox Wasm | centroid | 2.900 | 2.600 | 1.12× |
| Android Firefox Wasm | contains | 3.300 | 3.500 | 0.94× |
| Android Firefox Wasm | length | 2.300 | 2.900 | 0.79× |
| Android Firefox Wasm | hull | 581.000 | 86.000 | 6.76× |

The area and centroid loops carry double coordinates and preserve arithmetic order.
Ray casting retains the short-circuit crossing check, so division is performed only
for edges that cross the ray. Perimeter uses a direct sqrt; its extra scaled
fallback preserves finite very large/small distances. That correctness safeguard
costs time compared with the baseline's unchecked sqrt. The table deliberately
retains regressions rather than claiming every kernel improved.

## Upstream Node.js reference

| Operation | Node µs | macOS optimized µs | Node / Dart |
|---|---:|---:|---:|
| area | 2.282 | 0.881 | 2.59× |
| centroid | 3.343 | 1.130 | 2.96× |
| contains | 2.800 | 1.408 | 1.99× |
| length | 7.852 | 1.122 | 7.00× |
| hull | 130.676 | 36.238 | 3.61× |

## Reproduce

Run `node packages/flutter_d3_polygon_port/tool/bench/polygon_bench.mjs` at the
repository root. Run the Dart baseline entry point before the optimized one;
`dart compile exe` produces the standalone AOT probe.

`python3 packages/flutter_d3_polygon_port/tool/bench/prepare_matrix.py /tmp/polygon-matrix /tmp/polygon-native --flutter /path/to/flutter`
compiles both browser variants and creates an isolated Flutter harness.
`python3 packages/flutter_d3_polygon_port/tool/bench/serve_matrix.py /tmp/polygon-matrix`
serves port 8784. Open `http://127.0.0.1:8784/?label=chrome` (or firefox/safari)
to run four builds in sequence. For Android, `adb reverse tcp:8784 tcp:8784`
forwards the same URL; use distinct labels for each browser.

Run `flutter run --release -d <device>` from the native harness for each target.
It prints JSON, writes `tmp/polygon-results.json` in its app data container and
posts results to the server. `BENCH_HOST` can point at the host on the local network.
If Apple's App ID quota is exhausted, `--ios-bundle-id` accepts an existing
development benchmark identity. Copy the results from that app container when
loopback forwarding is unavailable on iOS.

## Demo repaint and frame checks

The canvas is isolated in a RepaintBoundary. Hover runs containment and updates
the painter signal; all four geometry metrics and both paths remain cached.
Vertex edits recompute them once. Paint and Path objects are reused. The fill
uses the same even-odd rule as containment, including self-intersecting clouds.
A narrow ValueListenableBuilder updates the readout; presets and hull controls
have independent state. Highlight animation drives repaint notifications.

`apps/d3_demo/test/polygon_page_test.dart` sends 120 hover frames and 120 vertex
drag frames at 8,333 µs intervals. It verifies zero page/preset/toggle builds,
zero hover geometry recomputations, one computation per drag, retained path
objects, tap insertion, preset selection and hull toggling. This is a structural
regression test, not a measured frame-rate claim.

The generated native harness includes `main_profile.dart` and the real demo page.
Run `flutter run --profile -d macos -t lib/main_profile.dart` to capture a seeded
80-point cloud, vertex dragging followed by hover, after 60 warmup frames.

Measured 239 frames: build p95 555 µs, raster p95 502 µs; zero measured frames
exceeded 8 ms in either phase. Including startup and warmup, three of 303 frames
exceeded 8 ms. The display ran at 60 Hz (16.67 ms cadence); these measurements
show processing headroom for an 8.33 ms budget, not an observed 120 Hz display
run. Raw samples are in `doc/benchmarks/macos-frames.json`.
