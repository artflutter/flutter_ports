// Original code, not ported from d3-timer: Flutter Ticker frame scheduling.

import 'package:flutter/scheduler.dart';
import 'package:flutter_d3_timer_port/src/clock.dart';

/// A shared one-shot frame queue driven by a single Flutter [Ticker].
///
/// Install with `setTimerClock(clock)`. Stop application timers and restore the
/// previous clock before [dispose]. `TickerMode` alone does not stop alarm
/// timers: owners must stop their timers when their page becomes inactive.
final class FlutterTimerClock(TickerProvider vsync, {TimerClock? timeSource})
    implements TimerClock {
  /// Creates a clock from a widget's vsync provider and optional time source.
  this {
    _ticker = vsync.createTicker(_tick);
  }

  final TimerClock _source = timeSource ?? AsyncTimerClock();
  late final Ticker _ticker;
  _FrameHandle? _head;
  _FrameHandle? _tail;
  bool _disposed = false;

  @override
  double now() => _source.now();

  @override
  TimerHandle requestFrame(void Function() callback) {
    if (_disposed) throw StateError('FlutterTimerClock is disposed');
    final handle = _FrameHandle(callback);
    if (_tail case final tail?) {
      tail.next = handle;
    } else {
      _head = handle;
    }
    _tail = handle;
    if (!_ticker.isActive) _ticker.start();
    return handle;
  }

  void _tick(Duration elapsed) {
    var current = _head;
    _head = _tail = null;
    try {
      while (current != null) {
        final next = current.next;
        current.next = null;
        current.callback?.call();
        current = next;
      }
    } finally {
      if (_head == null) _ticker.stop();
    }
  }

  @override
  TimerHandle schedule(double delay, void Function() callback) =>
      _source.schedule(delay, callback);

  @override
  TimerHandle repeat(double delay, void Function() callback) =>
      _source.repeat(delay, callback);

  /// Releases the ticker and queued frames; call after restoring the host.
  void dispose() {
    _disposed = true;
    _ticker.dispose();
    _head = _tail = null;
  }
}

final class _FrameHandle(var void Function()? callback) implements TimerHandle {
  _FrameHandle? next;

  @override
  void cancel() => callback = null;
}
