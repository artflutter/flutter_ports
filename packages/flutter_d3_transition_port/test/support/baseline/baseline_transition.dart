// Original code, not ported from d3-transition: the frozen first port.
// The upstream fluent API returns this transition.
// ignore_for_file: avoid_returning_this

/// The first port of d3-transition 3.0.1, frozen before the faster forms
/// (D3 ADR 0039): the baseline of the benchmarks and of the twin tests.
/// The public API is the API of the package.
library;

import 'dart:async';
import 'dart:collection';
import 'dart:typed_data';

import 'package:flutter_d3_color_port/d3_color.dart';
import 'package:flutter_d3_dispatch_port/d3_dispatch.dart';
import 'package:flutter_d3_ease_port/d3_ease.dart';
import 'package:flutter_d3_interpolate_port/d3_interpolate.dart';
import 'package:flutter_d3_timer_port/d3_timer.dart';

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

/// schedule.js:4 `emptyOn`: the event types, for the check of a typename.
final Dispatch<TransitionEvent<Object?>> _emptyOn = Dispatch(_eventTypes);

const List<String> _eventTypes = ['start', 'end', 'cancel', 'interrupt'];

/// The timing of a new schedule (selection/transition.js:6-11).
typedef _Timing = ({
  double time,
  double delay,
  double duration,
  EaseFunction ease,
});

/// The read-only view of one schedule, the upstream `node.__transition[id]`.
abstract interface class TransitionSchedule<T>() {
  /// The id of the transition.
  int get id;

  /// The name of the transition.
  String? get name;

  /// The index of [target] in [targets].
  int get index;

  /// The targets of the transition that made the schedule.
  List<T> get targets;

  /// The target of the schedule.
  T get target;

  /// The state of the schedule.
  TransitionState get state;

  /// The reference time of the delay, in the milliseconds of `now()`.
  double get time;

  /// The delay in milliseconds after [time].
  double get delay;

  /// The duration in milliseconds.
  double get duration;

  /// The easing.
  EaseFunction get ease;

  /// The tweens, shared between the schedules with the same tweens.
  List<TransitionTween<T>> get tween;

  /// The listeners, shared between the schedules with the same listeners,
  /// or null with no listener.
  Dispatch<TransitionEvent<T>>? get on;

  /// Whether the d3-timer timer of the schedule has a callback.
  bool get timerActive;
}

/// The schedule table of one target: its schedules in the order of their
/// ids, as `for (i in node.__transition)` reads the integer keys.
final class _Schedules() {
  final List<_Schedule<Object?>> items = [];

  _Schedule<Object?>? byId(int id) {
    final items = this.items;
    for (var i = 0, n = items.length; i < n; ++i) {
      final schedule = items[i];
      if (schedule.id == id) return schedule;
    }
    return null;
  }

  void add(_Schedule<Object?> schedule) {
    var i = items.length;
    while (i > 0 && items[i - 1].id > schedule.id) {
      --i;
    }
    items.insert(i, schedule);
    schedule._inTable = true;
  }

  void remove(_Schedule<Object?> schedule) {
    if (!schedule._inTable) return;
    schedule._inTable = false;
    items.remove(schedule);
  }

  /// The schedules for an index loop whose listeners can change the table:
  /// the table itself with one schedule (the loop reads it before a
  /// listener runs), else a copy.
  List<_Schedule<Object?>> snapshot() =>
      items.length < 2 ? items : List.of(items);
}

final HashMap<Object, _Schedules> _tables = HashMap.identity();

_Schedules? _tableOf(Object node) =>
    node is TransitionTarget ? node._transitionTable : _tables[node];

void _setTableOf(Object node, _Schedules? table) {
  if (node is TransitionTarget) {
    node._transitionTable = table;
  } else if (table == null) {
    _tables.remove(node);
  } else {
    _tables[node] = table;
  }
}

/// The schedules of [target], or null when it has none (the upstream
/// `node.__transition`, which is undefined then).
List<TransitionSchedule<Object?>>? transitionsOf(Object target) {
  final table = _tableOf(target);
  return table == null ? null : UnmodifiableListView(table.items);
}

