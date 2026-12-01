// Ported from d3-timer v3.0.1 test/timerFlush-test.js (ISC, Mike Bostock).
// ignore_for_file: file_names
// DIVERGES(d3-timer): harness-timer-clock, fake clock.

import 'package:flutter_d3_timer_port/d3_timer.dart';
import 'package:test/test.dart';

import 'support/fake_clock.dart';

void main() {
  late FakeClock clock;
  late TimerClock previous;
  setUp(() {
    clock = FakeClock();
    previous = setTimerClock(clock);
  });
  tearDown(() {
    setTimerClock(previous);
  });
  test('timerFlush() immediately invokes any eligible timers', () {
    var count = 0;
    late D3Timer t;
    t = timer((_) {
      count++;
      t.stop();
    });
    timerFlush();
    timerFlush();
    expect(count, 1);
  });
  test(
    'timerFlush() within timerFlush() still executes all eligible timers',
    () {
      var count = 0;
      late D3Timer t;
      t = timer((_) {
        if (++count >= 3) t.stop();
        timerFlush();
      });
      timerFlush();
      expect(count, 3);
    },
  );
  test('timerFlush() observes the current time', () {
    final start = now();
    final counts = [0, 0, 0];
    for (var i = 0; i < 3; i++) {
      late D3Timer t;
      t = timer(
        (_) {
          counts[i]++;
          t.stop();
        },
        0,
        start + 1 - i,
      );
    }
    timerFlush();
    expect(counts, [0, 1, 1]);
  });
}
