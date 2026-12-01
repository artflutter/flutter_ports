// Ported from d3-timer v3.0.1 test/timer-test.js (ISC, Mike Bostock).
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
  test('timer(callback) returns an instanceof timer', () {
    final t = timer((_) {});
    expect(t, isA<D3Timer>());
    t.stop();
  });
  test('timer(callback) verifies that callback is a function', () {
    // Callback validity is enforced statically; negative compilation is
    // in port/type_contract_test.dart.
    const create = timer;
    var count = 0;
    create((elapsed) {
      count++;
    });
    timerFlush();
    expect(count, 1);
  });
  test('timer(callback) invokes the callback about every 17ms', () {
    var count = 0;
    final start = now();
    final t = timer((_) {
      count++;
    });
    clock.advance(187);
    t.stop();
    expect(count, 11);
    expect(now() - start, 187);
  });
  test('timer(callback) invokes the callback until the timer is stopped', () {
    var count = 0;
    late D3Timer t;
    t = timer((_) {
      if (++count == 3) t.stop();
    });
    clock.advance(100);
    expect(count, 3);
  });
  test('timer(callback) uses the undefined context for the callback', () {
    // Dart closures have lexical context, with exactly one elapsed argument.
    var count = 0;
    late D3Timer t;
    t = timer((elapsed) {
      count++;
      t.stop();
    });
    clock.advance(17);
    expect(count, 1);
  });
  test('timer(callback) passes the callback the elapsed time', () {
    final start = now();
    var count = 0;
    final t = timer((elapsed) {
      count++;
      expect(elapsed, now() - start);
    });
    clock.advance(187);
    t.stop();
    expect(count, 11);
  });
  test('timer(callback, delay) first invokes the callback after the '
      'specified delay', () {
    final start = now();
    var calls = 0;
    late D3Timer t;
    t = timer((_) {
      calls++;
      expect(now() - start, 150);
      t.stop();
    }, 150);
    clock.advance(149);
    expect(calls, 0);
    clock.advance(1);
    expect(calls, 1);
  });
  test(
    'timer(callback, delay) computes the elapsed time relative to the delay',
    () {
      double? value;
      late D3Timer t;
      t = timer((elapsed) {
        value = elapsed;
        t.stop();
      }, 150);
      clock.advance(150);
      expect(value, 0);
    },
  );
  test('timer(callback, delay, time) computes the effective delay '
      'relative to the specified time', () {
    double? value;
    late D3Timer t;
    t = timer(
      (elapsed) {
        value = elapsed;
        t.stop();
      },
      150,
      now() - 200,
    );
    clock.advance(17);
    expect(value, 67);
  });
  test('timer(callback) invokes callbacks in scheduling order '
      'during synchronous flush', () {
    final results = <int>[];
    for (var i = 1; i <= 3; i++) {
      late D3Timer t;
      t = timer((_) {
        results.add(i);
        t.stop();
      });
    }
    timerFlush();
    expect(results, [1, 2, 3]);
  });
  test('timer(callback) invokes callbacks in scheduling order '
      'during asynchronous flush', () {
    final results = <int>[];
    for (var i = 1; i <= 3; i++) {
      late D3Timer t;
      t = timer((_) {
        results.add(i);
        t.stop();
      });
    }
    clock.advance(17);
    expect(results, [1, 2, 3]);
  });
  test('timer(callback, delay) invokes callbacks in scheduling '
      'order during asynchronous flush', () {
    final start = now();
    List<int>? results;
    late D3Timer a;
    late D3Timer b;
    late D3Timer c;
    a = timer(
      (_) {
        results = [1];
        a.stop();
      },
      60,
      start,
    );
    b = timer(
      (_) {
        if (results != null) {
          results!.add(2);
          b.stop();
        }
      },
      40,
      start,
    );
    c = timer(
      (_) {
        if (results != null) {
          results!.add(3);
          c.stop();
        }
      },
      80,
      start,
    );
    clock.advance(100);
    expect(results, [1, 2, 3]);
  });
  test('timer(callback) within a frame invokes the callback at the '
      'end of the same frame', () {
    final results = <double>[];
    late D3Timer a;
    a = timer((_) {
      final stamp = now();
      late D3Timer b;
      b = timer((elapsed) {
        results.add(elapsed);
        expect(now(), stamp);
        b.stop();
      });
      a.stop();
    });
    clock.advance(17);
    expect(results, [0]);
  });
  test('timer(callback, delay) within a timerFlush() does not '
      'request duplicate frames', () {
    now();
    final before = clock.frames;
    late D3Timer a;
    a = timer((_) {
      expect(clock.frames - before, 1);
      a.stop();
      late D3Timer b;
      b = timer((_) {
        expect(clock.frames - before, 1);
        b.stop();
      }, 1);
    });
    timerFlush();
    expect(clock.frames - before, 1);
    clock.advance(100);
    expect(clock.frames - before, 1);
  });
  test('timer(callback) switches to setTimeout for long delays', () {
    now();
    final before = clock.frames;
    late D3Timer a;
    a = timer((_) {
      expect(clock.frames - before, 1);
      expect(clock.delays, [83]);
      a.stop();
      late D3Timer b;
      b = timer((_) {
        expect(clock.frames - before, 2);
        b.stop();
      }, 1);
    }, 100);
    clock.advance(200);
    expect(clock.frames - before, 2);
    expect(clock.delays, [83]);
  });
  test('timer.stop() immediately stops the timer', () {
    var count = 0;
    final t = timer((_) {
      count++;
    });
    clock.advance(24);
    t.stop();
    clock.advance(100);
    expect(count, 1);
  });
  test('timer.stop() recomputes the new wake time after one frame', () {
    now();
    final before = clock.frames;
    final a = timer((_) {}, 1000);
    final b = timer((_) {}, 500);
    clock.advance(100);
    expect(clock.delays, [483]);
    b.stop();
    expect(clock.frames - before, 2);
    clock.advance(100);
    expect(clock.delays, [483, 883]);
    a.stop();
    clock.advance(100);
    expect(clock.pending, 0);
  });
  test('timer.restart(callback) verifies that callback is a function', () {
    // Invalid callback expressions are compile errors, tested on the VM.
    final t = timer((_) {});
    final restart = t.restart;
    var count = 0;
    restart((elapsed) {
      count++;
    });
    timerFlush();
    expect(count, 1);
    t.stop();
  });
  test(
    'timer.restart(callback) implicitly uses zero delay and the current time',
    () {
      double? value;
      final t = timer((_) {}, 1000);
      t.restart((elapsed) {
        value = elapsed;
        t.stop();
      });
      clock.advance(17);
      expect(value, 17);
    },
  );
  test('timer.restart(callback, delay, time) recomputes the new '
      'wake time after one frame', () {
    final start = now();
    final t = timer((_) {}, 500, start);
    clock.advance(100);
    expect(clock.delays, [483]);
    t.restart((_) {}, 1000, start);
    clock.advance(100);
    expect(clock.delays, [483, 883]);
    t.stop();
    clock.advance(100);
    expect(clock.pending, 0);
  });
  test('timer.stop() immediately followed by restart() doesn’t '
      'cause an infinite loop', () {
    final values = <double>[];
    final t = timer((_) {})..stop();
    t.restart((e) {
      values.add(e);
      if (values.length == 2) t.stop();
    });
    clock.advance(100);
    expect(values, [17, 34]);
  });
  test('timer.stop() immediately followed by restart() doesn’t '
      'cause an infinite loop (2)', () {
    final values = <double>[];
    final a = timer((_) {});
    final b = timer((_) {});
    a.stop();
    a.restart((e) {
      values.add(e);
      if (values.length == 2) a.stop();
    });
    b.stop();
    clock.advance(100);
    expect(values, [17, 34]);
  });
  test('timer.stop() clears the internal _next field after a timeout', () {
    // Private links are checked through observable re-append ordering.
    final values = <int>[];
    final a = timer((_) {});
    final b = timer((_) {
      values.add(2);
    });
    a.stop();
    clock.advance(100);
    values.clear();
    a.restart((_) {
      values.add(1);
    });
    timerFlush();
    expect(values, [2, 1]);
    a.stop();
    b.stop();
  });
}
