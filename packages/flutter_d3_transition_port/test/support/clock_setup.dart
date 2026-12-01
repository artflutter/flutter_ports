// Original code, not ported from d3-transition: the timer clock of the specs.

import 'package:flutter_d3_timer_port/d3_timer.dart';
import 'package:test/test.dart';

import 'fake_clock.dart';

/// Installs a new [FakeClock] before each test of the file and restores the
/// previous clock after it (D3 ADR 0009 section 4).
///
/// Each frame of the clock is 17 ms, as the `setTimeout(f, 17)` frames of
/// d3-timer in Node.js. No wall-clock alarm runs: the specs advance the
/// clock by hand.
FakeClock Function() setUpFakeClock() {
  late FakeClock clock;
  late TimerClock previous;
  setUp(() {
    clock = FakeClock();
    previous = setTimerClock(clock);
  });
  tearDown(() => setTimerClock(previous));
  return () => clock;
}