/// schedule.js:15 the default export: schedules [target] for the
/// transition [id], unless it has a schedule for [id].
void _schedule<T>(
  Object node,
  T target,
  String? name,
  int id,
  int index,
  List<T> group,
  _Timing timing,
) {
  var schedules = _tableOf(node);
  if (schedules == null) {
    _setTableOf(node, schedules = _Schedules());
  } else if (schedules.byId(id) != null) {
    return;
  }
  _create(
    node,
    schedules,
    _Schedule<T>(
      node,
      target,
      name,
      id,
      index,
      group,
      timing.time,
      timing.delay,
      timing.duration,
      timing.ease,
    ),
  );
}

/// schedule.js:33 `init(node, id)`: the schedule before it is scheduled.
_Schedule<T> _init<T>(Object node, int id) {
  final schedule = _get<T>(node, id);
  if (schedule.state.index > TransitionState.created.index) {
    throw StateError('too late; already scheduled');
  }
  return schedule;
}

/// schedule.js:39 `set(node, id)`: the schedule before it runs.
_Schedule<T> _set<T>(Object node, int id) {
  final schedule = _get<T>(node, id);
  if (schedule.state.index > TransitionState.started.index) {
    throw StateError('too late; already running');
  }
  return schedule;
}

/// schedule.js:45 `get(node, id)`: the schedule of [node] for [id].
_Schedule<T> _get<T>(Object node, int id) {
  final schedule = _tableOf(node)?.byId(id);
  if (schedule == null) throw StateError('transition not found');
  return schedule as _Schedule<T>;
}

/// schedule.js:51 `create(node, id, self)`: adds [self] to [schedules] and
/// starts its timer.
void _create<T>(Object node, _Schedules schedules, _Schedule<T> self) {
  self._schedules = schedules;
  schedules.add(self);
  // Initialize the self timer when the transition is created. The actual
  // delay is not known until the first callback.
  self.timer = timer(self._schedule, 0, self.time);
  self._timerActive = true;
}

/// One schedule: the object `self` of schedule.js:20-31 and the closures of
/// `create` (schedule.js:51-152) as methods.
final class _Schedule<T>(
  final Object node,
  @override final T target,
  @override final String? name,
  @override final int id,
  @override final int index,
  @override final List<T> targets,
  @override var double time,
  @override var double delay,
  @override var double duration,
  @override var EaseFunction ease,
) implements TransitionSchedule<T> {
  @override
  Dispatch<TransitionEvent<T>>? on;

  @override
  List<TransitionTween<T>> tween = const <TransitionTween<Never>>[];

  @override
  TransitionState state = TransitionState.created;

  late final D3Timer timer;
  late final _Schedules _schedules;
  bool _inTable = false;
  bool _timerActive = false;

  /// The tween functions of the running schedule (schedule.js:52 `tween`).
  List<TweenFunction> _tweens = const [];

  @override
  bool get timerActive => _timerActive;

  void _restart(TimerCallback callback, double delay, double? time) {
    timer.restart(callback, delay, time);
    _timerActive = true;
  }

  void _stopTimer() {
    timer.stop();
    _timerActive = false;
  }

  void _emit(TransitionEventType type) {
    final on = this.on;
    if (on != null) {
      on.call(type.name, TransitionEvent<T>(type, target, index, targets));
    }
  }

  /// schedule.js:60 `schedule(elapsed)`.
  void _schedule(double elapsed) {
    state = TransitionState.scheduled;
    _restart(_start, delay, time);

    // If the elapsed delay is less than our first sleep, start immediately.
    if (delay <= elapsed) _start(elapsed - delay);
  }

  /// schedule.js:68 `start(elapsed)`.
  void _start(double elapsed) {
    // If the state is not SCHEDULED, then we previously errored on start.
    if (state != TransitionState.scheduled) {
      _stop();
      return;
    }

    final items = _schedules.snapshot();
    for (var i = 0, n = items.length; i < n; ++i) {
      final o = items[i];
      if (!o._inTable || o.name != name) continue;

      // While this element already has a starting transition during this
      // frame, defer starting an interrupting transition until that
      // transition has a chance to tick (and possibly end); see
      // d3/d3-transition#54!
      if (o.state == TransitionState.started) {
        timeout(_start);
        return;
      }

      // Interrupt the active transition, if any.
      if (o.state == TransitionState.running) {
        o
          ..state = TransitionState.ended
          .._stopTimer()
          .._emit(TransitionEventType.interrupt);
        _schedules.remove(o);
      }
      // Cancel any pre-empted transitions.
      else if (o.id < id) {
        o
          ..state = TransitionState.ended
          .._stopTimer()
          .._emit(TransitionEventType.cancel);
        _schedules.remove(o);
      }
    }

    // Defer the first tick to end of the current frame; see d3/d3#1576.
    // The transition may be canceled after start and before the first tick.
    // This must be scheduled before the start event; see
    // d3/d3-transition#16! Assuming this is successful, subsequent callbacks
    // go straight to tick.
    timeout((_) {
      if (state == TransitionState.started) {
        state = TransitionState.running;
        _restart(_tick, delay, time);
        _tick(elapsed);
      }
    });

    // Dispatch the start event. This must be done before the tween are
    // initialized.
    state = TransitionState.starting;
    _emit(TransitionEventType.start);
    if (state != TransitionState.starting) return; // interrupted
    state = TransitionState.started;

    // Initialize the tween, deleting null tween.
    final specs = tween;
    final active = _tweens = <TweenFunction>[];
    for (var i = 0, n = specs.length; i < n; ++i) {
      final o = specs[i].value(target, index, targets);
      if (o != null) active.add(o);
    }
  }

  /// schedule.js:121 `tick(elapsed)`.
  void _tick(double elapsed) {
    final double t;
    if (elapsed < duration) {
      t = ease(elapsed / duration);
    } else {
      _restart(_stopCallback, 0, null);
      state = TransitionState.ending;
      t = 1;
    }
    final tweens = _tweens;
    for (var i = 0, n = tweens.length; i < n; ++i) {
      tweens[i](t);
    }

    // Dispatch the end event.
    if (state == TransitionState.ending) {
      _emit(TransitionEventType.end);
      _stop();
    }
  }

  void _stopCallback(double elapsed) => _stop();

  /// schedule.js:144 `stop()`.
  void _stop() {
    state = TransitionState.ended;
    _stopTimer();
    _schedules.remove(this);
    if (_schedules.items.isNotEmpty) return;
    _setTableOf(node, null);
  }
}

