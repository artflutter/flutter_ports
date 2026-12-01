// Original code, not ported from d3-force: the timer clock of the specs.

import 'package:flutter_d3_timer_port/d3_timer.dart';
import 'package:test/test.dart';

import 'fake_clock.dart';

/// Installs a new [FakeClock] before each test of the file and restores the
/// previous clock after it (D3 ADR 0009 section 4).
///
/// A simulation starts a d3-timer timer in its constructor. With the fake
/// clock, no wall-clock alarm runs: the specs tick by hand.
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
