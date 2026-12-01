# flutter_d3_transition_port

A fully typed native Dart port of **d3-transition 3.0.1**: the transition
scheduler of D3 for any Dart object, with no DOM and no JavaScript runtime.
Each lifecycle event and each eased tween value equals upstream d3-transition:
the tests run the same cases on the pinned sources in Node.js and compare the
traces.

```dart
import 'dart:typed_data';

import 'package:flutter_d3_ease_port/d3_ease.dart';
import 'package:flutter_d3_transition_port/d3_transition.dart';

final class Bar(final int index) with TransitionTarget;

Future<void> main() async {
  final bars = [for (var i = 0; i < 8; i++) Bar(i)];
  final heights = Float64List(bars.length);
  final grow = transition(bars)
      .delayBy((bar, i, _) => i * 40)
      .duration(600)
      .ease(easeBackOut.call)
      .tweenBuffer(
        'height',
        heights,
        slot: (bar, _, _) => bar.index,
        to: (bar, _, _) => 10.0 * (bar.index + 1),
      )
      .on('end', (event) => print('bar ${event.index} ended'));
  final shrink = grow.transition().tweenBuffer(
    'height',
    heights,
    slot: (bar, _, _) => bar.index,
    to: (_, _, _) => 0,
  );
  await shrink.end();
}
```

## The typed API

- `transition<T>(Iterable<T> targets, {String? name})` makes a
  `D3Transition<T>` of any Dart objects (`selection.transition(name)`). A
  target that mixes in `TransitionTarget` keeps its schedules in a field; each
  other target keeps them in an identity map. A null item of a nullable `T`
  has no schedule.
- The timing: `delay(ms)` and `delayBy((target, i, targets) => ms)`,
  `duration` and `durationBy`, `ease(EaseFunction)` and `easeVarying`. The
  getters of the first target are `delayGet()`, `durationGet()`, `easeGet()`,
  `tweenGet(name)` and `onGet(typenames)`. The default timing is a delay of 0,
  a duration of 250 ms and `easeCubicInOut`.
- The lifecycle: `on('start' | 'end' | 'interrupt' | 'cancel', listener)`,
  with an optional `.name` and several typenames separated by spaces. A
  listener gets a `TransitionEvent<T>`: the type, the target, its index and the
  targets. A schedule has one of the seven `TransitionState` values `created`,
  `scheduled`, `starting`, `started`, `running`, `ending` and `ended`.
- The tweens: `tween(name, (target, i, targets) => (t) { ... })` (a null
  factory removes it), `tweenValue`, and the typed forms of `attr`:
  `tweenOf<V>(name, get:, set:, to:, interpolate:)`, `tweenDouble` with
  `interpolateNumber` and `tweenColor` with `interpolateRgb` of
  d3-interpolate. `tweenBuffer` (`Float64List`) and `tweenArgb` (packed ARGB
  `Uint32List`) are flat channels: a tick writes them with no call and no
  allocation.
- Channels: transitions with different names run at the same time on the same
  target. A newer transition of the same name interrupts the running one and
  cancels an older pending one when it starts.
- Sequences: `transition()` makes the next transition of the same targets,
  which starts when this one ends on each target. `end()` returns a
  `Future<void>`; it completes with a `TransitionAbortedException` when a
  target is interrupted or cancelled. Call it before the transition runs.
- `active<T>(target, [name])` gives the running transition of a target, or
  null. `interrupt(target, [name])` and `interruptAll(targets, [name])` stop
  the transitions of a name. `transitionFrom(targets, source, {parentOf})`
  reselects the transition `source` on other targets, with the timing of a
  parent. `filter`, `merge`, `each`, `call`, `nodes`, `node`, `size` and
  `empty` keep their upstream forms.

## Flutter

`package:flutter_d3_transition_port/d3_transition.dart` imports no Flutter
library. `flutter_d3_transition_port.dart` adds two helpers:

- `TransitionVsync(this)` (on a `State` with a `TickerProvider`) installs the
  d3-timer clock of the page with `activate()`: its frames come from the vsync
  of the page. `deactivate()` restores the previous clock while the clock of
  the page is still installed. Interrupt the transitions of the page first:
  `setTimerClock` cancels each timer.
- `TransitionFrameNotifier` watches transitions (`notifier.watch(t)`) and
  notifies once in each frame while a watched target runs. Give it to
  `CustomPainter(repaint: notifier)` to repaint the flat buffers with no
  widget rebuild.

The Transition tab of the D3 demo moves 24 to 64 bars or circles with
staggered, chained and interrupted transitions in this way.

## Performance

Each schedule keeps its own d3-timer timer, as upstream, so the events keep
the upstream order. `tweenBuffer` and `tweenArgb` are flat channels: at the
start, each channel reads its slot and its two ends into a small object, and
each tick writes the buffer with no closure call and no allocation.

Milliseconds for 30 frames of two `tweenBuffer` channels and one `tweenArgb`
channel on 10,000 targets (`run.buffer`), 2026-12-01. The baseline is the
first port, with a closure for each tween. Upstream is d3-transition 3.0.1
with the closures of `attr` in the same JavaScript engine.

| Target | Baseline | Optimized | Upstream |
|---|---:|---:|---:|
| macOS release | 22.49 | 15.21 | – |
| iOS release | 14.29 | 11.62 | – |
| Android release | 33.66 | 29.00 | – |
| Chrome JS | 19.90 | 16.80 | 60.70 |
| Chrome Wasm | 17.80 | 13.30 | 60.70 |
| Firefox JS | 30 | 29 | 94 |
| Firefox Wasm | 23 | 19 | 94 |
| Safari JS | 12 | 13 | 41 |
| Safari Wasm | 25 | 25 | 41 |
| Android Chrome JS | 44.80 | 38.20 | 158.90 |
| Android Chrome Wasm | 58.30 | 46.50 | 158.90 |
| Android Firefox JS | 55 | 42 | 191 |
| Android Firefox Wasm | 47 | 36 | 191 |

The Transition tab of the D3 demo runs 64 marks with staggered, chained and
interrupted transitions at 120 Hz with a build p95 of 1.14 ms on macOS and
4.94 ms on a Pixel 8a: 0 of 658 and 0 of 708 frames take more than 8.3 ms,
and the controls build once.

The full figures, the method and each target are in
[doc/performance.md](https://github.com/artflutter/flutter_ports/blob/main/packages/flutter_d3_transition_port/doc/performance.md).

## Differences from upstream

A typed class replaces the prototype of d3-selection, the identity map
replaces the DOM property `node.__transition`, and the typed tweens replace
the DOM attributes, styles and text.
[doc/differences.md](https://github.com/artflutter/flutter_ports/blob/main/packages/flutter_d3_transition_port/doc/differences.md)
lists each difference.

## License

ISC, the license of d3-transition. Copyright 2010-2021 Mike Bostock.
