// Original code, not ported from d3-timer: typed host clock seam.

import 'dart:async' as async;

/// A cancellable frame, alarm, or repeating clock-skew probe.
abstract interface class TimerHandle() {
  /// Prevents future invocations. Repeated cancellation is harmless.
  void cancel();
}

/// Monotonic milliseconds and asynchronous frame/alarm scheduling.
///
/// Callbacks must never run synchronously inside a scheduling method. A frame
/// request is one-shot. Implementations must preserve registration order for
/// callbacks due at the same instant. Clock values must be finite.
abstract interface class TimerClock() {
  /// Monotonic milliseconds in the clock's own epoch.
  double now();

  /// Requests one animation frame.
  TimerHandle requestFrame(void Function() callback);

  /// Schedules one alarm after [delay] milliseconds (negative means immediate).
  TimerHandle schedule(double delay, void Function() callback);

  /// Schedules a repeating probe every [delay] milliseconds.
  TimerHandle repeat(double delay, void Function() callback);
}

/// Pure Dart host using a [Stopwatch] and `dart:async` alarms.
final class AsyncTimerClock({
  /// Requested fallback frame period; not a vsync guarantee.
  final double frameMilliseconds = 17,
}) implements TimerClock {
  /// Creates a monotonic clock with a 17 ms fallback frame cadence.
  this;

  final Stopwatch _watch = Stopwatch()..start();

  @override
  double now() => _watch.elapsedMicroseconds / 1000;

  @override
  TimerHandle requestFrame(void Function() callback) =>
      schedule(frameMilliseconds, callback);

  @override
  TimerHandle schedule(double delay, void Function() callback) =>
      _AsyncHandle(async.Timer(_duration(delay), callback));

  @override
  TimerHandle repeat(double delay, void Function() callback) =>
      _AsyncHandle(async.Timer.periodic(_duration(delay), (_) => callback()));

  static Duration _duration(double delay) =>
      Duration(microseconds: delay > 0 ? (delay * 1000).ceil() : 0);
}

final class _AsyncHandle(final async.Timer timer) implements TimerHandle {
  @override
  void cancel() => timer.cancel();
}
