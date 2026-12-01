// Ported from d3-timer v3.0.1 test/now-test.js (ISC, Mike Bostock).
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
  test('now() returns the same time when called repeatedly', () {
    final then = now();
    expect(then, greaterThan(0));
    expect(now(), then);
    clock.time += 2;
    expect(now(), then);
  });
  test('now() returns a different time when called after a timeout', () {
    final then = now();
    expect(then, greaterThan(0));
    clock.advance(50);
    expect(now() - then, 50);
  });
}
