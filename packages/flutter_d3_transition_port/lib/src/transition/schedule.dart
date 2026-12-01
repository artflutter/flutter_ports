// Ported from d3-transition v3.0.1 src/transition/schedule.js (ISC, Mike Bostock).

part of 'index.dart';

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

  // DIVERGES(d3-transition): adapt-transition-flat-channels, typed channels.
  /// The flat channels of the running schedule, or null with none.
  _Channels? _channels;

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
    final n = specs.length;
    var flat = false;
    for (var i = 0; i < n; ++i) {
      if (specs[i]._flat) {
        flat = true;
        break;
      }
    }
    if (!flat) {
      final active = <TweenFunction>[];
      for (var i = 0; i < n; ++i) {
        final o = specs[i].value(target, index, targets);
        if (o != null) active.add(o);
      }
      _tweens = active;
      return;
    }
    _startFlat(specs);
  }

  /// The start of the tweens with flat channels: each [_BufferTween] and
  /// [_ArgbTween] reads its slot, its start value and its end value now, as
  /// its factory does, into a channel object; the tick writes its buffer
  /// with no call.
  void _startFlat(List<TransitionTween<T>> specs) {
    final functions = <TweenFunction>[];
    final numbers = <_NumberChannel>[];
    final colors = <_ArgbChannel>[];
    final kinds = <int>[];
    var mixed = false;
    for (var i = 0, n = specs.length; i < n; ++i) {
      final spec = specs[i];
      if (spec is _BufferTween<T>) {
        final slot = spec.slot(target, index, targets);
        final buffer = spec.buffer;
        final a = buffer[slot];
        final b = spec.to(target, index, targets);
        if (a == b) continue;
        kinds.add(1);
        numbers.add(_NumberChannel(buffer, slot, a, b));
      } else if (spec is _ArgbTween<T>) {
        final slot = spec.slot(target, index, targets);
        final buffer = spec.buffer;
        final a = buffer[slot];
        final b = spec.to(target, index, targets) & 0xFFFFFFFF;
        if (a == b) continue;
        kinds.add(2);
        colors.add(_ArgbChannel(buffer, slot, a, b));
      } else {
        final o = spec.value(target, index, targets);
        if (o == null) continue;
        mixed = true;
        kinds.add(0);
        functions.add(o);
      }
    }
    _tweens = functions;
    _channels = _Channels(
      mixed ? Uint8List.fromList(kinds) : null,
      numbers,
      colors,
    );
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
    final channels = _channels;
    if (channels == null) {
      final tweens = _tweens;
      for (var i = 0, n = tweens.length; i < n; ++i) {
        tweens[i](t);
      }
    } else {
      channels.tick(_tweens, t);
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

/// One number channel: the item [slot] of [buffer] from [a] to [b].
final class _NumberChannel(
  final Float64List buffer,
  final int slot,
  final double a,
  final double b,
) {
  /// `interpolateNumber(a, b)(t)`: `a * (1 - t) + b * t`, with `u = 1 - t`.
  @pragma('vm:prefer-inline')
  @pragma('dart2js:prefer-inline')
  @pragma('wasm:prefer-inline')
  void write(double t, double u) => buffer[slot] = a * u + b * t;
}

/// One ARGB channel: the item [slot] of [buffer] from the color `a` to the
/// color `b`, as the start byte and the difference of each of A, R, G and B.
final class _ArgbChannel(
  final Uint32List buffer,
  final int slot,
  int a,
  int b,
) {
  final double _a0 = (a >>> 24).toDouble();
  final double _d0 = ((b >>> 24) - (a >>> 24)).toDouble();
  final double _a1 = (a >> 16 & 255).toDouble();
  final double _d1 = ((b >> 16 & 255) - (a >> 16 & 255)).toDouble();
  final double _a2 = (a >> 8 & 255).toDouble();
  final double _d2 = ((b >> 8 & 255) - (a >> 8 & 255)).toDouble();
  final double _a3 = (a & 255).toDouble();
  final double _d3 = ((b & 255) - (a & 255)).toDouble();

  /// Each byte is `x + t * (y - x)`, as [_channel].
  @pragma('vm:prefer-inline')
  @pragma('dart2js:prefer-inline')
  @pragma('wasm:prefer-inline')
  void write(double t) => buffer[slot] =
      _byte(_a0 + t * _d0) << 24 |
      _byte(_a1 + t * _d1) << 16 |
      _byte(_a2 + t * _d2) << 8 |
      _byte(_a3 + t * _d3);
}

/// The flat channels of one running schedule (D3 ADR 0039 item 8).
final class _Channels(
  /// The kind of each tween in order (0 function, 1 number, 2 ARGB) when
  /// function tweens and flat channels mix, else null.
  final Uint8List? kinds,
  final List<_NumberChannel> numbers,
  final List<_ArgbChannel> colors,
) {
  void tick(List<TweenFunction> functions, double t) {
    final kinds = this.kinds;
    final numbers = this.numbers;
    final colors = this.colors;
    final u = 1 - t;
    if (kinds == null) {
      // No function tween: the number channels in order, then the ARGB
      // channels in order.
      for (var d = 0, n = numbers.length; d < n; ++d) {
        numbers[d].write(t, u);
      }
      for (var c = 0, n = colors.length; c < n; ++c) {
        colors[c].write(t);
      }
      return;
    }
    // Function tweens and channels: each one in the order of the tweens.
    var f = 0;
    var d = 0;
    var c = 0;
    for (var i = 0, n = kinds.length; i < n; ++i) {
      switch (kinds[i]) {
        case 0:
          functions[f++](t);
        case 1:
          numbers[d++].write(t, u);
        default:
          colors[c++].write(t);
      }
    }
  }
}
