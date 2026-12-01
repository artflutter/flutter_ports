# D3 ADR 0039: Native forms of d3-transition

- Status: accepted (2026-12-01): its code and the tests of section Tests pass.
- Date: 2026-12-01
- Related: [D3 ADR 0007](0007-native-dart-forms.md), [D3 ADR 0008](0008-module-packages.md), [D3 ADR 0009](0009-native-spec-harness.md), [D3 ADR 0030](0030-timer-native-forms.md), [D3 ADR 0031](0031-ease-native-forms.md), [porting flow §2.15](../porting-flow.md#215-dom-layer-gate-7), [porting flow §2.16](../porting-flow.md#216-d3-transitions-prototype-patch-gate-7)

## Context

d3-transition 3.0.1 animates the elements of a d3-selection. It keeps the schedules of an
element in the DOM property `node.__transition`, adds `transition` and `interrupt` to
`selection.prototype` when it loads (`src/selection/index.js:5-6`), and writes DOM attributes,
styles and text in half of its sources. Its core is independent of the DOM: a schedule with seven
states on a d3-timer timer, named channels, staggered timing, tween factories, chained
transitions, `active`, `interrupt` and the promise of `end()`. A Dart program has no DOM and
cannot add members to a class at run time (porting flow §2.16). The Flutter port must animate
plain Dart objects and flat buffers at 60 or 120 frames a second with no `dynamic`, no
`Object?` in place of a generic, and no JavaScript runtime.

## Decision

1. The package `flutter_d3_transition_port` (D3 ADR 0008) has two libraries.
   `lib/d3_transition.dart` imports no Flutter library. `lib/flutter_d3_transition_port.dart`
   exports it with `TransitionVsync` and `TransitionFrameNotifier`. The package depends on the
   ports of d3-color, d3-dispatch, d3-ease, d3-interpolate and d3-timer, as upstream depends on
   these modules.
2. A target is any Dart object. `transition<T>(Iterable<T> targets, {String? name})` makes a
   `D3Transition<T>` (`selection.transition(name)`): its group is one `List<T>`, and a null item
   of a nullable `T` has no schedule. `transitionFrom(targets, source, {parentOf})` is
   `selection.transition(transition)`, with a `TransitionParentOf` function in place of
   `parentNode`. `interruptAll(targets, [name])` is `selection.interrupt(name)`. No member is
   added at run time: a selection port can give its selections an extension that calls these
   functions (option 1 of porting flow §2.16).
3. The schedules of a target live in an identity map of the library, the stand-in of
   `node.__transition`, ordered by id as the integer keys of `for...in`. A target with the mixin
   `TransitionTarget` keeps its table in a field; the lookup makes no hash. `transitionsOf` gives
   the read-only `TransitionSchedule<T>` views; `D3Transition.scheduleOf` gives one view.
4. `enum TransitionState { created, scheduled, starting, started, running, ending, ended }` holds
   the seven states of `schedule.js:7-13`. Each schedule keeps its own d3-timer timer, with the
   upstream callbacks `schedule`, `start`, `tick` and `stop` as methods, the deferral of the
   first tick to the end of the frame, and the deferral of a start while another transition of
   the same name has the state `started` (d3/d3-transition#54). A newer transition of the same
   name interrupts a running one and cancels an older pending one at its start. Transitions with
   another name run at the same time on the same target.
5. `delay`, `duration` and `ease` take one value; `delayBy`, `durationBy` and `easeVarying` take
   a `TransitionValue<T, V>`, `V Function(T target, int index, List<T> targets)`. The getters of
   the first target are `delayGet`, `durationGet`, `easeGet`, `tweenGet` and `onGet`. The default
   timing is a delay of 0, a duration of 250 ms and `easeCubicInOut` of the ease port. The upstream
   errors keep their texts as `StateError`s: `too late; already scheduled`, `too late; already
   running`, `transition not found` and `transition <id> not found`.
6. The events `start`, `end`, `interrupt` and `cancel` dispatch through a `Dispatch` of the
   dispatch port, shared copy-on-write between the schedules, as upstream. A listener gets one
   `TransitionEvent<T>`: the type, the target, the index and the targets. With no listener, a
   schedule has no dispatch and makes no event. `end()` returns a `Future<void>`: it completes
   when each target ends, completes at once with no target, and completes with a
   `TransitionAbortedException` at the first interrupt or cancel.
7. A tween is a `TweenFactory<T>`, `TweenFunction? Function(T target, int index, List<T>
   targets)`, with `TweenFunction = void Function(double t)`. `tweenValue` stores a value of each
   target. The typed forms of `attr` read the start value with a getter and make no tween for an
   equal end value: `tweenOf<V>` with the interpolator of the caller, `tweenDouble` with
   `interpolateNumber`, and `tweenColor` with `interpolateRgb` (`interpolate.js`). The DOM
   sources (`attr`, `attrTween`, `style`, `styleTween`, `text`, `textTween`, `remove`, `select`,
   `selectAll`, `selection/index.js`) are n/a; their spec cases skip as `n/a`.
8. Faster forms (porting flow §1.1): `tweenBuffer` and `tweenArgb` are flat channels. At the
   start, the schedule reads the slot, the start value and the end value of each channel into
   typed lists of the exact length, in a separate object; each tick writes the `Float64List` or
   the packed ARGB `Uint32List` in its own loop, with no call and no allocation. With function
   tweens, each tween runs in the order of the tweens; with none, the number channels run in order
   and then the ARGB channels in order. A number channel is `a * (1 - t) + b * t`, the value of
   `interpolateNumber`; each byte of an ARGB channel is the channel of `interpolateRgb` with the
   gamma 1, rounded and clamped as d3-color. A schedule with function tweens only keeps the
   upstream loop. Each schedule keeps its own timer and calls its easing as upstream: an inline
   `easeCubicInOut` had no measured gain. The figures are in
   `packages/flutter_d3_transition_port/doc/performance.md`.
9. The Flutter layer: `TransitionVsync` installs the d3-timer clock of one page with
   `setTimerClock`. Its frames come from a `FlutterTimerClock` on the vsync of the page while the
   page is active, and from its time source after that. Its times start at an epoch of their
   own, so `deactivate` restores the previous clock only while its clock is installed.
   `TransitionFrameNotifier` watches transitions and notifies once in each d3-timer frame while
   a watched target runs: a `CustomPainter` repaints with it, and no widget rebuilds.

## Rejected

- A DOM stand-in for d3-transition alone: the attributes and styles of a stand-in are strings,
  and the typed tweens of a Dart object do not need them. The DOM layer is the subject of porting
  flow §2.15 and of the selection port.
- One d3-timer timer for all the targets of a transition: with staggered delays, the start of a
  target and the tick of another target change their order against upstream. The traces of the
  reference cases then differ.
- `Expando` as the only schedule table: it does not take a string, a number or a record as its
  key. The identity map takes each object, and the slot of `TransitionTarget` is faster.
- `Map<String, Object?>` for the values of `tweenValue`: each read needs a cast. The reader keeps
  a typed map of its own.

## Consequences

- Each upstream case that does not use the DOM runs on the VM, in Chrome with JavaScript and in
  Chrome with WebAssembly, with the fake clock of d3-timer and no wall clock.
- A transition animates the flat buffers of a Flutter scene with no allocation in a tick, and a
  painter repaints from the frame notifier with no `setState`.
- A page that installs its clock must interrupt its transitions before it removes the clock:
  `setTimerClock` cancels each timer.

## Tests

- `packages/flutter_d3_transition_port/test/active_test.dart`
- `packages/flutter_d3_transition_port/test/error_test.dart`
- `packages/flutter_d3_transition_port/test/interrupt_test.dart`
- `packages/flutter_d3_transition_port/test/selection/interrupt_test.dart`
- `packages/flutter_d3_transition_port/test/selection/transition_test.dart`
- `packages/flutter_d3_transition_port/test/transition/` (the 28 files of `test/transition/`)
- `packages/flutter_d3_transition_port/test/upstream_test.dart`
- `packages/flutter_d3_transition_port/test/port/reference_test.dart`
- `packages/flutter_d3_transition_port/test/port/faster_forms_test.dart`
- `packages/flutter_d3_transition_port/test/port/typed_api_test.dart`
- `packages/flutter_d3_transition_port/test/port/transition_scene_test.dart`
- `apps/d3_demo/test/transition_page_test.dart`
