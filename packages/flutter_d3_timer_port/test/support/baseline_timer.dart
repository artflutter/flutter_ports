// Original code, not ported from d3-timer: frozen pre-optimization timer twin.

import 'package:flutter_d3_timer_port/src/clock.dart';

// DIVERGES(d3-timer): adapt-timer-native, typed callbacks and injected host.
/// Callback of `timer`, `timeout`, and `interval` (src/timer.js:56-60).
typedef TimerCallback = void Function(double elapsed);

TimerClock _clock = AsyncTimerClock();
int _frame = 0;
TimerHandle? _alarm;
TimerHandle? _probe;
TimerHandle? _wakeFrame;
TimerHandle? _clearFrame;
D3Timer? _taskHead;
D3Timer? _taskTail;
double _clockLast = 0;
double _clockNow = 0;
double _clockSkew = 0;
bool _hasNow = false;
const double _pokeDelay = 1000;

/// Replaces the host, cancelling all queued timers and pending host callbacks.
///
/// Returns the previous host for restoration. Stopped timer objects may be
/// restarted on the new host. Must not be called from inside a timer callback.
TimerClock setTimerClock(TimerClock clock) {
  if (_flushing != 0) throw StateError('Cannot change clock during timerFlush');
  final previous = _clock;
  _alarm?.cancel();
  _probe?.cancel();
  _wakeFrame?.cancel();
  _clearFrame?.cancel();
  _alarm = _probe = _wakeFrame = _clearFrame = null;
  var t = _taskHead;
  while (t != null) {
    final next = t._next;
    t
      .._next = null
      .._call = null
      .._time = double.infinity;
    t = next;
  }
  _taskHead = _taskTail = null;
  _frame = 0;
  _clockLast = _clockNow = _clockSkew = 0;
  _hasNow = false;
  _clock = clock;
  return previous;
}

/// Frame-coalesced monotonic milliseconds (`src/timer.js:14-16`).
double now() {
  if (_hasNow) return _clockNow;
  _clearFrame ??= _clock.requestFrame(_clearNow);
  _hasNow = true;
  return _clockNow = _clock.now() + _clockSkew;
}

void _clearNow() {
  _clearFrame = null;
  _hasNow = false;
  _clockNow = 0;
}

/// Native `Timer` (`src/timer.js:22-48`), avoiding `dart:async.Timer`.
class D3Timer() {
  /// Creates a stopped timer; [restart] schedules it.
  this;

  TimerCallback? _call;
  double _time = double.infinity;
  D3Timer? _next;

  /// Restarts in O(1), retaining queued priority (`src/timer.js:29-40`).
  void restart(TimerCallback callback, [double delay = 0, double? time]) {
    final start = (time ?? now()) + delay;
    if (_next == null && !identical(_taskTail, this)) {
      if (_taskTail case final tail?) {
        tail._next = this;
      } else {
        _taskHead = this;
      }
      _taskTail = this;
    }
    _call = callback;
    _time = start;
    _sleep();
  }

  /// Stops in O(1); unlinking waits for nap (`src/timer.js:41-47`).
  void stop() {
    if (_call != null) {
      _call = null;
      _time = double.infinity;
      _sleep();
    }
  }
}

/// Schedules a repeating frame callback (`src/timer.js:50-54`).
D3Timer timer(TimerCallback callback, [double delay = 0, double? time]) =>
    D3Timer()..restart(callback, delay, time);

int _flushing = 0;

/// Invokes eligible callbacks in scheduling order (`src/timer.js:56-65`).
void timerFlush() {
  now();
  ++_frame;
  ++_flushing;
  // DIVERGES(d3-timer): adapt-timer-exceptions, restore guards after throws.
  try {
    var t = _taskHead;
    while (t != null) {
      final elapsed = _clockNow - t._time;
      if (elapsed >= 0) t._call?.call(elapsed);
      t = t._next;
    }
  } finally {
    --_frame;
    --_flushing;
  }
}

void _wake() {
  _clockLast = _clock.now();
  _clockNow = _clockLast + _clockSkew;
  _hasNow = true;
  _frame = 0;
  _alarm = _wakeFrame = null;
  try {
    timerFlush();
  } finally {
    _frame = 0;
    _nap();
    _clockNow = 0;
    _hasNow = false;
  }
}

void _poke() {
  final current = _clock.now();
  final delay = current - _clockLast;
  if (delay > _pokeDelay) {
    _clockSkew -= delay;
    _clockLast = current;
  }
}

void _nap() {
  D3Timer? previous;
  var t = _taskHead;
  var time = double.infinity;
  while (t != null) {
    if (t._call != null) {
      if (time > t._time) time = t._time;
      previous = t;
      t = t._next;
    } else {
      final next = t._next;
      t._next = null;
      if (previous != null) {
        previous._next = next;
      } else {
        _taskHead = next;
      }
      t = next;
    }
  }
  _taskTail = previous;
  _sleep(time);
}

void _sleep([double time = double.nan]) {
  if (_frame != 0) return;
  _alarm?.cancel();
  _alarm = null;
  final delay = time - _clockNow;
  if (delay > 24) {
    if (time < double.infinity) {
      _alarm = _clock.schedule(time - _clock.now() - _clockSkew, _wake);
    }
    _probe?.cancel();
    _probe = null;
  } else {
    if (_probe == null) {
      _clockLast = _clock.now();
      _probe = _clock.repeat(_pokeDelay, _poke);
    }
    _frame = 1;
    _wakeFrame = _clock.requestFrame(_wake);
  }
}
