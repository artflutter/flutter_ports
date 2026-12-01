// Ported from d3-transition v3.0.1 src/transition/index.js (ISC, Mike Bostock).
// DIVERGES(d3-transition): adapt-transition-typed-api, D3 ADR 0039.
// The upstream fluent API returns this transition.
// ignore_for_file: avoid_returning_this

/// The transition scheduler of d3-transition 3.0.1 in native Dart.
///
/// The upstream module splits the methods of `Transition.prototype` into one
/// file each. Here each file is a part of this library: the class
/// [D3Transition] declares each method, and the part of the upstream file
/// holds its body. The schedule table of a target is an identity map, or the
/// slot of a [TransitionTarget], in place of the DOM property
/// `node.__transition`.
library;

import 'dart:async';
import 'dart:collection';
import 'dart:typed_data';

import 'package:flutter_d3_color_port/d3_color.dart';
import 'package:flutter_d3_dispatch_port/d3_dispatch.dart';
import 'package:flutter_d3_ease_port/d3_ease.dart';
import 'package:flutter_d3_interpolate_port/d3_interpolate.dart';
import 'package:flutter_d3_timer_port/d3_timer.dart';

part '../active.dart';
part '../interrupt.dart';
part '../selection/interrupt.dart';
part '../selection/transition.dart';
part 'delay.dart';
part 'duration.dart';
part 'ease.dart';
part 'easeVarying.dart';
part 'end.dart';
part 'filter.dart';
part 'interpolate.dart';
part 'merge.dart';
part 'on.dart';
part 'schedule.dart';
part 'transition.dart';
part 'tween.dart';

/// The function of one tween: it applies the eased time `t` to its target.
///
/// `t` is 0 at the start, 1 at the end, and can leave [0, 1] with an easing
/// such as `easeBackIn`. The last call of a transition that ends gives 1.
typedef TweenFunction = void Function(double t);

/// The factory of one tween (`transition.tween(name, value)`, tween.js:62).
///
/// The schedule calls it once for each target when the transition starts,
/// with the target, its index and the targets of the transition. It returns
/// the [TweenFunction] of the target, or null for no tween.
typedef TweenFactory<T> = TweenFunction? Function(
  T target,
  int index,
  List<T> targets,
);

/// A value for each target, as the function form of an upstream option
/// (`delay(function)`, `duration(function)`, `easeVarying(factory)`).
typedef TransitionValue<T, V> = V Function(
  T target,
  int index,
  List<T> targets,
);

/// A listener of the lifecycle events of a transition (`transition.on`).
typedef TransitionListener<T> = void Function(TransitionEvent<T> event);

/// The parent of a target, for the inherited timing of [transitionFrom].
///
/// Upstream walks `node.parentNode`; a Dart object has no parent, so the
/// caller gives this function. A null result ends the walk.
typedef TransitionParentOf = Object? Function(Object target);

/// The seven states of a schedule (schedule.js:7-13).
///
/// A schedule moves forward only: [created], [scheduled], [starting],
/// [started], [running], [ending] and [ended].
enum TransitionState() {
  /// schedule.js:7 `CREATED`: the schedule exists; its timing can change.
  created,

  /// schedule.js:8 `SCHEDULED`: the timer runs; the delay is fixed.
  scheduled,

  /// schedule.js:9 `STARTING`: the start event dispatches.
  starting,

  /// schedule.js:10 `STARTED`: the tweens are initialized; the first tick
  /// waits for the end of the frame.
  started,

  /// schedule.js:11 `RUNNING`: the tweens run at each frame.
  running,

  /// schedule.js:12 `ENDING`: the last tick and the end event.
  ending,

  /// schedule.js:13 `ENDED`: the schedule left its table.
  ended,
}

/// The four types of the lifecycle events (schedule.js:4).
enum TransitionEventType() {
  /// The transition starts on a target, before its tweens initialize.
  start,

  /// The transition ends on a target, after the last tween call with t = 1.
  end,

  /// A started transition stopped: a newer transition of the same name
  /// started, or [interrupt] stopped it.
  interrupt,

  /// A transition that did not start stopped.
  cancel,
}

/// One lifecycle event: the upstream listener arguments `this`, `d`, `i` and
/// `group` (schedule.js:85, 105, 132, interrupt.js:19).
final class TransitionEvent<T>(
  /// The event type.
  final TransitionEventType type,

  /// The target of the event, the upstream `this`.
  final T target,

  /// The index of the target in [targets].
  final int index,

  /// The targets of the transition that scheduled the target.
  final List<T> targets,
) {
  /// Creates the event [type] of [target].
  this;

  @override
  String toString() => 'TransitionEvent(${type.name}, $index)';
}

/// The error of the future of [D3Transition.end] when a target of the
/// transition is interrupted or cancelled (end.js:7).
final class TransitionAbortedException(
  /// [TransitionEventType.interrupt] or [TransitionEventType.cancel].
  final TransitionEventType type,
) implements Exception {
  /// Creates the error of the event [type].
  this;

  @override
  String toString() => 'TransitionAbortedException(${type.name})';
}

