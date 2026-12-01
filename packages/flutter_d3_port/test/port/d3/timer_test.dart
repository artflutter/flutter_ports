// Original code, not ported from D3: smoke test of the bundle timer exports.

import 'package:flutter_d3_port/d3.dart';
import 'package:test/test.dart';

void main() {
  test('the bundle exports typed d3-timer scheduling', () {
    final previous = setTimerClock(AsyncTimerClock());
    addTearDown(() => setTimerClock(previous));
    final calls = <String>[];
    late D3Timer t;
    t = timer(
      (elapsed) {
        expect(elapsed, greaterThanOrEqualTo(0));
        calls.add('timer');
        t.stop();
      },
      0,
      0,
    );
    timeout((_) => calls.add('timeout'), 0, 0);
    final repeating = interval((_) => calls.add('interval'), 0, 0);
    timerFlush();
    repeating.stop();
    expect(calls, ['timer', 'timeout', 'interval']);
    expect(d3TimerVersion, '3.0.1');
  });
}
