# D3 ADR 0030: Native forms of d3-timer

- Status: accepted (2026-12-01): deterministic VM, Chrome JS and Wasm tests pass.
- Date: 2026-12-01
- Related: [D3 ADR 0007](0007-native-dart-forms.md), [D3 ADR 0008](0008-module-packages.md), [D3 ADR 0009](0009-native-spec-harness.md), [porting flow §2.14](../porting-flow.md#214-timers-and-frames)

## Context

d3-timer 3.0.1 synchronizes animations through one ordered task queue. Browser
frames, performance.now, setTimeout and setInterval are host services, not part
of Dart's core runtime. A deterministic host must drive the same queue on VM,
JavaScript and WebAssembly. ADR 0029 is occupied by d3-dispatch.

## Decision

1. `TimerCallback = void Function(double elapsed)`. `D3Timer()` creates a stopped
   timer. `restart(TimerCallback, [double delay = 0, double? time])` and `stop()`
   return void. `timer` and `timeout` take the same arguments and return D3Timer;
   `interval(TimerCallback, [double? delay, double? time])` also returns D3Timer.
   `now()` returns double milliseconds; `timerFlush()` returns void. Every public
   API is statically typed, with no dynamic, erased generic payload or JS runtime.
   Dart rejects invalid callbacks at compilation. Closures replace JS `this`.
2. The pure `d3_timer.dart` import closure uses only core Dart and dart:async.
   The optional `flutter_d3_timer_port.dart` adds FlutterTimerClock. The package
   declares the Flutter SDK dependency required by that bridge, as d3-shape does;
   the pure library still compiles and executes with the standalone Dart SDK.
3. TimerClock supplies a finite monotonic `double now()`, `requestFrame`, one-shot
   `schedule` and periodic `repeat`. Each registration returns a TimerHandle with
   idempotent cancel. Scheduling never calls back synchronously. Equal deadlines
   preserve registration order. AsyncTimerClock uses Stopwatch microseconds / 1000
   and dart:async.Timer, falling back to 17 ms frames. It does not promise vsync.
4. now caches one value until the next frame, including a valid value of zero.
   Every callback in a wake sees the same timestamp. A 1000 ms probe preserves
   upstream clock-skew correction when frame delivery is suspended. Long delays
   use alarms after a consolidation frame, with the upstream 24 ms threshold.
   Raw time is monotonic; apparent animation time excludes detected suspension.
   Explicit time values belong to the currently installed clock's epoch.
5. setTimerClock returns the previous host, cancels registrations, stops and
   detaches queued tasks, and resets the epoch/cache. It rejects replacement
   during flush. Existing timer objects may restart on the new host. This hook
   owns the isolate-wide queue; independent consumers must coordinate ownership.
6. FlutterTimerClock queues one-shot requests on a single Ticker from a
   TickerProvider. The ticker stops when its queue empties. Alarm/probe timing
   delegates to the injected time source (AsyncTimerClock by default). Owners
   stop application timers on tab deactivation, restore the previous clock,
   and dispose the bridge. TickerMode does not cancel timeout alarms by itself.
7. Preserve upstream's intrusive singly linked queue and double timestamps.
   stop and restart are O(1); nap unlinks stopped nodes once per wake. Flush,
   wake, poke and nap allocate no per-frame task list. Tasks appended during
   flush run at its end if eligible. Restart keeps priority until unlinking.
   Nested flush is supported. finally restores guards on exceptions, including
   direct synchronous flush. An interval subclass replaces JS method mutation,
   preserving upstream accumulated-delay semantics even across restart.
8. The demo paints from a ChangeNotifier through CustomPainter(repaint:) inside
   RepaintBoundary. Numeric text has its own throttled ValueListenableBuilder.
   Paint, Path, Float64List elapsed storage and Float32List canvas points are
   retained. No animation callback calls setState or constructs a widget.

## Tests and measurements

All 42 upstream case names remain in their five mapped files. FakeClock replaces
wall-clock sleeps and global host monkey-patching. JS callback-validation cases
exercise the typed contract, supplemented by negative analyzer tests; context
cases exercise lexical callbacks. Observable reappend order checks private-link
cleanup. Seeded pinned Node traces cover timer/timeout/interval restart and stop.
Frozen baseline twins cover queue order and host scheduling. Lifecycle tests cover
zero cache values, exceptions, replacement, dormant deadlines and 120 Hz frames.
The demo has frame rebuild and tab-lifecycle tests. Measured platform coverage
and limitations belong in flutter_d3_timer_port/doc/performance.md.
