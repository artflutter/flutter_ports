// Ported from d3-timer v3.0.1 test/timeout-test.js (ISC, Mike Bostock).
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
  test('timeout(callback) invokes the callback once', () {
    var count = 0;
    timeout((_) {
      count++;
    });
    clock.advance(100);
    expect(count, 1);
  });
  test('timeout(callback, delay) invokes the callback once after '
      'the specified delay', () {
    final start = now();
    var count = 0;
    timeout((_) {
      count++;
      expect(now() - start, 50);
    }, 50);
    clock.advance(49);
    expect(count, 0);
    clock.advance(51);
    expect(count, 1);
  });
  test('timeout(callback, delay, time) invokes the callback once '
      'after the specified delay relative to the given time', () {
    final start = now() + 50;
    var count = 0;
    timeout(
      (_) {
        count++;
        expect(now() - start, 50);
      },
      50,
      start,
    );
    clock.advance(200);
    expect(count, 1);
  });
  test('timeout(callback) uses the undefined context for the callback', () {
    var count = 0;
    timeout((elapsed) {
      count++;
    });
    clock.advance(100);
    expect(count, 1);
  });
  test('timeout(callback) passes the callback the elapsed time', () {
    final start = now();
    double? value;
    timeout((elapsed) {
      value = elapsed;
      expect(elapsed, now() - start);
    });
    clock.advance(100);
    expect(value, 17);
  });
  test('timeout(callback) returns a timer', () {
    var count = 0;
    final t = timeout((_) {
      count++;
    });
    expect(t, isA<D3Timer>());
    t.stop();
    clock.advance(100);
    expect(count, 0);
  });
}
