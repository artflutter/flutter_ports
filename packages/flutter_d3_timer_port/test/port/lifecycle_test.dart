// Original code, not ported from d3-timer: clock lifecycle tests.

import 'package:flutter_d3_timer_port/d3_timer.dart';
import 'package:test/test.dart';

import '../support/fake_clock.dart';

void main() {
  late FakeClock clock;
  late TimerClock previous;
  setUp(() {
    clock = FakeClock();
    previous = setTimerClock(clock);
  });
  tearDown(() => setTimerClock(previous));

  test('zero is a valid cached timestamp', () {
    clock.time = 0;
    expect(now(), 0);
    clock.time = 1;
    expect(now(), 0);
    expect(clock.frames, 1);
    clock.advance(16);
    expect(now(), 17);
  });

  test(
    'clock replacement cancels registrations and detaches stopped nodes',
    () {
      var count = 0;
      final t = timer((_) {
        count++;
      });
      final other = FakeClock(time: 2000);
      expect(setTimerClock(other), same(clock));
      expect(clock.pending, 0);
      clock.advance(100);
      other.advance(100);
      expect(count, 0);
      t.restart((_) {
        count++;
      });
      timerFlush();
      expect(count, 1);
      t.stop();
    },
  );

  test('throwing synchronous callbacks restore flush guards', () {
    final t = timer((_) {
      throw StateError('callback');
    });
    expect(timerFlush, throwsStateError);
    t.stop();
    var count = 0;
    final next = timer((_) {
      count++;
    });
    clock.advance(17);
    expect(count, 1);
    next.stop();
    expect(() => setTimerClock(FakeClock()), returnsNormally);
  });

  test('clock replacement during flush is rejected atomically', () {
    late D3Timer t;
    t = timer((_) {
      expect(() => setTimerClock(FakeClock()), throwsStateError);
      t.stop();
    });
    timerFlush();
    clock.advance(17);
    expect(clock.pending, 0);
  });

  test('NaN and infinite deadlines remain dormant and can restart', () {
    var count = 0;
    final a = timer((_) {
      count++;
    }, double.nan);
    final b = timer((_) {
      count++;
    }, double.infinity);
    clock.advance(100);
    expect(count, 0);
    a.restart((_) {
      count++;
    });
    b.restart((_) {
      count++;
    });
    timerFlush();
    expect(count, 2);
    a.stop();
    b.stop();
  });

  test('120 Hz fake frames stay synchronized', () {
    final highRefresh = FakeClock(framePeriod: 1000 / 120);
    setTimerClock(highRefresh);
    final a = <double>[];
    final b = <double>[];
    timer(a.add);
    timer(b.add);
    highRefresh.advance(1000);
    expect(a, b);
    expect(a.length, inInclusiveRange(119, 120));
  });
}
