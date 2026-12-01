# flutter_d3_timer_port

Fully typed native Dart port of **d3-timer 3.0.1**, with synchronized frame
timers, drift-corrected intervals and one-shot timeouts. No JavaScript runtime.

```dart
import 'package:flutter_d3_timer_port/d3_timer.dart' as d3;

void main() {
  late d3.D3Timer animation;
  animation = d3.timer((double elapsed) {
    if (elapsed >= 1000) animation.stop();
  });
  d3.timeout((double elapsed) => print('Finished at $elapsed ms'), 1000);
}
```

`TimerCallback` is `void Function(double elapsed)`. `timer(callback, [delay,
time])`, `timeout(callback, [delay, time])` and `interval(callback, [delay,
time])` return `D3Timer`. `restart(callback, [delay, time])` preserves queued
priority; `stop()` is idempotent. `now()` returns frame-coalesced milliseconds.
`timerFlush()` synchronously invokes every eligible timer in scheduling order.
Timers created inside a callback can run at the end of the same flush.

The pure library imports no Flutter APIs and runs with Dart on VM, AOT,
JavaScript and WebAssembly. Its default `AsyncTimerClock` uses a monotonic
Stopwatch and dart:async alarms with a 17 ms fallback frame cadence.
The package declares Flutter as a dependency for its optional bridge.

For Flutter, import `flutter_d3_timer_port.dart`, construct
`FlutterTimerClock(vsync)`, and install it using `setTimerClock(clock)`.
It uses one Ticker for vsync frames. Keep the previous clock returned by the
setter; stop your timers and restore it before disposing the bridge. Stop
timers when a tab becomes inactive: muting a ticker alone does not cancel
long-delay alarms. Clock replacement stops **all** timers in the isolate.

For deterministic tests implement `TimerClock` (time, frame, alarm and periodic
probe) and `TimerHandle.cancel()`. Callbacks must be asynchronous and preserve
registration order at equal deadlines. A clock's timestamps must be finite and
monotonic; explicit timer times use that clock's epoch.

## Performance

The intrusive linked task queue has O(1) stop/restart and no per-frame task-list
allocation. Benchmarks report scheduler CPU work, excluding rendering and host
wake latency. Full platform results and commands are in
[doc/performance.md](doc/performance.md).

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

Pinned desktop Node.js flushes the same 1,000 callbacks in 4910.167 ns.
The baseline already had the required linked-queue optimizations; additional
variants showed no consistent gain and were rejected. Full samples and
measurement limits are in the performance report.

The interactive [demo](https://artflutter.github.io/flutter_ports/d3/beta/?tab=timer)
shows synchronized motion, adjustable pulses, a countdown and pause/restart/flush
controls. The painter reuses drawing buffers; readouts update separately.

See [parity](doc/parity.md), [native differences](doc/differences.md), and the
[upstream source](https://github.com/d3/d3-timer/tree/v3.0.1).

ISC license, upstream copyright Mike Bostock.
