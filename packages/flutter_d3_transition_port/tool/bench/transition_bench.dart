// Original code, not ported from d3-transition: the benchmark cases.
// The benchmark prints one JSON line for each case.
// The cases add their results one by one.
// ignore_for_file: avoid_print, cascade_invocations

/// The cases of `tool/bench/transition_bench.mjs` on the port. `run_bench.dart`
/// compiles this file twice: as it is, and with the import of the package
/// replaced by the frozen first port of `test/support/baseline/`.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_d3_ease_port/d3_ease.dart';
import 'package:flutter_d3_timer_port/d3_timer.dart';
import 'package:flutter_d3_transition_port/d3_transition.dart';

/// A host of d3-timer that the benchmark drives frame by frame, as the host
/// of the JavaScript cases.
final class _Host() implements TimerClock {
  double time = 1000;
  List<void Function()> _frames = [];
  final List<_Alarm> _alarms = [];

  @override
  double now() => time;

  @override
  TimerHandle requestFrame(void Function() callback) {
    final handle = _Alarm(time, callback);
    _frames.add(handle.run);
    return handle;
  }

  @override
  TimerHandle schedule(double delay, void Function() callback) {
    final alarm = _Alarm(time + (delay > 0 ? delay : 0), callback);
    _alarms.add(alarm);
    return alarm;
  }

  @override
  TimerHandle repeat(double delay, void Function() callback) =>
      _Alarm(double.infinity, callback);

  /// Advances one frame of 16 ms and runs its callbacks.
  void frame() {
    time += 16;
    final frames = _frames;
    _frames = [];
    for (final run in frames) {
      run();
    }
    for (var i = 0; i < _alarms.length; i++) {
      final alarm = _alarms[i];
      if (alarm.due <= time) {
        _alarms.removeAt(i--);
        alarm.run();
      }
    }
  }
}

final class _Alarm(final double due, void Function()? callback)
    implements TimerHandle {
  void Function()? _callback = callback;

  void run() {
    final callback = _callback;
    _callback = null;
    callback?.call();
  }

  @override
  void cancel() => _callback = null;
}

final class _Mark() with TransitionTarget {
  double x = 0;
  double y = 0;
}

final class _Plain() {
  double x = 0;
  double y = 0;
}

final _host = _Host();
final Stopwatch _watch = Stopwatch()..start();
double _ms() => _watch.elapsedMicroseconds / 1000;

/// Runs [frames] frames, or until no transition runs.
int _run(int frames) {
  var n = 0;
  while (n < frames) {
    _host.frame();
    n++;
  }
  return n;
}

/// One case: [setup] makes the transitions (not timed unless [timeSetup]),
/// then [frames] frames run (timed).
Map<String, Object> _case(
  String name,
  int n,
  int frames,
  void Function(int n) setup, {
  bool timeSetup = false,
  int reps = 7,
}) {
  final times = <double>[];
  for (var rep = -2; rep < reps; rep++) {
    final t0 = _ms();
    setup(n);
    final t1 = _ms();
    _run(frames);
    final t2 = _ms();
    if (rep >= 0) times.add(timeSetup ? t2 - t0 : t2 - t1);
    // Drain: no transition crosses into the next repetition.
    _run(120);
  }
  times.sort();
  final median = times[times.length ~/ 2];
  return {
    'case': '$name/$n',
    'frames': frames,
    'ms': double.parse(median.toStringAsFixed(4)),
    'minMs': double.parse(times.first.toStringAsFixed(4)),
  };
}

final Float64List _xs = Float64List(10000);
final Float64List _ys = Float64List(10000);
final Uint32List _fills = Uint32List(10000);

List<_Mark> _marks(int n) => [for (var i = 0; i < n; i++) _Mark()];
List<_Plain> _plains(int n) => [for (var i = 0; i < n; i++) _Plain()];

