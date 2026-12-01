# d3-timer performance

Measured 2026-12-01. These are measurements, not universal latency guarantees.

## Method and optimization decision

The first native form directly translated upstream's intrusive singly linked
task queue, with double timestamps, O(1) stop/restart, cached now(), and no
per-frame task-list allocations in wake, poke, flush or nap. A frozen copy is
`test/support/baseline_timer.dart`. The baseline ran before trying alternative
callback dispatch forms: initial standalone macOS AOT medians were 2334.8 ns for
1,000 callbacks, 2.680 ns for cached now, 6.442 ns for restart and 9.182 ns for
stop/restart. Initial JIT values were 3546.9, 2.883, 5.465 and 7.646 ns.

Replacing the nullable callback invocation with a direct null-asserting call
did not give a consistent gain: Android release flush increased from 4708.0 to
5168.6 ns, Android Chrome Wasm from 2080.0 to 2410.1 ns, and Safari JS from
1600 to 1800 ns. Retaining a local timestamp during flush likewise produced
2652.6 ns in a standalone AOT probe, without an established improvement.
Both changes were rejected. The selected final implementation retains the
original linked traversal. No extra algorithmic speedup is claimed: baseline
and final runs execute equivalent scheduler logic. Differences below reflect
code layout, warm-up, browser timing precision and measurement variability.
This follows the porting flow rule to keep upstream structure without measured
benefit. The frozen twins remain regression tests of queue behavior.

Each workload warms once, then records nine batches and reports the median,
minimum and maximum. Flush uses 10,000 iterations per batch; other cases use
1,000,000. The queue contains 1,000 due timers. A callback increments a retained
sink. The host clock is fixed at 1000 ms, so these numbers isolate scheduler
CPU work, excluding host wake latency, allocation of new tasks and rendering.
The Node benchmark imports the actual pinned ES modules, with inert host
schedulers; the VM context used by reference traces is not timed.

Native builds use Flutter 3.50.0-0.4.pre / Dart 3.14.0-315.3.beta, `--release`.
Desktop hardware is Apple M3 Max, macOS 27.0.1 arm64. Mobile native targets are
the connected iPhone (iOS 27.3 arm64) and Pixel 8a (Android 17 arm64). Browser
builds use dart2js `-O4` and dart2wasm `-O2`. Mobile browser measurements are on
the Pixel. Firefox's coarse clock and desktop variability warrant caution with
small differences. Raw samples and user agents are committed under
`benchmarks/final/`; rejected experiment samples are under
`benchmarks/direct-call-experiment/`.

## Summary: flush 1,000 callbacks

| Target | Baseline flush, ns | Final flush, ns |
|---|---:|---:|
| macos release | 2337.1 | 2640.6 |
| ios release | 2965.8 | 2895.8 |
| android release | 5207.1 | 4649.3 |
| chrome js | 1630 | 1640 |
| chrome wasm | 1550 | 1510 |
| firefox js | 7300 | 5800 |
| firefox wasm | 2500 | 2800 |
| safari js | 1700 | 1600 |
| safari wasm | 1300 | 1300 |
| android-chrome js | 2919.9 | 2979.9 |
| android-chrome wasm | 2089.9 | 2070 |
| android-firefox js | 4800 | 4900 |
| android-firefox wasm | 2100 | 2100 |

## All workloads