/// active.js:6 the default export: the active transition of [target] with
/// the name [name], or null.
///
/// A transition is active on a target from its start event to its end: its
/// state is after [TransitionState.scheduled]. The result has the one target
/// [target] and the id of the schedule.
D3Transition<T>? active<T>(T target, [String? name]) {
  if (target == null) return null;
  final schedules = _tableOf(target);
  if (schedules != null) {
    for (final schedule in schedules.items) {
      if (schedule.state.index > TransitionState.scheduled.index &&
          schedule.name == name) {
        return D3Transition<T>._(
          List<T>.unmodifiable([target]),
          name,
          schedule.id,
        );
      }
    }
  }
  return null;
}

/// interrupt.js:3 the default export: stops each transition of [target] with
/// the name [name].
///
/// A transition that runs gets the event `interrupt`; a transition that did
/// not start gets the event `cancel`. Each one leaves the table of the
/// target at once.
void interrupt(Object target, [String? name]) {
  final schedules = _tableOf(target);
  if (schedules == null) return;
  var empty = true;

  final items = schedules.snapshot();
  for (var i = 0, n = items.length; i < n; ++i) {
    final schedule = items[i];
    if (!schedule._inTable) continue;
    if (schedule.name != name) {
      empty = false;
      continue;
    }
    final state = schedule.state.index;
    final active =
        state > TransitionState.starting.index &&
        state < TransitionState.ending.index;
    schedule
      ..state = TransitionState.ended
      .._stopTimer()
      .._emit(
        active ? TransitionEventType.interrupt : TransitionEventType.cancel,
      );
    schedules.remove(schedule);
  }

  if (empty) _setTableOf(target, null);
}

/// selection/interrupt.js:3 `selection.interrupt(name)`: calls [interrupt]
/// with [name] for each target of [targets] that is not null, and returns
/// [targets].
I interruptAll<I extends Iterable<Object?>>(I targets, [String? name]) {
  for (final target in targets) {
    if (target != null) interrupt(target, name);
  }
  return targets;
}

