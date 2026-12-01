// Original code, not ported from d3-timer: frozen baseline queue twin tests.

import 'package:flutter_d3_timer_port/d3_timer.dart' as fast;
import 'package:test/test.dart';

import '../support/baseline_timer.dart' as base;
import '../support/fake_clock.dart';

void main() {
  for (var seed = 1; seed <= 32; seed++) {
    test('linked queue baseline twin $seed', () {
      final fastClock = FakeClock();
      final baseClock = FakeClock();
      final previous = fast.setTimerClock(fastClock);
      final previousBase = base.setTimerClock(baseClock);
      addTearDown(() {
        fast.setTimerClock(previous);
        base.setTimerClock(previousBase);
      });
      final fastTrace = <double>[];
      final baseTrace = <double>[];
      final fastTasks = List.generate(32, (_) => fast.D3Timer());
      final baseTasks = List.generate(32, (_) => base.D3Timer());
      var state = seed;
      int next() => state = state * 48271 % 2147483647;
      for (var step = 0; step < 200; step++) {
        final id = next() % 32;
        final op = next() % 4;
        final delay = (next() % 100).toDouble();
        switch (op) {
          case 0:
            fastTasks[id].restart((e) => fastTrace.add(id * 10000 + e), delay);
            baseTasks[id].restart((e) => baseTrace.add(id * 10000 + e), delay);
          case 1:
            fastTasks[id].stop();
            baseTasks[id].stop();
          case 2:
            fast.timerFlush();
            base.timerFlush();
          case 3:
            fastClock.advance(delay);
            baseClock.advance(delay);
        }
      }
      expect(fastTrace, baseTrace);
      expect(fastClock.frames, baseClock.frames);
      expect(fastClock.delays, baseClock.delays);
    });
  }
}
