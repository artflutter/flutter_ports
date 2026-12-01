// Original code, not ported from d3-force: deterministic d3-timer host.

import 'package:flutter_d3_timer_port/d3_timer.dart';

/// Deterministic host with ordered alarms and an adjustable frame period.
final class FakeClock({
  /// Current monotonic time.
  var double time = 1000,

  /// Simulated frame period.
  final double framePeriod = 17,
}) implements TimerClock {
  /// Starts at 1000 ms, matching upstream tests that assert positive time.
  this;

  /// Number of frame registrations.
  int frames = 0;

  /// Recorded one-shot alarm delays.
  final List<double> delays = [];
  final List<_Job> _jobs = [];

  @override
  double now() => time;

  @override
  TimerHandle requestFrame(void Function() callback) {
    frames++;
    return _add(framePeriod, callback);
  }

  @override
  TimerHandle schedule(double delay, void Function() callback) {
    delays.add(delay);
    return _add(delay, callback);
  }

  @override
  TimerHandle repeat(double delay, void Function() callback) =>
      _add(delay, callback, delay);

  _Job _add(double delay, void Function() callback, [double period = 0]) {
    final job = _Job(time + (delay < 0 ? 0 : delay), callback, period);
    _jobs.add(job);
    return job;
  }

  /// Advances time, running scheduled callbacks in stable due-time order.
  void advance(double milliseconds) {
    final end = time + milliseconds;
    var budget = 100000;
    while (true) {
      _Job? next;
      for (final job in _jobs) {
        if (!job.cancelled &&
            job.due <= end &&
            (next == null || job.due < next.due)) {
          next = job;
        }
      }
      if (next == null) break;
      if (--budget == 0) throw StateError('Fake clock callback loop');
      time = next.due;
      if (next.period == 0) {
        next.cancel();
      } else {
        next.due += next.period;
      }
      next.callback();
      _jobs.removeWhere((job) => job.cancelled);
    }
    time = end;
  }

  /// Number of live host registrations.
  int get pending => _jobs.where((job) => !job.cancelled).length;
}

final class _Job(
  var double due,
  final void Function() callback,
  final double period,
) implements TimerHandle {
  bool cancelled = false;

  @override
  void cancel() => cancelled = true;
}
