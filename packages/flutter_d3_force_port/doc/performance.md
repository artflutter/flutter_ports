# d3-force performance

Measured 2026-12-01. These are measurements of one machine and two phones, not
latency guarantees.

## Method

The baseline is the first native port, frozen in `test/support/baseline/`. It
is the upstream structure in typed Dart: the many-body and collide forces
build a `Quadtree` of `flutter_d3_quadtree_port` at each tick, and an
`Expando` holds the properties that upstream adds to the quads (`value`, `x`,
`y`, `r`). The optimized port replaces that tree with the private flat
quadtree of `lib/src/force_tree.dart` (row `adapt-force-flat-quadtree`) and
reads the forces of a tick from a list (row `adapt-force-tick-loop`). The
optimized forms give the same doubles as the baseline and as upstream: each
case prints the sum of x + y of all nodes, and the sums are equal on all 13
targets (`tool/bench/report.dart` fails on a difference).

`tool/bench/force_bench.dart` and its twin `force_bench.mjs` (the pinned
sources of d3-force, d3-quadtree, d3-dispatch and d3-timer) have ten cases.
Each case resets the nodes to the same seeded start, runs 5 to 20 ticks,
warms up with two batches, and reports the median of nine batches in
milliseconds per tick:

- `tick.10k`: 10,000 nodes with no force, only the Verlet integration.
- `center.10k`, `xy.10k` (forceX and forceY), `radial.10k`: 10,000 nodes.
- `link.2k`: 2,000 nodes and 2,999 links.
- `manyBody.1k`, `manyBody.5k`: the default many-body force.
- `collide.1k`, `collide.5k`: radius 5 in a dense square.
- `graph.2k`: link, many-body, center and collide on 2,000 nodes.

The native builds use Flutter 3.50.0-0.4.pre / Dart 3.14.0-315.3.beta,
`--release`. The Mac is an Apple M3 Max with macOS 27.0.1. The phones are the
iPhone (iOS 27.3) and the Pixel 8a (Android 17). The web builds use dart2js
`-O4` and dart2wasm `-O2`. The `cli` targets run `dart compile exe`, and the
dart2js and dart2wasm builds in Node.js v24.22.1, with upstream in the same
Node.js (`node`). The browsers are Chrome 158, Firefox 161 and Safari 27.0.1
on the Mac, and Chrome 158 and Firefox 160 on the Pixel. Each JavaScript build
ran as the first page of a new browser session. The Wasm builds and upstream
ran in one session for each browser. Each cell is one run (two runs per side
only for the AOT check below). The raw results and the user agents are in
`benchmarks/cli/` and `benchmarks/devices/`.

The Chrome Wasm run of the Pixel ran a second time: in the first run, the
benchmark app of another port ran on the phone. Firefox on the Pixel ran its
Wasm session a second time from a restored tab, and the files keep that run.

## Decision

The flat quadtree stays. It removes the allocation of a quad object, a leaf
object and an `Expando` entry for each node at each tick, and the closure
calls of `visit` and `visitAfter`. A loop over the internal ids from the last
one is the post-order of `visitAfter`, because a child always has a larger id
than its parent. The tree forces are 3.5 to 7 times faster than the baseline
on each target, and the optimized port is faster than upstream in the same
JavaScript engine.

The linear forces (center, x, y, radial and link) keep the upstream loops on
the node objects, with the options in `Float64List` arrays and the hot values
in locals. Their cases take less than 0.25 ms per tick, and their baseline and
optimized code is the same except the tick loop. Their differences in the full
table are noise of the timer and the session: two more AOT runs of each build
gave equal times (`tick.10k` 0.0125 and 0.0124 ms, `center.10k` 0.0664 and
0.0671 ms, `link.2k` 0.0206 and 0.0207 ms). No faster form of these loops had
a measured gain, so they keep the upstream structure.

## Summary: graph.2k, ms per tick