/// The cases, as JSON lines.
List<String> runBenchmarks() {
  setTimerClock(_host);
  var flip = false;
  final results = <Map<String, Object>>[];
  for (final n in const [64, 1000, 10000]) {
    // Creation: schedules, staggered delays, durations and one tween.
    results.add(
      _case('create', n, 1, (n) {
        transition(_plains(n))
            .delayBy((_, i, _) => i * 0.5)
            .durationBy((_, i, _) => 300 + i % 7)
            .tween(
              't',
              (p, _, _) =>
                  (t) => p.x = t,
            );
      }, timeSetup: true),
    );
    // A run of function tweens: each tick calls a closure for each target.
    results.add(
      _case('run.function', n, 30, (n) {
        transition(_plains(n))
            .duration(1000)
            .ease(easeCubicInOut)
            .tween(
              'x',
              (p, i, _) =>
                  (t) => p.x = i * t,
            );
      }),
    );
    // The typed number tween with a getter and a setter.
    results.add(
      _case('run.double', n, 30, (n) {
        transition(_marks(n))
            .duration(1000)
            .tweenDouble(
              'x',
              get: (m) => m.x,
              set: (m, v) => m.x = v,
              to: (_, i, _) => i + 1.0,
            );
      }),
    );
    // The flat tweens: two numbers and one ARGB color for each target.
    results.add(
      _case('run.buffer', n, 30, (n) {
        flip = !flip;
        transition(_marks(n))
            .duration(1000)
            .tweenBuffer(
              'x',
              _xs,
              slot: (_, i, _) => i,
              to: (_, i, _) => flip ? i + 1.0 : -i - 1.0,
            )
            .tweenBuffer(
              'y',
              _ys,
              slot: (_, i, _) => i,
              to: (_, i, _) => flip ? 2.0 * i + 1 : -2.0 * i - 1,
            )
            .tweenArgb(
              'fill',
              _fills,
              slot: (_, i, _) => i,
              to: (_, i, _) => flip ? 0xFF4682B4 : 0x80A52A2A,
            );
      }),
    );
    // A takeover: a newer transition of the same name interrupts each
    // running target.
    results.add(
      _case('interrupt.newer', n, 30, (n) {
        final marks = _marks(n);
        transition(marks)
            .duration(1000)
            .tween(
              'x',
              (m, _, _) =>
                  (t) => m.x = t,
            );
        _run(5);
        transition(marks)
            .duration(1000)
            .tween(
              'x',
              (m, _, _) =>
                  (t) => m.y = t,
            );
      }),
    );
    // Explicit interrupts of running targets (timed with the setup).
    results.add(
      _case('interrupt.call', n, 1, (n) {
        final marks = _marks(n);
        transition(marks)
            .duration(1000)
            .tween(
              'x',
              (m, _, _) =>
                  (t) => m.x = t,
            );
        _run(3);
        marks.forEach(interrupt);
      }, timeSetup: true),
    );
    // A chain of three transitions, each to its end.
    results.add(
      _case('run.chain', n, 60, (n) {
        transition(_marks(n))
            .duration(200)
            .tween(
              'x',
              (m, _, _) =>
                  (t) => m.x = t,
            )
            .transition()
            .ease(easeBounce)
            .tween(
              'y',
              (m, _, _) =>
                  (t) => m.y = t,
            )
            .transition()
            .tween(
              'x',
              (m, _, _) =>
                  (t) => m.x = 1 - t,
            );
      }),
    );
    // The lookup of the active transition of each running target.
    final plain = _plains(n);
    final slots = _marks(n);
    transition(plain).duration(100000);
    transition(slots).duration(100000);
    _run(3);
    for (final (name, targets) in [
      ('active.map', plain),
      ('active.slot', slots),
    ]) {
      final times = <double>[];
      var found = 0;
      for (var rep = -2; rep < 7; rep++) {
        final t0 = _ms();
        for (var k = 0; k < 20; k++) {
          for (final target in targets) {
            if (active(target) != null) found++;
          }
        }
        if (rep >= 0) times.add(_ms() - t0);
      }
      times.sort();
      if (found == 0) throw StateError('no active transition');
      results.add({
        'case': '$name/$n',
        'frames': 0,
        'ms': double.parse(times[times.length ~/ 2].toStringAsFixed(4)),
        'minMs': double.parse(times.first.toStringAsFixed(4)),
      });
    }
    interruptAll(plain);
    interruptAll(slots);
    _run(3);
  }
  return [for (final r in results) jsonEncode(r)];
}

void main() => runBenchmarks().forEach(print);
