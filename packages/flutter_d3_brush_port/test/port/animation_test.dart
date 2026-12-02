// Original code, not ported from d3-brush: deterministic timer transitions.
import 'package:flutter_d3_brush_port/d3_brush.dart';
import 'package:flutter_d3_ease_port/d3_ease.dart';
import 'package:flutter_d3_timer_port/d3_timer.dart';
import 'package:test/test.dart';

import '../support/fake_clock.dart';

// Keep input steps separate so assertions and traces remain easy to compare.
// ignore_for_file: cascade_invocations

void main() {
  test('a start listener can interrupt a timed move before its first tick', () {
    final clock = FakeClock();
    final previous = setTimerClock(clock);
    addTearDown(() => setTimerClock(previous));
    final b = brush()..move(const BrushSelection2D(0, 0, 20, 20));
    b.on('start', (_) => b.interrupt());
    b.move(const BrushSelection2D(20, 20, 40, 40), duration: 100);
    clock.advance(200);
    expect(b.x0, 0);
  });
  test('interpolates, completes and interrupts with balanced events', () {
    final clock = FakeClock();
    final previous = setTimerClock(clock);
    addTearDown(() => setTimerClock(previous));
    final b = brush()..move(const BrushSelection2D(0, 0, 20, 20));
    final events = <BrushEventType>[];
    b.on('start brush end', (e) => events.add(e.type));
    b.move(const BrushSelection2D(20, 20, 40, 40), duration: 100);
    // The move starts at the first frame, 17 ms later, and eases its time
    // with easeCubic, the default of d3-transition.
    clock.advance(51);
    expect(b.x0, 20 * easeCubic(0.51));
    clock.advance(68);
    expect(b.x0, 20);
    expect(events.first, BrushEventType.start);
    expect(events.last, BrushEventType.end);
    b.move(const BrushSelection2D(40, 40, 60, 60), duration: 100);
    clock.advance(34);
    b.interrupt();
    final last = b.x0;
    clock.advance(200);
    expect(b.x0, last);
    expect(events.where((e) => e == BrushEventType.start).length, 2);
    expect(events.where((e) => e == BrushEventType.end).length, 2);
  });
}