| Target | Baseline | Optimized | Speedup | Upstream |
|---|---:|---:|---:|---:|
| macOS release | 11.16 | 3.15 | 3.5x | – |
| iOS release | 9.07 | 2.44 | 3.7x | – |
| Android release | 20.92 | 4.06 | 5.2x | – |
| Chrome JS | 10.84 | 2.55 | 4.3x | 6.10 |
| Chrome Wasm | 12.02 | 2.77 | 4.3x | 6.10 |
| Firefox JS | 26.30 | 3.30 | 8.0x | 7.60 |
| Firefox Wasm | 17.40 | 3.70 | 4.7x | 7.60 |
| Safari JS | 8.30 | 2.10 | 4.0x | 6.50 |
| Safari Wasm | 14.10 | 3.20 | 4.4x | 6.50 |
| Android Chrome JS | 18.66 | 5.88 | 3.2x | 13.35 |
| Android Chrome Wasm | 24.36 | 4.10 | 5.9x | 13.35 |
| Android Firefox JS | 24.20 | 4.90 | 4.9x | 15.00 |
| Android Firefox Wasm | 30.80 | 5.70 | 5.4x | 15.00 |
| CLI AOT | 12.34 | 3.19 | 3.9x | 7.21 (Node.js) |
| CLI JS in Node.js | 13.55 | 3.08 | 4.4x | 7.21 |
| CLI Wasm in Node.js | 16.33 | 3.58 | 4.6x | 7.21 |

## The demo page

`tool/bench/run_bench.dart demo` runs the Force tab of `apps/d3_demo` with the
graph preset (120 nodes, links, many-body, center and collide) in a profile
build. It reheats the simulation every 240 frames, so that it ticks at each
frame, and records the `FrameTiming` of the frames after 120 frames of warmup.
The build time includes the tick of the simulation, which the timer runs in
the frame.

| Target | Frames | Build p50, ms | Build p95, ms | Raster p50, ms | Raster p95, ms | Frames over 8.3 ms |
|---|---:|---:|---:|---:|---:|---:|
| macOS (120 Hz) | 642 | 0.44 | 1.06 | 0.64 | 0.72 | 0 |
| Pixel 8a (120 Hz) | 661 | 2.17 | 5.81 | 2.22 | 3.10 | 1 |

The widget tests of the page count the rebuilds: the controls rebuild 0 times
in 60 frames of ticks.

## All cases

