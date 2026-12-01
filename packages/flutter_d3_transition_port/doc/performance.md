# d3-transition performance

Measured 2026-12-01. These are measurements of one machine and two phones, not
latency guarantees.

## Method

The baseline is the first native port, frozen in
`test/support/baseline/baseline_transition.dart`. It keeps the upstream
structure in typed Dart: each schedule has its own d3-timer timer, and each
tween is a closure that the tick calls. The optimized port adds the flat
channels of `tweenBuffer` and `tweenArgb` (row `adapt-transition-flat-channels`).
The other paths are the same code on both sides. The 40 seeded twin scenarios
of `test/port/faster_forms_test.dart` give the same events, tween values and
buffers on both sides.

`tool/bench/transition_bench.dart` and its twin `transition_bench.mjs` (the
pinned sources of d3-transition, d3-selection, d3-dispatch, d3-timer, d3-ease,
d3-interpolate and d3-color on plain objects) drive d3-timer frame by frame
with a host of frames of 16 ms. Each case runs for 64, 1,000 and 10,000
targets, warms up with two repetitions, and reports the median of seven
repetitions in milliseconds:

- `create`: a transition with staggered delays, varying durations and one
  tween, and its first frame (the start of each target).
- `run.function`: 30 frames of one function tween for each target.
- `run.double`: 30 frames of `tweenDouble` (upstream: a closure with
  `interpolateNumber`).
- `run.buffer`: 30 frames of two `tweenBuffer` channels and one `tweenArgb`
  channel for each target (upstream: the closures of `attr`, two with
  `interpolateNumber` and one with `interpolateRgb`).
- `interrupt.newer`: 30 frames in which a newer transition of the same name
  interrupts each running target.
- `interrupt.call`: a transition, three frames, and `interrupt` of each target.
- `run.chain`: 60 frames of three chained transitions.
- `active.map` and `active.slot`: 20 calls of `active` for each running
  target, in the identity map and in the slot of `TransitionTarget`.

The native builds use Flutter 3.50.0-0.4.pre / Dart 3.14.0-315.3.beta,
`--release`, and run ABBA rounds (baseline, optimized, optimized, baseline):
each cell is the minimum of the two rounds of its side. The `cli` targets run
`dart compile exe` in the same ABBA rounds, and the dart2js `-O4` and
dart2wasm `-O2` builds in Node.js v24.22.1, with upstream in the same Node.js
(`node`). The Mac is an Apple M3 Max with macOS 27.0.1. The phones are an
iPhone 17 Pro and a Pixel 8a (Android 17). The browsers are Chrome 158,
Firefox 161 and Safari 27.0.1 on the Mac, and Chrome 158 and Firefox 160 on
the Pixel. Each JavaScript build ran as the first page of a new browser
session; the Wasm builds and upstream ran in one session for each browser.
Firefox and Safari round `performance.now()` to 1 ms: their cells of 64 and
1,000 targets are coarse. The raw results and the user agents are in
`benchmarks/cli/` and `benchmarks/devices/`.

Other sessions loaded the Mac with builds earlier in the day (a load average
up to 127). The Mac rows below come from a second pass with a load average of
7 to 15. A first pass under the load gave ratios from 0.4x to 2.6x for the
same code; it is not in the tables.

## Decision

The flat channels stay, as channel objects. At the start, each `tweenBuffer`
or `tweenArgb` of a schedule reads its slot, its start value and its end
value into a small final object (`_NumberChannel`, `_ArgbChannel`); each tick
calls its `write` method in a loop, with no closure call and no allocation.
At 10,000 targets, `run.buffer` is 1.2x to 1.5x faster on 12 of the 16
targets. It is equal in Firefox JavaScript and Safari Wasm, and 0.9x in Safari
JavaScript (12 and 13 ms with a clock of 1 ms) and in the dart2wasm build in
Node.js. The optimized port is 1.6x to 5.3x faster than upstream
d3-transition in the same JavaScript engine.

Three other forms had no measured gain and are not in the port:

- Typed lists for the channels (one `Float64List` of the ends, one `Int32List`
  of the slots): a small experiment of 10,000 targets and three channels gave
  118 µs a frame in AOT (closures 277 µs, objects 101 µs), but 375 µs with
  dart2wasm (closures 345 µs, objects 154 µs) and 200 µs with dart2js
  (closures 167 µs, objects 133 µs). Each read of a typed list through its
  interface type costs more than a field read on the web.
- `easeCubicInOut` inline in the tick, in place of the call of the easing:
  1.0x on the Pixel. The tick keeps the upstream call.
- One d3-timer timer for all the targets of a transition: with staggered
  delays, the start of one target and the tick of another target then run in
  another order than upstream (D3 ADR 0039, Rejected).

`run.function`, `run.double`, `interrupt.*`, `run.chain`, `create` and
`active.*` run the same code on both sides: their ratios between 0.8x and
1.2x are the noise of the rounds and of the sessions. `active.slot` is 1.3x to
4x faster than `active.map` on each target: a `TransitionTarget` keeps its
schedules in a field.

## Summary: run.buffer, ms for 30 frames

The baseline and the optimized port at 1,000 and 10,000 targets, and upstream
d3-transition 3.0.1 in the same JavaScript engine at 10,000 targets.

| Target | 1k baseline | 1k optimized | 10k baseline | 10k optimized | 10k upstream |
|---|---:|---:|---:|---:|---:|
| macOS release | 1.74 | 1.04 | 22.49 | 15.21 | – |
| iOS release | 1.05 | 0.744 | 14.29 | 11.62 | – |
| Android release | 1.98 | 1.40 | 33.66 | 29.00 | – |
| Dart AOT (cli) | 1.94 | 1.03 | 21.40 | 14.04 | – |
| Node.js dart2js | 2.36 | 1.85 | 24.23 | 20.50 | 76.05 |
| Node.js dart2wasm | 2.04 | 1.98 | 24.95 | 27.09 | 76.05 |
| Chrome JS | 2.00 | 1.60 | 19.90 | 16.80 | 60.70 |
| Chrome Wasm | 2.20 | 1.30 | 17.80 | 13.30 | 60.70 |
| Firefox JS | 3 | 2 | 30 | 29 | 94 |
| Firefox Wasm | 3 | 2 | 23 | 19 | 94 |
| Safari JS | 1 | 1 | 12 | 13 | 41 |
| Safari Wasm | 2 | 2 | 25 | 25 | 41 |
| Android Chrome JS | 3.30 | 2.60 | 44.80 | 38.20 | 158.90 |
| Android Chrome Wasm | 3.80 | 1.80 | 58.30 | 46.50 | 158.90 |
| Android Firefox JS | 5 | 4 | 55 | 42 | 191 |
| Android Firefox Wasm | 4 | 3 | 47 | 36 | 191 |

