// Ported from d3-force v3.0.0 test/find-test.js (ISC, Mike Bostock).

import 'package:flutter_d3_force_port/d3_force.dart';
import 'package:test/test.dart';

import 'asserts.dart';
import 'support/clock_setup.dart';

void main() {
  setUpFakeClock();

  test('simulation.find finds a node', () {
    final f = forceSimulation<SimulationNode>().stop();
    final a = node(x: 5, y: 0);
    final b = node(x: 10, y: 16);
    final c = node(x: -10, y: -4);
    f.nodes = [a, b, c];
    expect(f.find(0, 0), same(a));
    expect(f.find(0, 20), same(b));
  });

  test('simulation.find(x, y, radius) finds a node within radius', () {
    final f = forceSimulation<SimulationNode>().stop();
    final a = node(x: 5, y: 0);
    final b = node(x: 10, y: 16);
    final c = node(x: -10, y: -4);
    f.nodes = [a, b, c];
    expect(f.find(0, 0), same(a));
    expect(f.find(0, 0, 1), isNull);
    expect(f.find(0, 20), same(b));
  });
}
