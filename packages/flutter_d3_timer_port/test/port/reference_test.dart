// Original code, not ported from d3-timer: parity with pinned Node traces.

import 'package:flutter_d3_timer_port/d3_timer.dart';
import 'package:test/test.dart';

import '../support/fake_clock.dart';
import 'timer_reference.dart';

void main() {
  for (var seed = 1; seed <= 64; seed++) {
    test('Node scheduling trace $seed', () {
      final clock = FakeClock();
      final previous = setTimerClock(clock);
      addTearDown(() => setTimerClock(previous));
      final trace = <String>[];
      final tasks = List<D3Timer?>.filled(8, null);
      var state = seed;
      int next() => state = state * 48271 % 2147483647;
      for (var step = 0; step < 100; step++) {
        final op = next() % 7;
        final id = next() % 8;
        final delay = (next() % 70).toDouble();
        void callback(double elapsed) =>
            trace.add('$id:${elapsed.toInt()}:${now().toInt()}');
        if (op < 3) {
          tasks[id]?.stop();
          tasks[id] = switch (op) {
            0 => timer(callback, delay),
            1 => timeout(callback, delay),
            _ => interval(callback, delay),
          };
        } else if (op == 3) {
          tasks[id]?.stop();
        } else if (op == 4) {
          tasks[id]?.restart(callback, delay);
        } else if (op == 5) {
          timerFlush();
        } else {
          clock.advance(delay);
        }
      }
      clock.advance(100);
      expect(trace, referenceTraces[seed - 1]);
    });
  }
}