/// selection/transition.js:6 `defaultTiming`: a delay of 0, a duration of
/// 250 ms and `easeCubicInOut`. The time is `now()` of the creation.
_Timing _defaultTiming() =>
    (time: now(), delay: 0, duration: 250, ease: easeCubicInOut);

/// selection/transition.js:13 `inherit(node, id)`: the schedule [id] of
/// [node] or of its nearest parent.
_Timing _inherit(Object node, int id, TransitionParentOf? parentOf) {
  Object? current = node;
  while (true) {
    final schedule = _tableOf(current!)?.byId(id);
    if (schedule != null) {
      return (
        time: schedule.time,
        delay: schedule.delay,
        duration: schedule.duration,
        ease: schedule.ease,
      );
    }
    current = parentOf?.call(current);
    if (current == null) throw StateError('transition $id not found');
  }
}

/// selection/transition.js:23 `selection.transition(name)`: a new
/// transition of [targets] with the name [name].
///
/// Each target that is not null gets a schedule with the default timing.
/// A target can be any Dart object; a [TransitionTarget] finds its
/// schedules faster.
D3Transition<T> transition<T>(Iterable<T> targets, {String? name}) {
  final id = _newId();
  final timing = _defaultTiming();
  final group = List<T>.unmodifiable(targets);
  for (var i = 0, n = group.length; i < n; ++i) {
    final node = group[i];
    if (node != null) _schedule(node, node, name, id, i, group, timing);
  }
  return D3Transition<T>._(group, name, id);
}

/// selection/transition.js:27 `selection.transition(transition)`: the
/// transition [source] on [targets], with its id and its name.
///
/// A target with no schedule of [source] gets a schedule with the timing of
/// the schedule of its nearest parent ([parentOf]). It throws a
/// [StateError] when no parent has one.
D3Transition<T> transitionFrom<T>(
  Iterable<T> targets,
  D3Transition<Object?> source, {
  TransitionParentOf? parentOf,
}) {
  final id = source.id;
  final name = source.name;
  final group = List<T>.unmodifiable(targets);
  for (var i = 0, n = group.length; i < n; ++i) {
    final node = group[i];
    if (node != null) {
      _schedule(node, node, name, id, i, group, _inherit(node, id, parentOf));
    }
  }
  return D3Transition<T>._(group, name, id);
}

/// delay.js:3 `delayFunction(id, value)`.
D3Transition<T> _delayFunction<T>(
  D3Transition<T> transition,
  TransitionValue<T, double> value,
) {
  final id = transition.id;
  final group = transition._group;
  for (var i = 0, n = group.length; i < n; ++i) {
    final node = group[i];
    if (node != null) _init<T>(node, id).delay = value(node, i, group);
  }
  return transition;
}

/// delay.js:9 `delayConstant(id, value)`.
D3Transition<T> _delayConstant<T>(D3Transition<T> transition, double value) {
  final id = transition.id;
  for (final node in transition._group) {
    if (node != null) _init<T>(node, id).delay = value;
  }
  return transition;
}

/// duration.js:3 `durationFunction(id, value)`.
D3Transition<T> _durationFunction<T>(
  D3Transition<T> transition,
  TransitionValue<T, double> value,
) {
  final id = transition.id;
  final group = transition._group;
  for (var i = 0, n = group.length; i < n; ++i) {
    final node = group[i];
    if (node != null) _set<T>(node, id).duration = value(node, i, group);
  }
  return transition;
}

/// duration.js:9 `durationConstant(id, value)`.
D3Transition<T> _durationConstant<T>(D3Transition<T> transition, double value) {
  final id = transition.id;
  for (final node in transition._group) {
    if (node != null) _set<T>(node, id).duration = value;
  }
  return transition;
}

/// ease.js:3 `easeConstant(id, value)`. The type of [value] replaces the
/// check `typeof value !== "function"`.
D3Transition<T> _easeConstant<T>(
  D3Transition<T> transition,
  EaseFunction value,
) {
  final id = transition.id;
  for (final node in transition._group) {
    if (node != null) _set<T>(node, id).ease = value;
  }
  return transition;
}

/// easeVarying.js:3 `easeVarying(id, value)`: the factory runs first, then
/// the schedule takes its easing.
D3Transition<T> _easeVarying<T>(
  D3Transition<T> transition,
  TransitionValue<T, EaseFunction> value,
) {
  final id = transition.id;
  final group = transition._group;
  for (var i = 0, n = group.length; i < n; ++i) {
    final node = group[i];
    if (node != null) {
      final v = value(node, i, group);
      _set<T>(node, id).ease = v;
    }
  }
  return transition;
}