/// One named tween of a schedule (tween.js:42): its [name] and its
/// [value], the factory.
base class TransitionTween<T>(
  /// The name of the tween.
  final String name,

  /// The factory of the tween.
  final TweenFactory<T> value,
) {
  /// Creates the tween [name] with the factory [value].
  this;

  /// Whether the tween is a flat channel: a getter, so the start of a
  /// schedule makes no type test of a generic class.
  bool get _flat => false;
}

/// The fast schedule slot of a target class.
///
/// A target with this mixin keeps its schedule table in a field: the lookup
/// reads the field and makes no hash. Each other target keeps its table in
/// an identity map of the library. Both forms give the same results.
mixin TransitionTarget {
  _Schedules? _transitionTable;
}

int _id = 0;

/// index.js:35 `newId()`: the next transition id.
int _newId() => ++_id;

/// A transition: a group of targets with one id and one name (index.js:24).
///
/// Make one with [transition], [transitionFrom], [active] or
/// [D3Transition.transition]. Each method that sets an option returns this
/// transition, as upstream. A getter of the first target ends with `Get`:
/// [delayGet], [durationGet], [easeGet], [tweenGet] and [onGet].
final class D3Transition<T>._(
  final List<T> _group,

  /// The name of the transition, the upstream `_name`. Null is the default
  /// name.
  final String? name,

  /// The id of the transition, the upstream `_id`.
  final int id,
) extends Iterable<T> {
  /// The targets of the transition, the upstream `_groups[0]`.
  ///
  /// The list is the one that the callbacks get as their `targets`. A null
  /// item (with a nullable `T`) has no schedule.
  List<T> get targets => _group;

  /// index.js:56 `selection()`: the targets of the transition.
  List<T> selection() => _group;

  /// index.js:61 `nodes()`: the targets that are not null.
  List<T> nodes() => [for (final node in _group) ?node];

  /// index.js:62 `node()`: the first target that is not null, or null.
  T? node() {
    for (final node in _group) {
      if (node != null) return node;
    }
    return null;
  }

  /// index.js:63 `size()`: the count of the targets that are not null.
  int size() {
    var size = 0;
    for (final node in _group) {
      if (node != null) ++size;
    }
    return size;
  }

  /// index.js:64 `empty()`: whether no target is not null.
  bool empty() => node() == null;

  /// index.js:72 `[Symbol.iterator]`: the targets that are not null.
  @override
  Iterator<T> get iterator => _group.where((node) => node != null).iterator;

  /// index.js:65 `each(callback)`: calls [callback] for each target that is
  /// not null, in order.
  D3Transition<T> each(TransitionValue<T, void> callback) {
    final group = _group;
    for (var i = 0, n = group.length; i < n; ++i) {
      final node = group[i];
      if (node != null) callback(node, i, group);
    }
    return this;
  }

  /// index.js:59 `call(function)`: calls [function] with this transition and
  /// returns this transition.
  D3Transition<T> call(void Function(D3Transition<T> transition) function) {
    function(this);
    return this;
  }

  /// delay.js:15 `delay(value)`: sets the delay of each target to [value]
  /// milliseconds. It throws a [StateError] after a target was scheduled.
  D3Transition<T> delay(double value) => _delayConstant(this, value);

  /// delay.js:15 `delay(function)`: sets the delay of each target to the
  /// value of [value].
  D3Transition<T> delayBy(TransitionValue<T, double> value) =>
      _delayFunction(this, value);

  /// delay.js:22 `delay()`: the delay of the first target.
  double delayGet() => _get<T>(_first(), id).delay;

  /// duration.js:15 `duration(value)`: sets the duration of each target to
  /// [value] milliseconds. It throws a [StateError] after a target started.
  D3Transition<T> duration(double value) => _durationConstant(this, value);

  /// duration.js:15 `duration(function)`: sets the duration of each target
  /// to the value of [value].
  D3Transition<T> durationBy(TransitionValue<T, double> value) =>
      _durationFunction(this, value);

  /// duration.js:22 `duration()`: the duration of the first target.
  double durationGet() => _get<T>(_first(), id).duration;

  /// ease.js:10 `ease(value)`: sets the easing of each target.
  D3Transition<T> ease(EaseFunction value) => _easeConstant(this, value);

  /// easeVarying.js:11 `easeVarying(factory)`: sets the easing of each target
  /// to the easing that [factory] returns for it.
  D3Transition<T> easeVarying(TransitionValue<T, EaseFunction> factory) =>
      _easeVarying(this, factory);

  /// ease.js:15 `ease()`: the easing of the first target.
  EaseFunction easeGet() => _get<T>(_first(), id).ease;

  /// on.js:26 `on(typenames, listener)`: sets the listener of [typenames], a
  /// list of `start`, `end`, `interrupt` and `cancel` with an optional
  /// `.name`, separated by spaces. A null [listener] removes it.
  D3Transition<T> on(String typenames, [TransitionListener<T>? listener]) =>
      _on(this, typenames, listener);

  /// on.js:29 `on(typenames)`: the listener of the first target.
  TransitionListener<T>? onGet(String typenames) {
    final on = _get<T>(_first(), id).on;
    if (on != null) return on.onGet(typenames);
    // schedule.js:4: the empty listeners still check the typenames.
    _emptyOn.onGet(typenames);
    return null;
  }

  /// tween.js:62 `tween(name, value)`: sets the tween [name] of each target;
  /// a null [factory] removes it.
  D3Transition<T> tween(String name, TweenFactory<T>? factory) =>
      _tween(this, name, factory);

  /// tween.js:62 `tween(name)`: the factory of the tween [name] of the first
  /// target, or null.
  TweenFactory<T>? tweenGet(String name) => _tweenGet(this, name);

  /// tween.js:83 `tweenValue(transition, name, value)`: evaluates [value] for
  /// each target now and returns the reader of the stored values.
  ///
  /// It throws a [StateError] after a target started.
  V Function(T target) tweenValue<V>(
    String name,
    TransitionValue<T, V> value,
  ) => _tweenValue(this, name, value);

  /// The tween [name] that moves a value of type `V` from its current value
  /// to [to], with [interpolate] (the typed form of `attr(name, value)`).
  ///
  /// At the start of each target, the tween reads [get], evaluates [to] and
  /// makes no tween when both are `==`. Else it calls [set] with the
  /// interpolated value at each tick.
  D3Transition<T> tweenOf<V>(
    String name, {
    required V Function(T target) get,
    required void Function(T target, V value) set,
    required TransitionValue<T, V> to,
    required V Function(double t) Function(V a, V b) interpolate,
  }) => _tweenOf(this, name, get, set, to, interpolate);

  /// The tween [name] of a number, with `interpolateNumber` of
  /// d3-interpolate (interpolate.js:6).
  D3Transition<T> tweenDouble(
    String name, {
    required double Function(T target) get,
    required void Function(T target, double value) set,
    required TransitionValue<T, double> to,
  }) => _tweenDouble(this, name, get, set, to);

  /// The tween [name] of a color, with `interpolateRgb` of d3-interpolate
  /// (interpolate.js:7-8). [set] gets a new [Rgb] at each tick.
  D3Transition<T> tweenColor(
    String name, {
    required Color Function(T target) get,
    required void Function(T target, Rgb value) set,
    required TransitionValue<T, Color> to,
  }) => _tweenColor(this, name, get, set, to);

  /// The tween [name] of one item of [buffer], the item [slot] of each
  /// target, from its current value to [to].
  ///
  /// It gives the values of [tweenDouble], with no call and no allocation in
  /// a tick: the schedule writes the item in its own loop.
  D3Transition<T> tweenBuffer(
    String name,
    Float64List buffer, {
    required TransitionValue<T, int> slot,
    required TransitionValue<T, double> to,
  }) => _tweenBuffer(this, name, buffer, slot, to);

  /// The tween [name] of one packed ARGB color of [buffer], the item [slot]
  /// of each target, to the ARGB color [to].
  ///
  /// Each of the four bytes moves as a channel of `interpolateRgb` with the
  /// gamma 1 and rounds to the nearest byte, clamped to [0, 255]. The
  /// schedule writes the item in its own loop, with no allocation.
  D3Transition<T> tweenArgb(
    String name,
    Uint32List buffer, {
    required TransitionValue<T, int> slot,
    required TransitionValue<T, int> to,
  }) => _tweenArgb(this, name, buffer, slot, to);

  /// transition.js:4 `transition()`: a new transition of the same targets
  /// and name that starts when this transition ends on each target.
  D3Transition<T> transition() => _transitionTransition(this);

  /// filter.js:4 `filter(match)`: the transition of the targets for which
  /// [match] returns true, with the same id and name.
  D3Transition<T> filter(TransitionValue<T, bool> match) =>
      _filter(this, match);

  /// merge.js:3 `merge(other)`: this transition with each null target taken
  /// from [other]. It throws an [ArgumentError] for another id.
  D3Transition<T> merge(D3Transition<T> other) => _merge(this, other);

  /// end.js:3 `end()`: a future that completes when each target ends.
  ///
  /// It completes with a [TransitionAbortedException] when a target is
  /// interrupted or cancelled. It completes at once with no target.
  Future<void> end() => _end(this);

  /// The schedule of [target] for this transition, or null.
  TransitionSchedule<T>? scheduleOf(T target) {
    if (target == null) return null;
    final schedule = _tableOf(target)?.byId(id);
    return schedule == null ? null : schedule as _Schedule<T>;
  }

  Object _first() {
    final node = this.node();
    if (node == null) throw StateError('transition has no target');
    return node;
  }
}