## The demo page

`run_bench.dart demo` adds the Transition page of `apps/d3_demo` to the
native harness with the entry `lib/demo_profile.dart`. The entry shows 64
marks and starts a staggered morph, shuffle or chain every 45 frames, so that
each frame runs up to 64 targets with five number channels and one ARGB
channel on the default and the `color` channels. It records the `FrameTiming`
of 600 frames after 120 frames of warmup, in a profile build.

| Device | Frames | Build p50, ms | Build p95, ms | Raster p95, ms | Frames over 8.3 ms | Builds of the controls | Paints of the scene |
|---|---:|---:|---:|---:|---:|---:|---:|
| macOS (120 Hz) | 658 | 0.91 | 1.14 | 0.87 | 0 | 1 | 780 |
| Pixel 8a (120 Hz) | 708 | 2.90 | 4.94 | 3.54 | 0 | 1 | 839 |

The controls build once, at the first frame: the transitions rebuild only the
lifecycle counters, at most once in a frame. The scene repaints from
`TransitionFrameNotifier` with one `drawRawAtlas` from the flat buffers.

The first run of the profile found a defect: `setTimerClock` stopped the timer
of `TransitionFrameNotifier`, and `watch` did not start it again, so the scene
painted once. `watch` now restarts the timer, and
`test/port/transition_scene_test.dart` pins it.

## All cases

ms for each case: the minimum over the rounds of the native and AOT targets,
one run for the others.