int _endName = 0;

/// end.js:3 the default export: a future of the end of each target.
///
/// Upstream pushes listeners with no name into the copied dispatch. Here the
/// listeners take a namespace of their own, so `on(type)` does not read
/// them and `on(type, listener)` does not replace them.
Future<void> _end<T>(D3Transition<T> transition) {
  final id = transition.id;
  var size = transition.size();
  final completer = Completer<void>();
  final namespace = '.__end${++_endName}';

  void cancel(TransitionEvent<T> event) {
    if (!completer.isCompleted) {
      completer.completeError(TransitionAbortedException(event.type));
    }
  }

  void end(TransitionEvent<T> event) {
    if (--size == 0 && !completer.isCompleted) completer.complete();
  }

  Dispatch<TransitionEvent<T>>? on0;
  late Dispatch<TransitionEvent<T>> on1;
  var first = true;
  for (final node in transition._group) {
    if (node == null) continue;
    final schedule = _set<T>(node, id);
    final on = schedule.on;

    // If this node shared a dispatch with the previous node, just assign the
    // updated shared dispatch and we’re done! Otherwise, copy-on-write.
    if (first || !identical(on, on0)) {
      first = false;
      on0 = on;
      on1 = (on?.copy() ?? Dispatch<TransitionEvent<T>>(_eventTypes))
        ..on('cancel$namespace interrupt$namespace', cancel)
        ..on('end$namespace', end);
    }

    schedule.on = on1;
  }

  // The selection was empty, resolve end immediately.
  if (size == 0) completer.complete();
  return completer.future;
}

/// filter.js:4 the default export. A selector string has no Dart form: the
/// match is a function.
D3Transition<T> _filter<T>(
  D3Transition<T> transition,
  TransitionValue<T, bool> match,
) {
  final group = transition._group;
  final subgroup = <T>[];
  for (var i = 0, n = group.length; i < n; ++i) {
    final node = group[i];
    if (node != null && match(node, i, group)) subgroup.add(node);
  }
  return D3Transition<T>._(
    List<T>.unmodifiable(subgroup),
    transition.name,
    transition.id,
  );
}

/// interpolate.js:6 the number branch, `interpolateNumber(a, b)(t)` of
/// d3-interpolate: `a * (1 - t) + b * t`.
double _number(double a, double b, double t) => a * (1 - t) + b * t;

/// interpolate.js:7-8 the color branch, `interpolateRgb(a, b)` of
/// d3-interpolate. The string branch has no typed form.
Rgb Function(double t) _color(Color a, Color b) => interpolateRgb(a, b);

/// One byte channel of [_argb]: `x + t * (y - x)` as the channels of
/// `interpolateRgb` with the gamma 1, rounded as `Math.round` and clamped
/// as the `clampi` of d3-color.
int _channel(int x, int y, double t) {
  final v = x + t * (y - x);
  return v <= 0 ? 0 : (v >= 255 ? 255 : (v + 0.5).floor());
}

/// The packed ARGB color between [a] and [b] at [t].
int _argb(int a, int b, double t) =>
    _channel(a >>> 24, b >>> 24, t) << 24 |
    _channel(a >> 16 & 255, b >> 16 & 255, t) << 16 |
    _channel(a >> 8 & 255, b >> 8 & 255, t) << 8 |
    _channel(a & 255, b & 255, t);

/// merge.js:3 the default export: each null target of [transition] takes
/// the target of [other] at its index.
D3Transition<T> _merge<T>(D3Transition<T> transition, D3Transition<T> other) {
  if (other.id != transition.id) {
    throw ArgumentError('the transitions have different ids');
  }
  final group0 = transition._group;
  final group1 = other._group;
  final merge = <T>[
    for (var i = 0, n = group0.length; i < n; ++i)
      if (i < group1.length) group0[i] ?? group1[i] else group0[i],
  ];
  return D3Transition<T>._(
    List<T>.unmodifiable(merge),
    transition.name,
    transition.id,
  );
}

final RegExp _space = RegExp(r'\s+');

