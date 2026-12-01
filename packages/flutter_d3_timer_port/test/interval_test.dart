// Ported from d3-timer v3.0.1 test/interval-test.js (ISC, Mike Bostock).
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
  test('interval(callback) invokes the callback about every 17ms', () {
    var count = 0;
    final start = now();
    final t = interval((_) {
      count++;
    });
    clock.advance(187);
    t.stop();
    expect(count, 11);
    expect(now() - start, 187);
  });
  test(
    'interval(callback) invokes the callback until the timer is stopped',
    () {
      var count = 0;
      late D3Timer t;
      t = interval((_) {
        if (++count == 3) t.stop();
      });
      clock.advance(100);
      expect(count, 3);
    },
  );
  test('interval(callback, delay) invokes the callback about every '
      'delay milliseconds', () {
    final start = now();
    final times = <double>[];
    final t = interval((_) {
      times.add(now() - start);
    }, 50);
    clock.advance(500);
    t.stop();
    expect(times, [50, 100, 150, 200, 250, 300, 350, 400, 450, 500]);
  });
  test('interval(callback, delay, time) invokes the callback '
      'repeatedly after the specified delay relative to the given '
      'time', () {
    final start = now() + 50;
    var count = 0;
    late D3Timer t;
    t = interval(
      (_) {
        count++;
        expect(now() - start, 50);
        t.stop();
      },
      50,
      start,
    );
    clock.advance(200);
    expect(count, 1);
  });
  test('interval(callback) uses the undefined context for the callback', () {
    // Dart closures have lexical context, with exactly one elapsed argument.
    var count = 0;
    late D3Timer t;
    t = interval((elapsed) {
      count++;
      t.stop();
    });
    clock.advance(17);
    expect(count, 1);
  });
  test('interval(callback) passes the callback the elapsed time', () {
    final start = now();
    double? value;
    late D3Timer t;
    t = interval((elapsed) {
      value = elapsed;
      expect(elapsed, now() - start);
      t.stop();
    }, 100);
    clock.advance(200);
    expect(value, 100);
  });
  test('interval(callback) returns a timer', () {
    var count = 0;
    final t = interval((_) {
      count++;
    });
    expect(t, isA<D3Timer>());
    t.stop();
    clock.advance(100);
    expect(count, 0);
  });
  test('interval(callback).restart restarts as an interval', () {
    final start = now();
    final times = <double>[];
    void callback(double elapsed) {
      times.add(now() - start);
    }

    final t = interval(callback, 50)
      ..stop()
      ..restart(callback, 50);
    clock.advance(500);
    t.stop();
    expect(times, [50, 100, 150, 200, 250, 300, 350, 400, 450, 500]);
  });
}
