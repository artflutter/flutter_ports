// Ported from d3-timer v3.0.1 src/interval.js (ISC, Mike Bostock).

import 'package:flutter_d3_timer_port/src/timer.dart';

/// Schedules drift-corrected ticks (`src/interval.js:3-18`).
D3Timer interval(TimerCallback callback, [double? delay, double? time]) {
  if (delay == null) return timer(callback, 0, time);
  return _IntervalTimer(delay)..restart(callback, delay, time);
}

// DIVERGES(d3-timer): adapt-timer-native, typed override.
final class _IntervalTimer(var double _total) extends D3Timer {
  @override
  void restart(TimerCallback callback, [double delay = 0, double? time]) {
    final start = time ?? now();
    void tick(double elapsed) {
      final value = elapsed + _total;
      _total += delay;
      super.restart(tick, _total, start);
      callback(value);
    }

    super.restart(tick, delay, start);
  }
}