/// on.js:3 `start(name)`: whether each typename of [name] is `start`, or has
/// no type.
bool _start(String name) {
  for (var t in name.trim().split(_space)) {
    final i = t.indexOf('.');
    if (i >= 0) t = t.substring(0, i);
    if (t.isNotEmpty && t != 'start') return false;
  }
  return true;
}

/// on.js:11 `onFunction(id, name, listener)`: a start listener needs a
/// schedule that is not scheduled yet; another one, a schedule that does not
/// run yet.
D3Transition<T> _on<T>(
  D3Transition<T> transition,
  String name,
  TransitionListener<T>? listener,
) {
  final id = transition.id;
  final start = _start(name);
  Dispatch<TransitionEvent<T>>? on0;
  late Dispatch<TransitionEvent<T>> on1;
  var first = true;
  for (final node in transition._group) {
    if (node == null) continue;
    final schedule = start ? _init<T>(node, id) : _set<T>(node, id);
    final on = schedule.on;

    // If this node shared a dispatch with the previous node, just assign the
    // updated shared dispatch and we’re done! Otherwise, copy-on-write.
    if (first || !identical(on, on0)) {
      first = false;
      on0 = on;
      on1 = (on?.copy() ?? Dispatch<TransitionEvent<T>>(_eventTypes))
        ..on(name, listener);
    }

    schedule.on = on1;
  }
  return transition;
}

/// transition.js:4 the default export: each target gets a schedule that
/// starts at the end of its schedule of [transition], with its duration and
/// its easing and no delay.
D3Transition<T> _transitionTransition<T>(D3Transition<T> transition) {
  final name = transition.name;
  final id0 = transition.id;
  final id1 = _newId();
  final group = transition._group;

  for (var i = 0, n = group.length; i < n; ++i) {
    final node = group[i];
    if (node != null) {
      final inherit = _get<T>(node, id0);
      _schedule(node, node, name, id1, i, group, (
        time: inherit.time + inherit.delay + inherit.duration,
        delay: 0,
        duration: inherit.duration,
        ease: inherit.ease,
      ));
    }
  }

  return D3Transition<T>._(group, name, id1);
}

/// tween.js:3 `tweenRemove(id, name)`: copy-on-write removal of the tween
/// [name] of each schedule.
D3Transition<T> _tweenRemove<T>(D3Transition<T> transition, String name) {
  final id = transition.id;
  List<TransitionTween<T>>? tween0;
  late List<TransitionTween<T>> tween1;
  var first = true;
  for (final node in transition._group) {
    if (node == null) continue;
    final schedule = _set<T>(node, id);
    final tween = schedule.tween;

    // If this node shared tween with the previous node, just assign the
    // updated shared tween and we’re done! Otherwise, copy-on-write.
    if (first || !identical(tween, tween0)) {
      first = false;
      tween1 = tween0 = tween;
      for (var i = 0, n = tween.length; i < n; ++i) {
        if (tween[i].name == name) {
          tween1 = List<TransitionTween<T>>.unmodifiable(
            List<TransitionTween<T>>.of(tween)..removeAt(i),
          );
          break;
        }
      }
    }

    schedule.tween = tween1;
  }
  return transition;
}

/// tween.js:27 `tweenFunction(id, name, value)`: copy-on-write replacement
/// or addition of the tween [t] in each schedule.
D3Transition<T> _tweenFunction<T>(
  D3Transition<T> transition,
  TransitionTween<T> t,
) {
  final id = transition.id;
  final name = t.name;
  List<TransitionTween<T>>? tween0;
  late List<TransitionTween<T>> tween1;
  var first = true;
  for (final node in transition._group) {
    if (node == null) continue;
    final schedule = _set<T>(node, id);
    final tween = schedule.tween;

    // If this node shared tween with the previous node, just assign the
    // updated shared tween and we’re done! Otherwise, copy-on-write.
    if (first || !identical(tween, tween0)) {
      first = false;
      tween0 = tween;
      final copy = List<TransitionTween<T>>.of(tween);
      var i = 0;
      final n = copy.length;
      for (; i < n; ++i) {
        if (copy[i].name == name) {
          copy[i] = t;
          break;
        }
      }
      if (i == n) copy.add(t);
      tween1 = List<TransitionTween<T>>.unmodifiable(copy);
    }

    schedule.tween = tween1;
  }
  return transition;
}