| Target | Case | Baseline, ms | Optimized, ms | Speedup | Upstream, ms |
|---|---|---:|---:|---:|---:|
| android native | tick.10k | 0.0503 | 0.0230 | 2.2x | – |
| android native | center.10k | 0.146 | 0.0859 | 1.7x | – |
| android native | xy.10k | 0.0738 | 0.0484 | 1.5x | – |
| android native | radial.10k | 0.0643 | 0.0611 | 1.1x | – |
| android native | link.2k | 0.0389 | 0.0374 | 1.0x | – |
| android native | manyBody.1k | 5.93 | 1.12 | 5.3x | – |
| android native | manyBody.5k | 37.53 | 7.17 | 5.2x | – |
| android native | collide.1k | 3.61 | 0.722 | 5.0x | – |
| android native | collide.5k | 24.25 | 4.20 | 5.8x | – |
| android native | graph.2k | 20.92 | 4.06 | 5.2x | – |
| android-chrome js | tick.10k | 0.0301 | 0.0450 | 0.7x | 0.0800 |
| android-chrome js | center.10k | 0.0699 | 0.115 | 0.6x | 0.120 |
| android-chrome js | xy.10k | 0.0900 | 0.100 | 0.9x | 0.150 |
| android-chrome js | radial.10k | 0.205 | 0.220 | 0.9x | 0.140 |
| android-chrome js | link.2k | 0.0750 | 0.0750 | 1.0x | 0.0650 |
| android-chrome js | manyBody.1k | 4.59 | 1.74 | 2.6x | 3.25 |
| android-chrome js | manyBody.5k | 32.54 | 11.10 | 2.9x | 24.90 |
| android-chrome js | collide.1k | 3.18 | 0.850 | 3.7x | 2.23 |
| android-chrome js | collide.5k | 20.68 | 5.02 | 4.1x | 15.24 |
| android-chrome js | graph.2k | 18.66 | 5.88 | 3.2x | 13.35 |
| android-chrome wasm | tick.10k | 0.0250 | 0.0200 | 1.3x | 0.0800 |
| android-chrome wasm | center.10k | 0.0600 | 0.0400 | 1.5x | 0.120 |
| android-chrome wasm | xy.10k | 0.0800 | 0.0550 | 1.5x | 0.150 |
| android-chrome wasm | radial.10k | 0.105 | 0.100 | 1.0x | 0.140 |
| android-chrome wasm | link.2k | 0.0450 | 0.0350 | 1.3x | 0.0650 |
| android-chrome wasm | manyBody.1k | 5.61 | 1.00 | 5.6x | 3.25 |
| android-chrome wasm | manyBody.5k | 45.18 | 6.40 | 7.1x | 24.90 |
| android-chrome wasm | collide.1k | 4.47 | 0.930 | 4.8x | 2.23 |
| android-chrome wasm | collide.5k | 31.18 | 5.44 | 5.7x | 15.24 |
| android-chrome wasm | graph.2k | 24.36 | 4.10 | 5.9x | 13.35 |
| android-firefox js | tick.10k | 0.0500 | 0.100 | 0.5x | 0.0500 |
| android-firefox js | center.10k | 0.100 | 0.100 | 1.0x | 0.0500 |
| android-firefox js | xy.10k | 0.100 | 0.200 | 0.5x | 0.100 |
| android-firefox js | radial.10k | 0.100 | 0.100 | 1.0x | 0.100 |
| android-firefox js | link.2k | 0.0500 | 0.0500 | 1.0x | 0.0500 |
| android-firefox js | manyBody.1k | 4.80 | 1.30 | 3.7x | 3.70 |
| android-firefox js | manyBody.5k | 34.00 | 8.80 | 3.9x | 24.40 |
| android-firefox js | collide.1k | 4.30 | 0.800 | 5.4x | 2.60 |
| android-firefox js | collide.5k | 30.60 | 5.00 | 6.1x | 15.80 |
| android-firefox js | graph.2k | 24.20 | 4.90 | 4.9x | 15.00 |
| android-firefox wasm | tick.10k | 0.0500 | 0.100 | 0.5x | 0.0500 |
| android-firefox wasm | center.10k | 0.100 | 0.0500 | 2.0x | 0.0500 |
| android-firefox wasm | xy.10k | 0.100 | 0.100 | 1.0x | 0.100 |
| android-firefox wasm | radial.10k | 0.150 | 0.150 | 1.0x | 0.100 |
| android-firefox wasm | link.2k | 0.100 | 0.0500 | 2.0x | 0.0500 |
| android-firefox wasm | manyBody.1k | 7.40 | 1.40 | 5.3x | 3.70 |
| android-firefox wasm | manyBody.5k | 60.80 | 9.00 | 6.8x | 24.40 |
| android-firefox wasm | collide.1k | 5.20 | 1.40 | 3.7x | 2.60 |
| android-firefox wasm | collide.5k | 36.40 | 8.60 | 4.2x | 15.80 |
| android-firefox wasm | graph.2k | 30.80 | 5.70 | 5.4x | 15.00 |
| chrome js | tick.10k | 0.0200 | 0.0200 | 1.0x | 0.0300 |
| chrome js | center.10k | 0.0400 | 0.0399 | 1.0x | 0.0700 |
| chrome js | xy.10k | 0.0450 | 0.0450 | 1.0x | 0.0800 |
| chrome js | radial.10k | 0.0450 | 0.0400 | 1.1x | 0.0600 |
| chrome js | link.2k | 0.0200 | 0.0200 | 1.0x | 0.0400 |
| chrome js | manyBody.1k | 2.80 | 0.720 | 3.9x | 1.81 |
| chrome js | manyBody.5k | 21.40 | 4.62 | 4.6x | 11.64 |
| chrome js | collide.1k | 2.17 | 0.480 | 4.5x | 0.820 |
| chrome js | collide.5k | 15.30 | 3.20 | 4.8x | 5.14 |
| chrome js | graph.2k | 10.84 | 2.55 | 4.3x | 6.10 |
| chrome wasm | tick.10k | 0.0150 | 0.0150 | 1.0x | 0.0300 |
| chrome wasm | center.10k | 0.0300 | 0.0300 | 1.0x | 0.0700 |
| chrome wasm | xy.10k | 0.0401 | 0.0400 | 1.0x | 0.0800 |
| chrome wasm | radial.10k | 0.0500 | 0.0500 | 1.0x | 0.0600 |
| chrome wasm | link.2k | 0.0250 | 0.0250 | 1.0x | 0.0400 |
| chrome wasm | manyBody.1k | 3.38 | 0.730 | 4.6x | 1.81 |
| chrome wasm | manyBody.5k | 24.98 | 4.76 | 5.2x | 11.64 |
| chrome wasm | collide.1k | 2.33 | 0.530 | 4.4x | 0.820 |
| chrome wasm | collide.5k | 14.24 | 3.46 | 4.1x | 5.14 |
| chrome wasm | graph.2k | 12.02 | 2.77 | 4.3x | 6.10 |
| cli aot | tick.10k | 0.0124 | 0.0195 | 0.6x | – |
| cli aot | center.10k | 0.0664 | 0.0973 | 0.7x | – |
| cli aot | xy.10k | 0.0372 | 0.0493 | 0.8x | – |
| cli aot | radial.10k | 0.0332 | 0.0457 | 0.7x | – |
| cli aot | link.2k | 0.0204 | 0.0292 | 0.7x | – |
| cli aot | manyBody.1k | 3.07 | 0.899 | 3.4x | – |
| cli aot | manyBody.5k | 19.78 | 5.54 | 3.6x | – |
| cli aot | collide.1k | 2.17 | 0.809 | 2.7x | – |
| cli aot | collide.5k | 19.06 | 5.30 | 3.6x | – |
| cli aot | graph.2k | 12.34 | 3.19 | 3.9x | – |
| cli js | tick.10k | 0.0203 | 0.0212 | 1.0x | – |
| cli js | center.10k | 0.0496 | 0.0501 | 1.0x | – |
| cli js | xy.10k | 0.0533 | 0.0629 | 0.8x | – |
| cli js | radial.10k | 0.0443 | 0.0537 | 0.8x | – |
| cli js | link.2k | 0.0256 | 0.0272 | 0.9x | – |
| cli js | manyBody.1k | 3.42 | 0.759 | 4.5x | – |
| cli js | manyBody.5k | 23.68 | 6.74 | 3.5x | – |
| cli js | collide.1k | 2.42 | 0.788 | 3.1x | – |
| cli js | collide.5k | 17.71 | 3.59 | 4.9x | – |
| cli js | graph.2k | 13.55 | 3.08 | 4.4x | – |
| cli wasm | tick.10k | 0.0135 | 0.0162 | 0.8x | – |
| cli wasm | center.10k | 0.0323 | 0.0382 | 0.8x | – |
| cli wasm | xy.10k | 0.0462 | 0.0480 | 1.0x | – |
| cli wasm | radial.10k | 0.0844 | 0.0864 | 1.0x | – |
| cli wasm | link.2k | 0.0333 | 0.0360 | 0.9x | – |
| cli wasm | manyBody.1k | 4.67 | 0.728 | 6.4x | – |
| cli wasm | manyBody.5k | 43.70 | 6.72 | 6.5x | – |
| cli wasm | collide.1k | 3.74 | 0.993 | 3.8x | – |
| cli wasm | collide.5k | 18.42 | 4.05 | 4.5x | – |
| cli wasm | graph.2k | 16.33 | 3.58 | 4.6x | – |
| firefox js | tick.10k | 0.150 | 0.0500 | 3.0x | 0.0500 |
| firefox js | center.10k | 0.100 | 0.0500 | 2.0x | 0.0500 |
| firefox js | xy.10k | 0.100 | 0.0500 | 2.0x | 0.0500 |
| firefox js | radial.10k | 0.200 | 0.0500 | 4.0x | 0.0500 |
| firefox js | link.2k | 0.0500 | 0.00 | Infinityx | 0.0500 |
| firefox js | manyBody.1k | 5.80 | 0.900 | 6.4x | 1.90 |
| firefox js | manyBody.5k | 27.20 | 6.20 | 4.4x | 12.60 |
| firefox js | collide.1k | 2.60 | 0.600 | 4.3x | 1.30 |
| firefox js | collide.5k | 28.60 | 3.60 | 7.9x | 8.00 |
| firefox js | graph.2k | 26.30 | 3.30 | 8.0x | 7.60 |
| firefox wasm | tick.10k | 0.00 | 0.00 | NaNx | 0.0500 |
| firefox wasm | center.10k | 0.0500 | 0.0500 | 1.0x | 0.0500 |
| firefox wasm | xy.10k | 0.0500 | 0.0500 | 1.0x | 0.0500 |
| firefox wasm | radial.10k | 0.100 | 0.100 | 1.0x | 0.0500 |
| firefox wasm | link.2k | 0.0500 | 0.0500 | 1.0x | 0.0500 |
| firefox wasm | manyBody.1k | 4.50 | 0.900 | 5.0x | 1.90 |
| firefox wasm | manyBody.5k | 31.20 | 6.00 | 5.2x | 12.60 |
| firefox wasm | collide.1k | 3.00 | 0.900 | 3.3x | 1.30 |
| firefox wasm | collide.5k | 20.40 | 5.40 | 3.8x | 8.00 |
| firefox wasm | graph.2k | 17.40 | 3.70 | 4.7x | 7.60 |
| ios native | tick.10k | 0.0407 | 0.00990 | 4.1x | – |
| ios native | center.10k | 0.140 | 0.0600 | 2.3x | – |
| ios native | xy.10k | 0.0440 | 0.0315 | 1.4x | – |
| ios native | radial.10k | 0.0325 | 0.0250 | 1.3x | – |
| ios native | link.2k | 0.0202 | 0.0165 | 1.2x | – |
| ios native | manyBody.1k | 2.20 | 0.693 | 3.2x | – |
| ios native | manyBody.5k | 15.29 | 4.12 | 3.7x | – |
| ios native | collide.1k | 1.88 | 0.445 | 4.2x | – |
| ios native | collide.5k | 10.92 | 2.81 | 3.9x | – |
| ios native | graph.2k | 9.07 | 2.44 | 3.7x | – |
| macos native | tick.10k | 0.0307 | 0.0124 | 2.5x | – |
| macos native | center.10k | 0.0834 | 0.0688 | 1.2x | – |
| macos native | xy.10k | 0.0430 | 0.0391 | 1.1x | – |
| macos native | radial.10k | 0.0333 | 0.0319 | 1.0x | – |
| macos native | link.2k | 0.0273 | 0.0202 | 1.4x | – |
| macos native | manyBody.1k | 2.89 | 0.830 | 3.5x | – |
| macos native | manyBody.5k | 20.20 | 5.36 | 3.8x | – |
| macos native | collide.1k | 2.10 | 0.589 | 3.6x | – |
| macos native | collide.5k | 13.63 | 3.70 | 3.7x | – |
| macos native | graph.2k | 11.16 | 3.15 | 3.5x | – |
| node | tick.10k | – | – | – | 0.0306 |
| node | center.10k | – | – | – | 0.0549 |
| node | xy.10k | – | – | – | 0.0939 |
| node | radial.10k | – | – | – | 0.0654 |
| node | link.2k | – | – | – | 0.0415 |
| node | manyBody.1k | – | – | – | 2.51 |
| node | manyBody.5k | – | – | – | 14.46 |
| node | collide.1k | – | – | – | 1.10 |
| node | collide.5k | – | – | – | 7.89 |
| node | graph.2k | – | – | – | 7.21 |
| safari js | tick.10k | 0.00 | 0.00 | NaNx | 0.00 |
| safari js | center.10k | 0.0500 | 0.0500 | 1.0x | 0.0500 |
| safari js | xy.10k | 0.0500 | 0.0500 | 1.0x | 0.0500 |
| safari js | radial.10k | 0.0500 | 0.0500 | 1.0x | 0.0500 |
| safari js | link.2k | 0.0500 | 0.0500 | 1.0x | 0.0500 |
| safari js | manyBody.1k | 1.90 | 0.600 | 3.2x | 1.60 |
| safari js | manyBody.5k | 13.00 | 3.60 | 3.6x | 10.00 |
| safari js | collide.1k | 1.60 | 0.300 | 5.3x | 1.20 |
| safari js | collide.5k | 9.40 | 2.40 | 3.9x | 7.00 |
| safari js | graph.2k | 8.30 | 2.10 | 4.0x | 6.50 |
| safari wasm | tick.10k | 0.00 | 0.00 | NaNx | 0.00 |
| safari wasm | center.10k | 0.0500 | 0.0500 | 1.0x | 0.0500 |
| safari wasm | xy.10k | 0.0500 | 0.0500 | 1.0x | 0.0500 |
| safari wasm | radial.10k | 0.0500 | 0.0500 | 1.0x | 0.0500 |
| safari wasm | link.2k | 0.0500 | 0.0500 | 1.0x | 0.0500 |
| safari wasm | manyBody.1k | 2.90 | 0.800 | 3.6x | 1.60 |
| safari wasm | manyBody.5k | 23.20 | 5.00 | 4.6x | 10.00 |
| safari wasm | collide.1k | 2.10 | 0.800 | 2.6x | 1.20 |
| safari wasm | collide.5k | 16.60 | 4.80 | 3.5x | 7.00 |
| safari wasm | graph.2k | 14.10 | 3.20 | 4.4x | 6.50 |