| Target | Workload | Baseline median (min–max), ns | Final median (min–max), ns |
|---|---|---:|---:|
| macos release | flush.1000 | 2337.1 (2311.6–2359.7) | 2640.6 (2591.7–2705.9) |
| macos release | now.cached | 2.682 (2.605–2.707) | 2.683 (2.637–2.743) |
| macos release | restart | 6.505 (6.393–6.73) | 6.511 (6.241–6.594) |
| macos release | stop.restart | 9.526 (9.356–9.566) | 9.351 (9.226–9.413) |
| ios release | flush.1000 | 2965.8 (2922.2–3097.2) | 2895.8 (2887.6–3425.1) |
| ios release | now.cached | 2.761 (2.615–3.971) | 2.622 (2.509–2.667) |
| ios release | restart | 6.6 (6.598–6.725) | 5.729 (5.649–5.75) |
| ios release | stop.restart | 9.138 (9.134–9.318) | 8.181 (8.145–8.457) |
| android release | flush.1000 | 5207.1 (5182–5540.9) | 4649.3 (4542.7–4668.3) |
| android release | now.cached | 3.827 (3.746–3.869) | 4.245 (4.091–4.489) |
| android release | restart | 9.332 (9.303–9.397) | 9.745 (9.638–9.939) |
| android release | stop.restart | 13.569 (13.528–13.628) | 13.706 (13.591–13.995) |
| chrome js | flush.1000 | 1630 (1609.9–1670) | 1640 (1629.9–1650) |
| chrome js | now.cached | 4.5 (4.399–4.8) | 4.701 (4.5–5) |
| chrome js | restart | 5 (4.9–5.5) | 5.1 (4.9–6.2) |
| chrome js | stop.restart | 8.199 (7.301–8.5) | 8.4 (6.9–9.699) |
| chrome wasm | flush.1000 | 1550 (1500–1590) | 1510 (1500–1520.1) |
| chrome wasm | now.cached | 5 (5–5.1) | 5.101 (5–6.3) |
| chrome wasm | restart | 7.399 (7.3–7.601) | 7.7 (7.299–8.201) |
| chrome wasm | stop.restart | 9.4 (9.201–10.2) | 9.4 (8.9–10.1) |
| firefox js | flush.1000 | 7300 (5100–37100) | 5800 (5300–41300) |
| firefox js | now.cached | 18 (13–434) | 17 (15–393) |
| firefox js | restart | 81 (32–481) | 39 (31–299) |
| firefox js | stop.restart | 96 (50–743) | 46 (44–212) |
| firefox wasm | flush.1000 | 2500 (2200–38300) | 2800 (2300–26500) |
| firefox wasm | now.cached | 11 (10–130) | 11 (10–18) |
| firefox wasm | restart | 37 (22–176) | 24 (21–383) |
| firefox wasm | stop.restart | 30 (27–349) | 47 (33–597) |
| safari js | flush.1000 | 1700 (1600–2500) | 1600 (1500–1800) |
| safari js | now.cached | 3 (2–4) | 3 (2–4) |
| safari js | restart | 6 (5–10) | 5 (5–10) |
| safari js | stop.restart | 7 (7–7) | 7 (7–8) |
| safari wasm | flush.1000 | 1300 (1200–1300) | 1300 (1300–1300) |
| safari wasm | now.cached | 2 (2–3) | 2 (2–3) |
| safari wasm | restart | 5 (4–5) | 5 (5–5) |
| safari wasm | stop.restart | 6 (6–7) | 6 (6–7) |
| android-chrome js | flush.1000 | 2919.9 (2890–2990.1) | 2979.9 (2940–3010.1) |
| android-chrome js | now.cached | 5.701 (5.5–6.399) | 5.699 (5.599–7.5) |
| android-chrome js | restart | 14.301 (14.1–14.9) | 14.301 (14.1–14.5) |
| android-chrome js | stop.restart | 14.5 (14.399–15.9) | 14.6 (14.4–16.201) |
| android-chrome wasm | flush.1000 | 2089.9 (2069.9–2100) | 2070 (2060–2089.9) |
| android-chrome wasm | now.cached | 9.5 (9.199–9.599) | 9.5 (9.3–9.7) |
| android-chrome wasm | restart | 15.1 (14.801–15.2) | 15.099 (15–15.201) |
| android-chrome wasm | stop.restart | 19.8 (19.399–19.901) | 19.7 (19.699–19.8) |
| android-firefox js | flush.1000 | 4800 (4700–4900) | 4900 (4800–5000) |
| android-firefox js | now.cached | 10 (8–13) | 9 (9–13) |
| android-firefox js | restart | 22 (22–23) | 21 (21–24) |
| android-firefox js | stop.restart | 33 (32–34) | 32 (31–34) |
| android-firefox wasm | flush.1000 | 2100 (2000–2100) | 2100 (2000–2200) |
| android-firefox wasm | now.cached | 6 (5–7) | 6 (5–7) |
| android-firefox wasm | restart | 13 (13–14) | 13 (13–15) |
| android-firefox wasm | stop.restart | 19 (18–20) | 19 (18–19) |

## Pinned Node.js comparison

Node v24.22.1, V8 13.6.233.17-node.58, darwin-arm64 on the same desktop.
The mobile rows above are different hardware and should not be read as a
language-only comparison against desktop Node.

| Workload | Node median (min–max), ns |
|---|---:|
| flush.1000 | 4910.167 (4276.721–5877.642) |
| now.cached | 6.694 (4.849–8.26) |
| restart | 6.41 (5.181–18.24) |
| stop.restart | 6.528 (6.255–44.268) |

## Demo frame profile