/// tween.js:52 the default export with a value: sets or removes the tween.
D3Transition<T> _tween<T>(
  D3Transition<T> transition,
  String name,
  TweenFactory<T>? value,
) => value == null
    ? _tweenRemove(transition, name)
    : _tweenFunction(transition, TransitionTween<T>(name, value));

/// tween.js:57 the default export with no value: the factory of the tween
/// [name] of the first target.
TweenFactory<T>? _tweenGet<T>(D3Transition<T> transition, String name) {
  final tween = _get<T>(transition._first(), transition.id).tween;
  for (var i = 0, n = tween.length; i < n; ++i) {
    final t = tween[i];
    if (t.name == name) return t.value;
  }
  return null;
}

final class _Box<V>(final V value);

/// tween.js:73 `tweenValue(transition, name, value)`: the values of [value]
/// for each schedule, stored now, and their reader.
V Function(T target) _tweenValue<T, V>(
  D3Transition<T> transition,
  String name,
  TransitionValue<T, V> value,
) {
  final id = transition.id;
  final values = HashMap<_Schedule<T>, _Box<V>>.identity();
  final group = transition._group;
  for (var i = 0, n = group.length; i < n; ++i) {
    final node = group[i];
    if (node != null) values[_set<T>(node, id)] = _Box(value(node, i, group));
  }
  return (target) {
    if (target == null) throw ArgumentError.notNull('target');
    final box = values[_get<T>(target, id)];
    if (box == null) throw StateError('no value $name for the target');
    return box.value;
  };
}

/// The typed tween of `attr(name, value)` (attr.js:47-59): at the start,
/// no tween when the current value equals the end value.
D3Transition<T> _tweenOf<T, V>(
  D3Transition<T> transition,
  String name,
  V Function(T target) get,
  void Function(T target, V value) set,
  TransitionValue<T, V> to,
  V Function(double t) Function(V a, V b) interpolate,
) => _tweenFunction(
  transition,
  TransitionTween<T>(name, (target, index, targets) {
    final a = get(target);
    final b = to(target, index, targets);
    if (a == b) return null;
    final i = interpolate(a, b);
    return (t) => set(target, i(t));
  }),
);

D3Transition<T> _tweenDouble<T>(
  D3Transition<T> transition,
  String name,
  double Function(T target) get,
  void Function(T target, double value) set,
  TransitionValue<T, double> to,
) => _tweenFunction(
  transition,
  TransitionTween<T>(name, (target, index, targets) {
    final a = get(target);
    final b = to(target, index, targets);
    if (a == b) return null;
    return (t) => set(target, _number(a, b, t));
  }),
);

D3Transition<T> _tweenColor<T>(
  D3Transition<T> transition,
  String name,
  Color Function(T target) get,
  void Function(T target, Rgb value) set,
  TransitionValue<T, Color> to,
) => _tweenFunction(
  transition,
  TransitionTween<T>(name, (target, index, targets) {
    final a = get(target);
    final b = to(target, index, targets);
    if (a.formatRgb() == b.formatRgb()) return null;
    final i = _color(a, b);
    return (t) => set(target, i(t));
  }),
);

D3Transition<T> _tweenBuffer<T>(
  D3Transition<T> transition,
  String name,
  Float64List buffer,
  TransitionValue<T, int> slot,
  TransitionValue<T, double> to,
) => _tweenFunction(
  transition,
  TransitionTween<T>(name, (target, index, targets) {
    final s = slot(target, index, targets);
    final a = buffer[s];
    final b = to(target, index, targets);
    if (a == b) return null;
    return (t) => buffer[s] = _number(a, b, t);
  }),
);

D3Transition<T> _tweenArgb<T>(
  D3Transition<T> transition,
  String name,
  Uint32List buffer,
  TransitionValue<T, int> slot,
  TransitionValue<T, int> to,
) => _tweenFunction(
  transition,
  TransitionTween<T>(name, (target, index, targets) {
    final s = slot(target, index, targets);
    final a = buffer[s];
    final b = to(target, index, targets) & 0xFFFFFFFF;
    if (a == b) return null;
    return (t) => buffer[s] = _argb(a, b, t);
  }),
);
