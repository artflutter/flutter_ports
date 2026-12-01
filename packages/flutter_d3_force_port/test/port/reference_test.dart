// Original code, not ported from d3-force: parity with upstream in Node.js.

import 'package:flutter_d3_force_port/d3_force.dart';
import 'package:test/test.dart';

import '../support/clock_setup.dart';
import 'd3_force_reference.dart';
import 'reference_case.dart';

// The start positions on the phyllotaxis spiral take cos and sin of
// dart:math, whose last bit can differ from V8 (row
// platform-force-trig-last-bit). The cases with that start compare within
// this relative tolerance; each other case compares each value exactly.
const double _trigTolerance = 1e-9;

bool _same(double a, double b) => a == b || (a.isNaN && b.isNaN);

bool _close(double a, double b) =>
    _same(a, b) || (a - b).abs() <= _trigTolerance * (1 + b.abs());

void main() {
  setUpFakeClock();

  test('the reference data comes from the reference engine', () {
    expect(referenceNode, 'v24.22.1 arm64');
  });

  for (final c in referenceCases) {
    test('${c.name}: tick-by-tick frames', () {
      final frames = runCase(c, buildCase(c));
      expect(frames.length, c.frames.length);
      for (var f = 0; f < frames.length; ++f) {
        final actual = frames[f];
        final expected = c.frames[f];
        expect(actual.length, expected.length);
        for (var i = 0; i < actual.length; ++i) {
          final ok = c.exact
              ? _same(actual[i], expected[i])
              : _close(actual[i], expected[i]);
          if (!ok) {
            fail(
              '${c.name}: frame $f, value $i (node ${(i - 1) ~/ 4}, '
              '${const ['x', 'y', 'vx', 'vy'][(i - 1) % 4]}): '
              '${actual[i]} != ${expected[i]}',
            );
          }
        }
      }
    });
  }

  test('find: 40 queries with and without radius', () {
    final sim = forceSimulation<SimulationNode>(makeNodes(findNodes)).stop();
    for (final (x, y, radius, index) in findQueries) {
      expect(
        sim.find(x, y, radius)?.index ?? -1,
        index,
        reason: '($x, $y, $radius)',
      );
    }
  });
}