| Target | Case | Baseline, ms | Optimized, ms | Speedup | Upstream, ms |
|---|---|---:|---:|---:|---:|
| android native | create/64 | 0.0520 | 0.0220 | 2.4x | – |
| android native | run.function/64 | 0.0670 | 0.0540 | 1.2x | – |
| android native | run.double/64 | 0.0710 | 0.0610 | 1.2x | – |
| android native | run.buffer/64 | 0.134 | 0.0790 | 1.7x | – |
| android native | interrupt.newer/64 | 0.0670 | 0.0500 | 1.3x | – |
| android native | interrupt.call/64 | 0.0360 | 0.0220 | 1.6x | – |
| android native | run.chain/64 | 0.173 | 0.112 | 1.5x | – |
| android native | active.map/64 | 0.237 | 0.242 | 1.0x | – |
| android native | active.slot/64 | 0.204 | 0.200 | 1.0x | – |
| android native | create/1000 | 0.256 | 0.246 | 1.0x | – |
| android native | run.function/1000 | 0.870 | 0.877 | 1.0x | – |
| android native | run.double/1000 | 0.966 | 0.998 | 1.0x | – |
| android native | run.buffer/1000 | 1.98 | 1.40 | 1.4x | – |
| android native | interrupt.newer/1000 | 0.776 | 0.829 | 0.9x | – |
| android native | interrupt.call/1000 | 0.314 | 0.326 | 1.0x | – |
| android native | run.chain/1000 | 1.72 | 1.74 | 1.0x | – |
| android native | active.map/1000 | 4.25 | 4.12 | 1.0x | – |
| android native | active.slot/1000 | 3.46 | 3.40 | 1.0x | – |
| android native | create/10000 | 7.59 | 3.35 | 2.3x | – |
| android native | run.function/10000 | 21.95 | 19.64 | 1.1x | – |
| android native | run.double/10000 | 17.56 | 19.38 | 0.9x | – |
| android native | run.buffer/10000 | 33.66 | 29.00 | 1.2x | – |
| android native | interrupt.newer/10000 | 18.38 | 23.13 | 0.8x | – |
| android native | interrupt.call/10000 | 7.35 | 16.12 | 0.5x | – |
| android native | run.chain/10000 | 51.47 | 56.89 | 0.9x | – |
| android native | active.map/10000 | 49.02 | 53.85 | 0.9x | – |
| android native | active.slot/10000 | 37.51 | 37.66 | 1.0x | – |
| android-chrome js | create/64 | 0.500 | 0.400 | 1.3x | 0.400 |
| android-chrome js | run.function/64 | 0.200 | 0.301 | 0.7x | 0.400 |
| android-chrome js | run.double/64 | 0.200 | 0.500 | 0.4x | 0.200 |
| android-chrome js | run.buffer/64 | 2.30 | 1.40 | 1.6x | 1.00 |
| android-chrome js | interrupt.newer/64 | 0.200 | 0.201 | 1.0x | 0.200 |
| android-chrome js | interrupt.call/64 | 0.201 | 0.199 | 1.0x | 0.200 |
| android-chrome js | run.chain/64 | 0.600 | 0.500 | 1.2x | 0.500 |
| android-chrome js | active.map/64 | 0.700 | 0.301 | 2.3x | 0.500 |
| android-chrome js | active.slot/64 | 1.90 | 0.400 | 4.8x | – |
| android-chrome js | create/1000 | 0.800 | 1.10 | 0.7x | 0.900 |
| android-chrome js | run.function/1000 | 1.60 | 2.20 | 0.7x | 1.70 |
| android-chrome js | run.double/1000 | 2.30 | 3.00 | 0.8x | 1.80 |
| android-chrome js | run.buffer/1000 | 3.30 | 2.60 | 1.3x | 11.60 |
| android-chrome js | interrupt.newer/1000 | 1.50 | 1.90 | 0.8x | 1.80 |
| android-chrome js | interrupt.call/1000 | 0.800 | 0.701 | 1.1x | 2.10 |
| android-chrome js | run.chain/1000 | 3.10 | 4.10 | 0.8x | 8.60 |
| android-chrome js | active.map/1000 | 2.40 | 2.10 | 1.1x | 14.20 |
| android-chrome js | active.slot/1000 | 1.50 | 1.10 | 1.4x | – |
| android-chrome js | create/10000 | 13.80 | 12.80 | 1.1x | 27.60 |
| android-chrome js | run.function/10000 | 42.60 | 45.40 | 0.9x | 32.50 |
| android-chrome js | run.double/10000 | 26.60 | 31.90 | 0.8x | 40.90 |
| android-chrome js | run.buffer/10000 | 44.80 | 38.20 | 1.2x | 158.90 |
| android-chrome js | interrupt.newer/10000 | 24.70 | 28.50 | 0.9x | 48.60 |
| android-chrome js | interrupt.call/10000 | 12.10 | 8.50 | 1.4x | 66.50 |
| android-chrome js | run.chain/10000 | 59.20 | 53.70 | 1.1x | 120.60 |
| android-chrome js | active.map/10000 | 29.50 | 30.70 | 1.0x | 203.10 |
| android-chrome js | active.slot/10000 | 14.50 | 12.30 | 1.2x | – |
| android-chrome wasm | create/64 | 0.100 | 0.100 | 1.0x | 0.400 |
| android-chrome wasm | run.function/64 | 0.300 | 0.301 | 1.0x | 0.400 |
| android-chrome wasm | run.double/64 | 0.200 | 0.201 | 1.0x | 0.200 |
| android-chrome wasm | run.buffer/64 | 0.700 | 0.201 | 3.5x | 1.00 |
| android-chrome wasm | interrupt.newer/64 | 1.20 | 0.200 | 6.0x | 0.200 |
| android-chrome wasm | interrupt.call/64 | 0.00 | 0.00 | NaNx | 0.200 |
| android-chrome wasm | run.chain/64 | 0.500 | 0.400 | 1.3x | 0.500 |
| android-chrome wasm | active.map/64 | 0.300 | 0.201 | 1.5x | 0.500 |
| android-chrome wasm | active.slot/64 | 0.300 | 0.199 | 1.5x | – |
| android-chrome wasm | create/1000 | 0.700 | 0.400 | 1.7x | 0.900 |
| android-chrome wasm | run.function/1000 | 2.10 | 0.899 | 2.3x | 1.70 |
| android-chrome wasm | run.double/1000 | 2.20 | 1.00 | 2.2x | 1.80 |
| android-chrome wasm | run.buffer/1000 | 3.80 | 1.80 | 2.1x | 11.60 |
| android-chrome wasm | interrupt.newer/1000 | 1.70 | 1.30 | 1.3x | 1.80 |
| android-chrome wasm | interrupt.call/1000 | 0.400 | 0.600 | 0.7x | 2.10 |
| android-chrome wasm | run.chain/1000 | 3.60 | 4.10 | 0.9x | 8.60 |
| android-chrome wasm | active.map/1000 | 2.00 | 1.80 | 1.1x | 14.20 |
| android-chrome wasm | active.slot/1000 | 1.30 | 1.20 | 1.1x | – |
| android-chrome wasm | create/10000 | 4.70 | 6.60 | 0.7x | 27.60 |
| android-chrome wasm | run.function/10000 | 51.80 | 44.40 | 1.2x | 32.50 |
| android-chrome wasm | run.double/10000 | 25.60 | 24.20 | 1.1x | 40.90 |
| android-chrome wasm | run.buffer/10000 | 58.30 | 46.50 | 1.3x | 158.90 |
| android-chrome wasm | interrupt.newer/10000 | 23.80 | 25.00 | 1.0x | 48.60 |
| android-chrome wasm | interrupt.call/10000 | 13.00 | 19.00 | 0.7x | 66.50 |
| android-chrome wasm | run.chain/10000 | 60.70 | 67.10 | 0.9x | 120.60 |
| android-chrome wasm | active.map/10000 | 27.40 | 30.20 | 0.9x | 203.10 |
| android-chrome wasm | active.slot/10000 | 29.20 | 12.80 | 2.3x | – |
| android-firefox js | create/64 | 0.00 | 0.00 | NaNx | 0.00 |
| android-firefox js | run.function/64 | 0.00 | 0.00 | NaNx | 0.00 |
| android-firefox js | run.double/64 | 1.00 | 0.00 | Infinityx | 0.00 |
| android-firefox js | run.buffer/64 | 0.00 | 0.00 | NaNx | 1.00 |
| android-firefox js | interrupt.newer/64 | 0.00 | 1.00 | 0.0x | 0.00 |
| android-firefox js | interrupt.call/64 | 0.00 | 0.00 | NaNx | 0.00 |
| android-firefox js | run.chain/64 | 0.00 | 0.00 | NaNx | 1.00 |
| android-firefox js | active.map/64 | 1.00 | 0.00 | Infinityx | 0.00 |
| android-firefox js | active.slot/64 | 0.00 | 0.00 | NaNx | – |
| android-firefox js | create/1000 | 1.00 | 1.00 | 1.0x | 0.00 |
| android-firefox js | run.function/1000 | 3.00 | 3.00 | 1.0x | 2.00 |
| android-firefox js | run.double/1000 | 4.00 | 3.00 | 1.3x | 2.00 |
| android-firefox js | run.buffer/1000 | 5.00 | 4.00 | 1.3x | 15.00 |
| android-firefox js | interrupt.newer/1000 | 3.00 | 3.00 | 1.0x | 3.00 |
| android-firefox js | interrupt.call/1000 | 1.00 | 1.00 | 1.0x | 2.00 |
| android-firefox js | run.chain/1000 | 5.00 | 5.00 | 1.0x | 6.00 |
| android-firefox js | active.map/1000 | 4.00 | 5.00 | 0.8x | 7.00 |
| android-firefox js | active.slot/1000 | 2.00 | 2.00 | 1.0x | – |
| android-firefox js | create/10000 | 13.00 | 13.00 | 1.0x | 7.00 |
| android-firefox js | run.function/10000 | 27.00 | 27.00 | 1.0x | 28.00 |
| android-firefox js | run.double/10000 | 28.00 | 28.00 | 1.0x | 32.00 |
| android-firefox js | run.buffer/10000 | 55.00 | 42.00 | 1.3x | 191.00 |
| android-firefox js | interrupt.newer/10000 | 29.00 | 29.00 | 1.0x | 35.00 |
| android-firefox js | interrupt.call/10000 | 11.00 | 12.00 | 0.9x | 28.00 |
| android-firefox js | run.chain/10000 | 55.00 | 56.00 | 1.0x | 82.00 |
| android-firefox js | active.map/10000 | 49.00 | 47.00 | 1.0x | 115.00 |
| android-firefox js | active.slot/10000 | 25.00 | 31.00 | 0.8x | – |
| android-firefox wasm | create/64 | 0.00 | 0.00 | NaNx | 0.00 |
| android-firefox wasm | run.function/64 | 0.00 | 1.00 | 0.0x | 0.00 |
| android-firefox wasm | run.double/64 | 0.00 | 0.00 | NaNx | 0.00 |
| android-firefox wasm | run.buffer/64 | 0.00 | 0.00 | NaNx | 1.00 |
| android-firefox wasm | interrupt.newer/64 | 0.00 | 0.00 | NaNx | 0.00 |
| android-firefox wasm | interrupt.call/64 | 0.00 | 0.00 | NaNx | 0.00 |
| android-firefox wasm | run.chain/64 | 0.00 | 0.00 | NaNx | 1.00 |
| android-firefox wasm | active.map/64 | 0.00 | 0.00 | NaNx | 0.00 |
| android-firefox wasm | active.slot/64 | 0.00 | 0.00 | NaNx | – |
| android-firefox wasm | create/1000 | 0.00 | 1.00 | 0.0x | 0.00 |
| android-firefox wasm | run.function/1000 | 2.00 | 2.00 | 1.0x | 2.00 |
| android-firefox wasm | run.double/1000 | 2.00 | 2.00 | 1.0x | 2.00 |
| android-firefox wasm | run.buffer/1000 | 4.00 | 3.00 | 1.3x | 15.00 |
| android-firefox wasm | interrupt.newer/1000 | 2.00 | 2.00 | 1.0x | 3.00 |
| android-firefox wasm | interrupt.call/1000 | 1.00 | 1.00 | 1.0x | 2.00 |
| android-firefox wasm | run.chain/1000 | 3.00 | 4.00 | 0.8x | 6.00 |
| android-firefox wasm | active.map/1000 | 2.00 | 2.00 | 1.0x | 7.00 |
| android-firefox wasm | active.slot/1000 | 2.00 | 2.00 | 1.0x | – |
| android-firefox wasm | create/10000 | 8.00 | 10.00 | 0.8x | 7.00 |
| android-firefox wasm | run.function/10000 | 23.00 | 20.00 | 1.1x | 28.00 |
| android-firefox wasm | run.double/10000 | 23.00 | 23.00 | 1.0x | 32.00 |
| android-firefox wasm | run.buffer/10000 | 47.00 | 36.00 | 1.3x | 191.00 |
| android-firefox wasm | interrupt.newer/10000 | 21.00 | 22.00 | 1.0x | 35.00 |
| android-firefox wasm | interrupt.call/10000 | 11.00 | 13.00 | 0.8x | 28.00 |
| android-firefox wasm | run.chain/10000 | 47.00 | 51.00 | 0.9x | 82.00 |
| android-firefox wasm | active.map/10000 | 27.00 | 27.00 | 1.0x | 115.00 |
| android-firefox wasm | active.slot/10000 | 22.00 | 21.00 | 1.0x | – |
| chrome js | create/64 | 0.199 | 0.201 | 1.0x | 0.100 |
| chrome js | run.function/64 | 0.199 | 0.199 | 1.0x | 0.100 |
| chrome js | run.double/64 | 0.201 | 0.00 | Infinityx | 0.00 |
| chrome js | run.buffer/64 | 0.300 | 0.101 | 3.0x | 0.400 |
| chrome js | interrupt.newer/64 | 0.100 | 0.00 | Infinityx | 0.100 |
| chrome js | interrupt.call/64 | 0.00 | 0.100 | 0.0x | 0.100 |
| chrome js | run.chain/64 | 0.200 | 0.199 | 1.0x | 0.200 |
| chrome js | active.map/64 | 0.100 | 0.100 | 1.0x | 0.300 |
| chrome js | active.slot/64 | 0.0990 | 0.100 | 1.0x | – |
| chrome js | create/1000 | 0.401 | 0.500 | 0.8x | 0.500 |
| chrome js | run.function/1000 | 1.40 | 1.50 | 0.9x | 1.60 |
| chrome js | run.double/1000 | 2.60 | 1.30 | 2.0x | 1.80 |
| chrome js | run.buffer/1000 | 2.00 | 1.60 | 1.3x | 6.40 |
| chrome js | interrupt.newer/1000 | 1.30 | 1.40 | 0.9x | 1.50 |
| chrome js | interrupt.call/1000 | 0.400 | 0.400 | 1.0x | 1.20 |
| chrome js | run.chain/1000 | 2.70 | 2.60 | 1.0x | 4.20 |
| chrome js | active.map/1000 | 1.80 | 1.60 | 1.1x | 7.40 |
| chrome js | active.slot/1000 | 0.699 | 0.700 | 1.0x | – |
| chrome js | create/10000 | 5.50 | 4.80 | 1.1x | 4.40 |
| chrome js | run.function/10000 | 15.40 | 15.60 | 1.0x | 16.50 |
| chrome js | run.double/10000 | 12.30 | 13.40 | 0.9x | 18.40 |
| chrome js | run.buffer/10000 | 19.90 | 16.80 | 1.2x | 60.70 |
| chrome js | interrupt.newer/10000 | 13.60 | 14.40 | 0.9x | 18.30 |
| chrome js | interrupt.call/10000 | 4.00 | 4.20 | 1.0x | 19.40 |
| chrome js | run.chain/10000 | 29.30 | 30.70 | 1.0x | 65.30 |
| chrome js | active.map/10000 | 16.90 | 17.80 | 0.9x | 107.20 |
| chrome js | active.slot/10000 | 5.50 | 5.30 | 1.0x | – |
| chrome wasm | create/64 | 0.0990 | 0.0990 | 1.0x | 0.100 |
| chrome wasm | run.function/64 | 0.101 | 0.101 | 1.0x | 0.100 |
| chrome wasm | run.double/64 | 0.100 | 0.199 | 0.5x | 0.00 |
| chrome wasm | run.buffer/64 | 0.200 | 0.200 | 1.0x | 0.400 |
| chrome wasm | interrupt.newer/64 | 0.0990 | 0.100 | 1.0x | 0.100 |
| chrome wasm | interrupt.call/64 | 0.00 | 0.0990 | 0.0x | 0.100 |
| chrome wasm | run.chain/64 | 0.200 | 0.199 | 1.0x | 0.200 |
| chrome wasm | active.map/64 | 0.200 | 0.199 | 1.0x | 0.300 |
| chrome wasm | active.slot/64 | 0.100 | 0.101 | 1.0x | – |
| chrome wasm | create/1000 | 0.200 | 0.199 | 1.0x | 0.500 |
| chrome wasm | run.function/1000 | 1.10 | 0.901 | 1.2x | 1.60 |
| chrome wasm | run.double/1000 | 1.20 | 1.00 | 1.2x | 1.80 |
| chrome wasm | run.buffer/1000 | 2.20 | 1.30 | 1.7x | 6.40 |
| chrome wasm | interrupt.newer/1000 | 0.900 | 0.899 | 1.0x | 1.50 |
| chrome wasm | interrupt.call/1000 | 0.200 | 0.301 | 0.7x | 1.20 |
| chrome wasm | run.chain/1000 | 2.00 | 1.60 | 1.3x | 4.20 |
| chrome wasm | active.map/1000 | 1.40 | 1.40 | 1.0x | 7.40 |
| chrome wasm | active.slot/1000 | 0.800 | 0.799 | 1.0x | – |
| chrome wasm | create/10000 | 2.10 | 3.60 | 0.6x | 4.40 |
| chrome wasm | run.function/10000 | 11.40 | 13.50 | 0.8x | 16.50 |
| chrome wasm | run.double/10000 | 8.40 | 9.70 | 0.9x | 18.40 |
| chrome wasm | run.buffer/10000 | 17.80 | 13.30 | 1.3x | 60.70 |
| chrome wasm | interrupt.newer/10000 | 8.30 | 8.60 | 1.0x | 18.30 |
| chrome wasm | interrupt.call/10000 | 3.20 | 3.10 | 1.0x | 19.40 |
| chrome wasm | run.chain/10000 | 23.60 | 24.50 | 1.0x | 65.30 |
| chrome wasm | active.map/10000 | 16.90 | 17.50 | 1.0x | 107.20 |
| chrome wasm | active.slot/10000 | 7.20 | 7.60 | 0.9x | – |
| cli aot | create/64 | 0.0150 | 0.0150 | 1.0x | – |
| cli aot | run.function/64 | 0.0290 | 0.0320 | 0.9x | – |
| cli aot | run.double/64 | 0.0350 | 0.0360 | 1.0x | – |
| cli aot | run.buffer/64 | 0.0790 | 0.0400 | 2.0x | – |
| cli aot | interrupt.newer/64 | 0.0360 | 0.0280 | 1.3x | – |
| cli aot | interrupt.call/64 | 0.0170 | 0.0190 | 0.9x | – |
| cli aot | run.chain/64 | 0.0780 | 0.0800 | 1.0x | – |
| cli aot | active.map/64 | 0.109 | 0.136 | 0.8x | – |
| cli aot | active.slot/64 | 0.100 | 0.104 | 1.0x | – |
| cli aot | create/1000 | 0.153 | 0.151 | 1.0x | – |
| cli aot | run.function/1000 | 0.745 | 0.745 | 1.0x | – |
| cli aot | run.double/1000 | 0.764 | 0.812 | 0.9x | – |
| cli aot | run.buffer/1000 | 1.94 | 1.03 | 1.9x | – |
| cli aot | interrupt.newer/1000 | 0.544 | 0.563 | 1.0x | – |
| cli aot | interrupt.call/1000 | 0.200 | 0.222 | 0.9x | – |
| cli aot | run.chain/1000 | 1.42 | 1.68 | 0.8x | – |
| cli aot | active.map/1000 | 2.16 | 2.16 | 1.0x | – |
| cli aot | active.slot/1000 | 1.51 | 1.59 | 0.9x | – |
| cli aot | create/10000 | 1.97 | 2.21 | 0.9x | – |
| cli aot | run.function/10000 | 10.65 | 12.04 | 0.9x | – |
| cli aot | run.double/10000 | 8.44 | 10.92 | 0.8x | – |
| cli aot | run.buffer/10000 | 21.40 | 14.04 | 1.5x | – |
| cli aot | interrupt.newer/10000 | 8.96 | 8.69 | 1.0x | – |
| cli aot | interrupt.call/10000 | 2.62 | 2.83 | 0.9x | – |
| cli aot | run.chain/10000 | 22.63 | 23.05 | 1.0x | – |
| cli aot | active.map/10000 | 24.22 | 25.16 | 1.0x | – |
| cli aot | active.slot/10000 | 15.84 | 16.11 | 1.0x | – |
| cli js | create/64 | 0.108 | 0.111 | 1.0x | – |
| cli js | run.function/64 | 0.0860 | 0.0870 | 1.0x | – |
| cli js | run.double/64 | 0.0940 | 0.0970 | 1.0x | – |
| cli js | run.buffer/64 | 0.196 | 0.199 | 1.0x | – |
| cli js | interrupt.newer/64 | 0.0950 | 0.100 | 0.9x | – |
| cli js | interrupt.call/64 | 0.0510 | 0.0580 | 0.9x | – |
| cli js | run.chain/64 | 0.177 | 0.190 | 0.9x | – |
| cli js | active.map/64 | 0.116 | 0.112 | 1.0x | – |
| cli js | active.slot/64 | 0.0670 | 0.0680 | 1.0x | – |
| cli js | create/1000 | 0.525 | 0.531 | 1.0x | – |
| cli js | run.function/1000 | 1.86 | 1.83 | 1.0x | – |
| cli js | run.double/1000 | 1.56 | 1.57 | 1.0x | – |
| cli js | run.buffer/1000 | 2.36 | 1.85 | 1.3x | – |
| cli js | interrupt.newer/1000 | 1.72 | 1.65 | 1.0x | – |
| cli js | interrupt.call/1000 | 0.429 | 0.419 | 1.0x | – |
| cli js | run.chain/1000 | 3.25 | 3.31 | 1.0x | – |
| cli js | active.map/1000 | 1.89 | 1.95 | 1.0x | – |
| cli js | active.slot/1000 | 0.732 | 0.746 | 1.0x | – |
| cli js | create/10000 | 6.73 | 7.84 | 0.9x | – |
| cli js | run.function/10000 | 21.84 | 23.64 | 0.9x | – |
| cli js | run.double/10000 | 16.07 | 15.90 | 1.0x | – |
| cli js | run.buffer/10000 | 24.23 | 20.50 | 1.2x | – |
| cli js | interrupt.newer/10000 | 18.91 | 18.62 | 1.0x | – |
| cli js | interrupt.call/10000 | 5.76 | 5.20 | 1.1x | – |
| cli js | run.chain/10000 | 43.17 | 42.16 | 1.0x | – |
| cli js | active.map/10000 | 26.40 | 25.25 | 1.0x | – |
| cli js | active.slot/10000 | 5.98 | 5.98 | 1.0x | – |
| cli wasm | create/64 | 0.0410 | 0.0460 | 0.9x | – |
| cli wasm | run.function/64 | 0.129 | 0.144 | 0.9x | – |
| cli wasm | run.double/64 | 0.0980 | 0.109 | 0.9x | – |
| cli wasm | run.buffer/64 | 0.128 | 0.120 | 1.1x | – |
| cli wasm | interrupt.newer/64 | 0.0400 | 0.0430 | 0.9x | – |
| cli wasm | interrupt.call/64 | 0.0280 | 0.0300 | 0.9x | – |
| cli wasm | run.chain/64 | 0.108 | 0.120 | 0.9x | – |
| cli wasm | active.map/64 | 0.108 | 0.111 | 1.0x | – |
| cli wasm | active.slot/64 | 0.0770 | 0.0830 | 0.9x | – |
| cli wasm | create/1000 | 0.198 | 0.186 | 1.1x | – |
| cli wasm | run.function/1000 | 1.13 | 1.29 | 0.9x | – |
| cli wasm | run.double/1000 | 1.29 | 1.28 | 1.0x | – |
| cli wasm | run.buffer/1000 | 2.04 | 1.98 | 1.0x | – |
| cli wasm | interrupt.newer/1000 | 0.926 | 0.859 | 1.1x | – |
| cli wasm | interrupt.call/1000 | 0.292 | 0.306 | 1.0x | – |
| cli wasm | run.chain/1000 | 2.27 | 2.82 | 0.8x | – |
| cli wasm | active.map/1000 | 1.86 | 1.47 | 1.3x | – |
| cli wasm | active.slot/1000 | 0.904 | 0.910 | 1.0x | – |
| cli wasm | create/10000 | 2.36 | 2.15 | 1.1x | – |
| cli wasm | run.function/10000 | 14.40 | 15.09 | 1.0x | – |
| cli wasm | run.double/10000 | 14.08 | 14.22 | 1.0x | – |
| cli wasm | run.buffer/10000 | 24.95 | 27.09 | 0.9x | – |
| cli wasm | interrupt.newer/10000 | 10.95 | 11.85 | 0.9x | – |
| cli wasm | interrupt.call/10000 | 4.22 | 4.28 | 1.0x | – |
| cli wasm | run.chain/10000 | 33.16 | 37.48 | 0.9x | – |
| cli wasm | active.map/10000 | 18.20 | 18.98 | 1.0x | – |
| cli wasm | active.slot/10000 | 9.63 | 9.26 | 1.0x | – |
| firefox js | create/64 | 0.00 | 0.00 | NaNx | 0.00 |
| firefox js | run.function/64 | 0.00 | 0.00 | NaNx | 0.00 |
| firefox js | run.double/64 | 0.00 | 0.00 | NaNx | 0.00 |
| firefox js | run.buffer/64 | 0.00 | 0.00 | NaNx | 0.00 |
| firefox js | interrupt.newer/64 | 0.00 | 0.00 | NaNx | 0.00 |
| firefox js | interrupt.call/64 | 0.00 | 0.00 | NaNx | 0.00 |
| firefox js | run.chain/64 | 0.00 | 0.00 | NaNx | 0.00 |
| firefox js | active.map/64 | 0.00 | 0.00 | NaNx | 0.00 |
| firefox js | active.slot/64 | 0.00 | 0.00 | NaNx | – |
| firefox js | create/1000 | 1.00 | 1.00 | 1.0x | 0.00 |
| firefox js | run.function/1000 | 2.00 | 2.00 | 1.0x | 1.00 |
| firefox js | run.double/1000 | 2.00 | 2.00 | 1.0x | 2.00 |
| firefox js | run.buffer/1000 | 3.00 | 2.00 | 1.5x | 8.00 |
| firefox js | interrupt.newer/1000 | 2.00 | 1.00 | 2.0x | 2.00 |
| firefox js | interrupt.call/1000 | 1.00 | 1.00 | 1.0x | 1.00 |
| firefox js | run.chain/1000 | 3.00 | 4.00 | 0.8x | 4.00 |
| firefox js | active.map/1000 | 2.00 | 2.00 | 1.0x | 4.00 |
| firefox js | active.slot/1000 | 1.00 | 1.00 | 1.0x | – |
| firefox js | create/10000 | 6.00 | 6.00 | 1.0x | 5.00 |
| firefox js | run.function/10000 | 18.00 | 17.00 | 1.1x | 18.00 |
| firefox js | run.double/10000 | 18.00 | 16.00 | 1.1x | 19.00 |
| firefox js | run.buffer/10000 | 30.00 | 29.00 | 1.0x | 94.00 |
| firefox js | interrupt.newer/10000 | 17.00 | 24.00 | 0.7x | 22.00 |
| firefox js | interrupt.call/10000 | 6.00 | 7.00 | 0.9x | 18.00 |
| firefox js | run.chain/10000 | 45.00 | 46.00 | 1.0x | 71.00 |
| firefox js | active.map/10000 | 17.00 | 18.00 | 0.9x | 112.00 |
| firefox js | active.slot/10000 | 9.00 | 9.00 | 1.0x | – |
| firefox wasm | create/64 | 0.00 | 0.00 | NaNx | 0.00 |
| firefox wasm | run.function/64 | 0.00 | 0.00 | NaNx | 0.00 |
| firefox wasm | run.double/64 | 0.00 | 0.00 | NaNx | 0.00 |
| firefox wasm | run.buffer/64 | 0.00 | 0.00 | NaNx | 0.00 |
| firefox wasm | interrupt.newer/64 | 0.00 | 0.00 | NaNx | 0.00 |
| firefox wasm | interrupt.call/64 | 0.00 | 0.00 | NaNx | 0.00 |
| firefox wasm | run.chain/64 | 0.00 | 0.00 | NaNx | 0.00 |
| firefox wasm | active.map/64 | 0.00 | 0.00 | NaNx | 0.00 |
| firefox wasm | active.slot/64 | 0.00 | 0.00 | NaNx | – |
| firefox wasm | create/1000 | 0.00 | 0.00 | NaNx | 0.00 |
| firefox wasm | run.function/1000 | 1.00 | 2.00 | 0.5x | 1.00 |
| firefox wasm | run.double/1000 | 1.00 | 2.00 | 0.5x | 2.00 |
| firefox wasm | run.buffer/1000 | 3.00 | 2.00 | 1.5x | 8.00 |
| firefox wasm | interrupt.newer/1000 | 1.00 | 1.00 | 1.0x | 2.00 |
| firefox wasm | interrupt.call/1000 | 0.00 | 0.00 | NaNx | 1.00 |
| firefox wasm | run.chain/1000 | 3.00 | 3.00 | 1.0x | 4.00 |
| firefox wasm | active.map/1000 | 2.00 | 2.00 | 1.0x | 4.00 |
| firefox wasm | active.slot/1000 | 1.00 | 1.00 | 1.0x | – |
| firefox wasm | create/10000 | 4.00 | 4.00 | 1.0x | 5.00 |
| firefox wasm | run.function/10000 | 12.00 | 12.00 | 1.0x | 18.00 |
| firefox wasm | run.double/10000 | 11.00 | 13.00 | 0.8x | 19.00 |
| firefox wasm | run.buffer/10000 | 23.00 | 19.00 | 1.2x | 94.00 |
| firefox wasm | interrupt.newer/10000 | 12.00 | 12.00 | 1.0x | 22.00 |
| firefox wasm | interrupt.call/10000 | 7.00 | 8.00 | 0.9x | 18.00 |
| firefox wasm | run.chain/10000 | 26.00 | 29.00 | 0.9x | 71.00 |
| firefox wasm | active.map/10000 | 13.00 | 14.00 | 0.9x | 112.00 |
| firefox wasm | active.slot/10000 | 11.00 | 11.00 | 1.0x | – |
| ios native | create/64 | 0.0130 | 0.0130 | 1.0x | – |
| ios native | run.function/64 | 0.0350 | 0.0370 | 0.9x | – |
| ios native | run.double/64 | 0.0370 | 0.0370 | 1.0x | – |
| ios native | run.buffer/64 | 0.0590 | 0.0350 | 1.7x | – |
| ios native | interrupt.newer/64 | 0.0320 | 0.0300 | 1.1x | – |
| ios native | interrupt.call/64 | 0.0120 | 0.0120 | 1.0x | – |
| ios native | run.chain/64 | 0.0620 | 0.0600 | 1.0x | – |
| ios native | active.map/64 | 0.0960 | 0.0940 | 1.0x | – |
| ios native | active.slot/64 | 0.0900 | 0.0830 | 1.1x | – |
| ios native | create/1000 | 0.143 | 0.134 | 1.1x | – |
| ios native | run.function/1000 | 0.805 | 0.755 | 1.1x | – |
| ios native | run.double/1000 | 0.852 | 0.736 | 1.2x | – |
| ios native | run.buffer/1000 | 1.05 | 0.744 | 1.4x | – |
| ios native | interrupt.newer/1000 | 0.566 | 0.614 | 0.9x | – |
| ios native | interrupt.call/1000 | 0.194 | 0.207 | 0.9x | – |
| ios native | run.chain/1000 | 1.28 | 1.43 | 0.9x | – |
| ios native | active.map/1000 | 1.68 | 1.83 | 0.9x | – |
| ios native | active.slot/1000 | 1.28 | 1.45 | 0.9x | – |
| ios native | create/10000 | 1.55 | 1.67 | 0.9x | – |
| ios native | run.function/10000 | 14.01 | 14.12 | 1.0x | – |
| ios native | run.double/10000 | 9.37 | 9.51 | 1.0x | – |
| ios native | run.buffer/10000 | 14.29 | 11.62 | 1.2x | – |
| ios native | interrupt.newer/10000 | 8.43 | 8.19 | 1.0x | – |
| ios native | interrupt.call/10000 | 3.12 | 3.04 | 1.0x | – |
| ios native | run.chain/10000 | 24.45 | 24.39 | 1.0x | – |
| ios native | active.map/10000 | 20.71 | 20.90 | 1.0x | – |
| ios native | active.slot/10000 | 14.76 | 15.74 | 0.9x | – |
| macos native | create/64 | 0.0150 | 0.0120 | 1.3x | – |
| macos native | run.function/64 | 0.0310 | 0.0310 | 1.0x | – |
| macos native | run.double/64 | 0.0360 | 0.0340 | 1.1x | – |
| macos native | run.buffer/64 | 0.0880 | 0.0410 | 2.1x | – |
| macos native | interrupt.newer/64 | 0.0290 | 0.0290 | 1.0x | – |
| macos native | interrupt.call/64 | 0.0120 | 0.0120 | 1.0x | – |
| macos native | run.chain/64 | 0.0620 | 0.0620 | 1.0x | – |
| macos native | active.map/64 | 0.145 | 0.136 | 1.1x | – |
| macos native | active.slot/64 | 0.131 | 0.128 | 1.0x | – |
| macos native | create/1000 | 0.161 | 0.152 | 1.1x | – |
| macos native | run.function/1000 | 0.794 | 0.717 | 1.1x | – |
| macos native | run.double/1000 | 0.770 | 0.784 | 1.0x | – |
| macos native | run.buffer/1000 | 1.74 | 1.04 | 1.7x | – |
| macos native | interrupt.newer/1000 | 0.584 | 0.567 | 1.0x | – |
| macos native | interrupt.call/1000 | 0.206 | 0.210 | 1.0x | – |
| macos native | run.chain/1000 | 1.43 | 1.46 | 1.0x | – |
| macos native | active.map/1000 | 2.85 | 2.63 | 1.1x | – |
| macos native | active.slot/1000 | 2.10 | 2.11 | 1.0x | – |
| macos native | create/10000 | 2.00 | 2.32 | 0.9x | – |
| macos native | run.function/10000 | 13.23 | 13.52 | 1.0x | – |
| macos native | run.double/10000 | 12.16 | 12.89 | 0.9x | – |
| macos native | run.buffer/10000 | 22.49 | 15.21 | 1.5x | – |
| macos native | interrupt.newer/10000 | 10.10 | 10.13 | 1.0x | – |
| macos native | interrupt.call/10000 | 3.95 | 3.90 | 1.0x | – |
| macos native | run.chain/10000 | 35.96 | 36.12 | 1.0x | – |
| macos native | active.map/10000 | 31.34 | 30.87 | 1.0x | – |
| macos native | active.slot/10000 | 20.84 | 21.39 | 1.0x | – |
| node | create/64 | – | – | – | 0.0653 |
| node | run.function/64 | – | – | – | 0.0670 |
| node | run.double/64 | – | – | – | 0.0735 |
| node | run.buffer/64 | – | – | – | 0.650 |
| node | interrupt.newer/64 | – | – | – | 0.0940 |
| node | interrupt.call/64 | – | – | – | 0.102 |
| node | run.chain/64 | – | – | – | 0.213 |
| node | active.map/64 | – | – | – | 0.371 |
| node | create/1000 | – | – | – | 0.688 |
| node | run.function/1000 | – | – | – | 1.60 |
| node | run.double/1000 | – | – | – | 1.75 |
| node | run.buffer/1000 | – | – | – | 6.49 |
| node | interrupt.newer/1000 | – | – | – | 1.69 |
| node | interrupt.call/1000 | – | – | – | 1.96 |
| node | run.chain/1000 | – | – | – | 5.25 |
| node | active.map/1000 | – | – | – | 9.40 |
| node | create/10000 | – | – | – | 7.48 |
| node | run.function/10000 | – | – | – | 22.78 |
| node | run.double/10000 | – | – | – | 23.36 |
| node | run.buffer/10000 | – | – | – | 76.05 |
| node | interrupt.newer/10000 | – | – | – | 22.43 |
| node | interrupt.call/10000 | – | – | – | 26.59 |
| node | run.chain/10000 | – | – | – | 101.81 |
| node | active.map/10000 | – | – | – | 136.06 |
| safari js | create/64 | 0.00 | 0.00 | NaNx | 0.00 |
| safari js | run.function/64 | 0.00 | 0.00 | NaNx | 0.00 |
| safari js | run.double/64 | 0.00 | 0.00 | NaNx | 0.00 |
| safari js | run.buffer/64 | 0.00 | 0.00 | NaNx | 0.00 |
| safari js | interrupt.newer/64 | 0.00 | 0.00 | NaNx | 0.00 |
| safari js | interrupt.call/64 | 0.00 | 0.00 | NaNx | 0.00 |
| safari js | run.chain/64 | 0.00 | 0.00 | NaNx | 0.00 |
| safari js | active.map/64 | 0.00 | 0.00 | NaNx | 0.00 |
| safari js | active.slot/64 | 0.00 | 0.00 | NaNx | – |
| safari js | create/1000 | 0.00 | 1.00 | 0.0x | 0.00 |
| safari js | run.function/1000 | 1.00 | 1.00 | 1.0x | 1.00 |
| safari js | run.double/1000 | 1.00 | 1.00 | 1.0x | 1.00 |
| safari js | run.buffer/1000 | 1.00 | 1.00 | 1.0x | 3.00 |
| safari js | interrupt.newer/1000 | 1.00 | 1.00 | 1.0x | 1.00 |
| safari js | interrupt.call/1000 | 0.00 | 0.00 | NaNx | 1.00 |
| safari js | run.chain/1000 | 2.00 | 2.00 | 1.0x | 2.00 |
| safari js | active.map/1000 | 2.00 | 1.00 | 2.0x | 4.00 |
| safari js | active.slot/1000 | 2.00 | 1.00 | 2.0x | – |
| safari js | create/10000 | 3.00 | 3.00 | 1.0x | 3.00 |
| safari js | run.function/10000 | 8.00 | 8.00 | 1.0x | 8.00 |
| safari js | run.double/10000 | 8.00 | 8.00 | 1.0x | 9.00 |
| safari js | run.buffer/10000 | 12.00 | 13.00 | 0.9x | 41.00 |
| safari js | interrupt.newer/10000 | 8.00 | 9.00 | 0.9x | 10.00 |
| safari js | interrupt.call/10000 | 3.00 | 3.00 | 1.0x | 11.00 |
| safari js | run.chain/10000 | 17.00 | 18.00 | 0.9x | 31.00 |
| safari js | active.map/10000 | 11.00 | 12.00 | 0.9x | 55.00 |
| safari js | active.slot/10000 | 9.00 | 9.00 | 1.0x | – |
| safari wasm | create/64 | 0.00 | 0.00 | NaNx | 0.00 |
| safari wasm | run.function/64 | 0.00 | 0.00 | NaNx | 0.00 |
| safari wasm | run.double/64 | 0.00 | 0.00 | NaNx | 0.00 |
| safari wasm | run.buffer/64 | 0.00 | 0.00 | NaNx | 0.00 |
| safari wasm | interrupt.newer/64 | 0.00 | 0.00 | NaNx | 0.00 |
| safari wasm | interrupt.call/64 | 0.00 | 0.00 | NaNx | 0.00 |
| safari wasm | run.chain/64 | 0.00 | 0.00 | NaNx | 0.00 |
| safari wasm | active.map/64 | 0.00 | 0.00 | NaNx | 0.00 |
| safari wasm | active.slot/64 | 0.00 | 0.00 | NaNx | – |
| safari wasm | create/1000 | 0.00 | 0.00 | NaNx | 0.00 |
| safari wasm | run.function/1000 | 1.00 | 1.00 | 1.0x | 1.00 |
| safari wasm | run.double/1000 | 1.00 | 1.00 | 1.0x | 1.00 |
| safari wasm | run.buffer/1000 | 2.00 | 2.00 | 1.0x | 3.00 |
| safari wasm | interrupt.newer/1000 | 1.00 | 1.00 | 1.0x | 1.00 |
| safari wasm | interrupt.call/1000 | 0.00 | 0.00 | NaNx | 1.00 |
| safari wasm | run.chain/1000 | 1.00 | 1.00 | 1.0x | 2.00 |
| safari wasm | active.map/1000 | 1.00 | 1.00 | 1.0x | 4.00 |
| safari wasm | active.slot/1000 | 1.00 | 1.00 | 1.0x | – |
| safari wasm | create/10000 | 2.00 | 2.00 | 1.0x | 3.00 |
| safari wasm | run.function/10000 | 8.00 | 10.00 | 0.8x | 8.00 |
| safari wasm | run.double/10000 | 10.00 | 10.00 | 1.0x | 9.00 |
| safari wasm | run.buffer/10000 | 25.00 | 25.00 | 1.0x | 41.00 |
| safari wasm | interrupt.newer/10000 | 8.00 | 9.00 | 0.9x | 10.00 |
| safari wasm | interrupt.call/10000 | 3.00 | 4.00 | 0.8x | 11.00 |
| safari wasm | run.chain/10000 | 24.00 | 21.00 | 1.1x | 31.00 |
| safari wasm | active.map/10000 | 10.00 | 10.00 | 1.0x | 55.00 |
| safari wasm | active.slot/10000 | 7.00 | 8.00 | 0.9x | – |
