// Ported from d3-force v3.0.0 test/center-test.js (ISC, Mike Bostock).

import 'package:flutter_d3_force_port/d3_force.dart';
import 'package:test/test.dart';

import 'asserts.dart';
import 'support/clock_setup.dart';

void main() {
  setUpFakeClock();

  test('forceCenter repositions nodes', () {
    final center = forceCenter<SimulationNode>(0, 0);
    final f = forceSimulation<SimulationNode>().force('center', center).stop();
    final a = node(x: 100, y: 0);
    final b = node(x: 200, y: 0);
    final c = node(x: 300, y: 0);
    f
      ..nodes = [a, b, c]
      ..tick();
    assertNodeEqual(a, (
      index: 0,
      x: -100,
      y: 0,
      vy: 0,
      vx: 0,
      fx: null,
      fy: null,
    ));
    assertNodeEqual(b, (
      index: 1,
      x: 0,
      y: 0,
      vy: 0,
      vx: 0,
      fx: null,
      fy: null,
    ));
    assertNodeEqual(c, (
      index: 2,
      x: 100,
      y: 0,
      vy: 0,
      vx: 0,
      fx: null,
      fy: null,
    ));
  });

  test('forceCenter respects fixed positions', () {
    final center = forceCenter<SimulationNode>();
    final f = forceSimulation<SimulationNode>().force('center', center).stop();
    final a = node(fx: 0, fy: 0);
    final b = node();
    final c = node();
    f
      ..nodes = [a, b, c]
      ..tick();
    assertNodeEqual(a, (fx: 0, fy: 0, index: 0, x: 0, y: 0, vy: 0, vx: 0));
  });
}
