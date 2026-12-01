// Ported from d3-force v3.0.0 test/x-test.js (ISC, Mike Bostock).

import 'package:flutter_d3_force_port/d3_force.dart';
import 'package:test/test.dart';

import 'asserts.dart';
import 'support/clock_setup.dart';

/// A node with the extra targets `x0` and `y0` of the accessor tests.
final class _Node() extends SimulationNode {
  double x0 = double.nan;
  double y0 = double.nan;
}

_Node _node({
  required double x,
  required double y,
  double x0 = double.nan,
  double y0 = double.nan,
}) => _Node()
  ..x = x
  ..y = y
  ..x0 = x0
  ..y0 = y0;

void main() {
  setUpFakeClock();

  test('forceX centers nodes', () {
    final x = forceX<SimulationNode>(200);
    final f = forceSimulation<SimulationNode>().force('x', x).stop();
    final a = node(x: 100, y: 0);
    final b = node(x: 200, y: 0);
    final c = node(x: 300, y: 0);
    f
      ..nodes = [a, b, c]
      ..tick(30);
    expect(a.x > 190, isTrue);
    expect(a.vx > 0, isTrue);
    expect(b.x, 200);
    expect(b.vx, 0);
    expect(c.x < 210, isTrue);
    expect(c.vx < 0, isTrue);
  });

  test('forceY centers nodes', () {
    final y = forceY<SimulationNode>(200);
    final f = forceSimulation<SimulationNode>().force('y', y).stop();
    final a = node(y: 100, x: 0);
    final b = node(y: 200, x: 0);
    final c = node(y: 300, x: 0);
    f
      ..nodes = [a, b, c]
      ..tick(30);
    expect(a.y > 190, isTrue);
    expect(a.vy > 0, isTrue);
    expect(b.y, 200);
    expect(b.vy, 0);
    expect(c.y < 210, isTrue);
    expect(c.vy < 0, isTrue);
  });

  test('forceX respects fixed positions', () {
    final x = forceX<SimulationNode>(200);
    final f = forceSimulation<SimulationNode>().force('x', x).stop();
    final a = node(fx: 0, fy: 0);
    final b = node();
    final c = node();
    f
      ..nodes = [a, b, c]
      ..tick();
    assertNodeEqual(a, (fx: 0, fy: 0, index: 0, x: 0, y: 0, vy: 0, vx: 0));
  });

  test('forceY respects fixed positions', () {
    final y = forceX<SimulationNode>(200);
    final f = forceSimulation<SimulationNode>().force('y', y).stop();
    final a = node(fx: 0, fy: 0);
    final b = node();
    final c = node();
    f
      ..nodes = [a, b, c]
      ..tick();
    assertNodeEqual(a, (fx: 0, fy: 0, index: 0, x: 0, y: 0, vy: 0, vx: 0));
  });

  test('forceX.x() accessor', () {
    final x = forceX<_Node>()..x = (d, _, _) => d.x0;
    final f = forceSimulation<_Node>().force('x', x).stop();
    final a = _node(x: 100, y: 0, x0: 300);
    final b = _node(x: 200, y: 0, x0: 200);
    final c = _node(x: 300, y: 0, x0: 100);
    f
      ..nodes = [a, b, c]
      ..tick(30);
    expect(a.x > 290, isTrue);
    expect(a.vx > 0, isTrue);
    expect(b.x, 200);
    expect(b.vx, 0);
    expect(c.x < 110, isTrue);
    expect(c.vx < 0, isTrue);
  });

  test('forceY.y() accessor', () {
    final y = forceY<_Node>()..y = (d, _, _) => d.y0;
    final f = forceSimulation<_Node>().force('y', y).stop();
    final a = _node(y: 100, x: 0, y0: 300);
    final b = _node(y: 200, x: 0, y0: 200);
    final c = _node(y: 300, x: 0, y0: 100);
    f
      ..nodes = [a, b, c]
      ..tick(30);
    expect(a.y > 290, isTrue);
    expect(a.vy > 0, isTrue);
    expect(b.y, 200);
    expect(b.vy, 0);
    expect(c.y < 110, isTrue);
    expect(c.vy < 0, isTrue);
  });
}
