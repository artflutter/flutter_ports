// Original code, not ported from d3-transition: the twins of the faster forms.

import 'dart:typed_data';

import 'package:flutter_d3_color_port/d3_color.dart';
import 'package:flutter_d3_interpolate_port/d3_interpolate.dart';
import 'package:flutter_d3_timer_port/d3_timer.dart';
import 'package:flutter_d3_transition_port/d3_transition.dart';
import 'package:test/test.dart';

import '../support/clock_setup.dart';
import '../support/fake_clock.dart';
import 'twin/scenario.dart' as port;
import 'twin/scenario_baseline.dart' as baseline;

void main() {
  final clock = setUpFakeClock();

  // The frozen first port (test/support/baseline/) and the port with the
  // flat channels give the same events, the same tween values and the same
  // buffers in each frame (row adapt-transition-flat-channels). Each run
  // starts on a new clock at 1000 ms.
  for (var seed = 0; seed < 40; seed++) {
    test('the twin scenario $seed gives the trace of the baseline', () {
      final expected = baseline.runScenario(seed, clock().advance);
      final second = FakeClock();
      setTimerClock(second);
      final actual = port.runScenario(seed, second.advance);
      expect(actual, expected);
      expect(actual.length, greaterThan(60));
    });
  }

  /// The ARGB color of the flat channel of a tween from [a] to [b] at the
  /// eased time [t]: one tick of a running transition.
  int flat(int a, int b, double t) {
    final buffer = Uint32List(1)..[0] = a;
    final target = Object();
    transition([target])
        .duration(1000000000)
        .ease((_) => t)
        .tweenArgb('c', buffer, slot: (_, _, _) => 0, to: (_, _, _) => b);
    clock().advance(60);
    interrupt(target);
    return buffer[0];
  }

  test('an ARGB channel equals interpolateRgb with the gamma 1, rounded', () {
    const pairs = [
      (0xFF4682B4, 0x80A52A2A),
      (0x00000000, 0xFFFFFFFF),
      (0xFF102030, 0xFF102031),
      (0x40FF0000, 0xC00000FF),
    ];
    for (final (a, b) in pairs) {
      for (final t in [0.0, 0.1, 0.25, 1 / 3, 0.5, 0.9, 1.0, -0.2, 1.3]) {
        final c = interpolateRgb(_rgb(a), _rgb(b))(t);
        final mixed = flat(a, b, t);
        int byte(double v) => v.round().clamp(0, 255);
        expect(mixed >> 16 & 255, byte(c.r), reason: '$a $b $t');
        expect(mixed >> 8 & 255, byte(c.g), reason: '$a $b $t');
        expect(mixed & 255, byte(c.b), reason: '$a $b $t');
        expect(
          ((mixed >>> 24) - byte(c.opacity * 255)).abs(),
          lessThanOrEqualTo(1),
          reason: '$a $b $t',
        );
      }
    }
  });

  test('a number channel equals interpolateNumber', () {
    for (final (a, b) in const [(0.0, 1.0), (10.0, 90.0), (-3.5, 1e6)]) {
      for (final t in [0.0, 0.3, 0.5, 0.75, 1.0, -0.1, 1.2]) {
        final buffer = Float64List(1)..[0] = a;
        final target = Object();
        transition([target])
            .duration(1000000000)
            .ease((_) => t)
            .tweenBuffer('x', buffer, slot: (_, _, _) => 0, to: (_, _, _) => b);
        clock().advance(60);
        interrupt(target);
        expect(buffer[0], interpolateNumber(a, b)(t));
      }
    }
  });
}

Rgb _rgb(int argb) => Rgb(
  (argb >> 16 & 255).toDouble(),
  (argb >> 8 & 255).toDouble(),
  (argb & 255).toDouble(),
  (argb >>> 24) / 255,
);