The macOS profile build uses Flutter FrameTiming directly (no flutter_profile
or sleuth connector was available). After 60 warm-up frames, 239 steady-state
frames had build p95 **533 μs**, maximum **929 μs**; raster p95 **617 μs**,
maximum **1086 μs**; total-span p95 **1179 μs**, maximum **1762 μs**.
No steady-state build or raster sample exceeded 8 ms. One of 508 total samples,
including startup and warm-up, exceeded 8 ms. See `benchmarks/macos-frames.json`.
After fixing period changes to start a new interval at the current clock,
a second capture of 239 steady-state frames had build p95 **969 μs**, maximum
**2996 μs**; raster p95 **1608 μs**, maximum **2068 μs**; total-span p95
**2870 μs**, maximum **5190 μs**. Again, zero steady-state samples exceeded
8 ms; one of 533 total samples exceeded it during startup/warm-up. See
`benchmarks/macos-frames-final.json`. These captures were taken at different
times and are not a controlled comparison of the two pulse callback forms.
The measured display cadence was 60 Hz. This demonstrates headroom under an
8 ms CPU/raster budget, not a measured 120 Hz display or a zero-jank guarantee
on every device. Widget tests pump 240 frames at 8333 μs and observe zero page,
slider or button rebuilds; only the narrow numeric readout can rebuild.

The painter retains Paint, Path, Float64List elapsed values and Float32List
raw point buffers. Its paint method constructs no Dart drawing objects or
lists. The scheduler traversals allocate no lists. Host scheduling handles,
Flutter engine work and the throttled text updates are not claimed allocation
free. Timers stop on TickerMode deactivation and on disposal, with tests for
both the standalone page and combined-app navigation.
The period-change regression test advances a fake clock by one minute before
changing the slider period: the new interval waits for its new deadline instead
of replaying intervals from the animation's original epoch.

## Reproduce

Run these direct commands from the repository root with the pinned SDK:

```text
dart run packages/flutter_d3_timer_port/tool/bench/baseline_bench.dart
dart run packages/flutter_d3_timer_port/tool/bench/timer_bench.dart
dart compile exe packages/flutter_d3_timer_port/tool/bench/timer_bench.dart -o /tmp/timer-aot
/tmp/timer-aot
node packages/flutter_d3_timer_port/tool/bench/timer_bench.mjs
python3 packages/flutter_d3_timer_port/tool/bench/prepare_matrix.py /tmp/timer-web /tmp/timer-native-new --flutter /path/to/flutter
python3 packages/flutter_d3_timer_port/tool/bench/serve_matrix.py /tmp/timer-web
```

Open `http://127.0.0.1:8784/?label=chrome` (or firefox/safari); the page runs
baseline and final JS/Wasm batches and posts JSON to the local collector.
For a connected Android device, `adb reverse tcp:8784 tcp:8784` makes the same
page available in mobile Chrome and Firefox. From the prepared native harness,
run `flutter run --release -d macos`, or select the Android/iOS device ID.
On iOS, use `--dart-define=BENCH_HOST=<local-IP>`, or retrieve
`tmp/timer-results.json` from the app data container with devicectl. Signing
quota required reuse of an existing development benchmark identity; preparation
supports `--ios-bundle-id` for this. No production application was changed.

For frame profiling, copy the demo timer_page.dart and the
`profile_main.dart.template` into the native harness, add material_ui, and run
`flutter run --profile -d macos -t lib/profile_main.dart`. The template records
the raw FrameTiming samples after warm-up.

## Runtime identification

- **macos release**: `3.14.0-315.3.beta (beta) (Thu Oct 22 14:42:43 2026 -0700) on "macos_arm64"`
- **ios release**: `3.14.0-315.3.beta (beta) (Thu Oct 22 14:42:43 2026 -0700) on "ios_arm64"`
- **android release**: `3.14.0-315.3.beta (beta) (Thu Oct 22 14:42:43 2026 -0700) on "android_arm64"`
- **chrome js**: `Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36`
- **chrome wasm**: `Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36`
- **firefox js**: `Mozilla/5.0 (Macintosh; Intel Mac OS X 10.15; rv:161.0) Gecko/20100101 Firefox/161.0`
- **firefox wasm**: `Mozilla/5.0 (Macintosh; Intel Mac OS X 10.15; rv:161.0) Gecko/20100101 Firefox/161.0`
- **safari js**: `Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.0.1 Safari/605.1.15`
- **safari wasm**: `Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.0.1 Safari/605.1.15`
- **android-chrome js**: `Mozilla/5.0 (Linux; Android 10; K) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Mobile Safari/537.36`
- **android-chrome wasm**: `Mozilla/5.0 (Linux; Android 10; K) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Mobile Safari/537.36`
- **android-firefox js**: `Mozilla/5.0 (Android 17; Mobile; rv:160.0) Gecko/160.0 Firefox/160.0`
- **android-firefox wasm**: `Mozilla/5.0 (Android 17; Mobile; rv:160.0) Gecko/160.0 Firefox/160.0`
