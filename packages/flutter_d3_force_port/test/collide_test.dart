// Ported from d3-force v3.0.0 test/collide-test.js (ISC, Mike Bostock).

import 'package:flutter_d3_force_port/d3_force.dart';
import 'package:test/test.dart';

import 'asserts.dart';
import 'support/clock_setup.dart';

void main() {
  setUpFakeClock();

  test('forceCollide collides nodes', () {
    final collide = forceCollide<SimulationNode>(1);
    final f = forceSimulation<SimulationNode>()
        .force('collide', collide)
        .stop();
    final a = node();
    final b = node();
    final c = node();
    f
      ..nodes = [a, b, c]
      ..tick(10);
    assertNodeEqual(a, (
      index: 0,
      x: 7.0710678118654755,
      y: 0,
      vy: 0,
      vx: 0,
      fx: null,
      fy: null,
    ));
    assertNodeEqual(b, (
      index: 1,
      x: -9.03088751750192,
      y: 8.27303273571596,
      vy: 0,
      vx: 0,
      fx: null,
      fy: null,
    ));
    assertNodeEqual(c, (
      index: 2,
      x: 1.3823220809823638,
      y: -15.750847141167634,
      vy: 0,
      vx: 0,
      fx: null,
      fy: null,
    ));
    collide.radiusConst(100);
    f.tick(10);
    assertNodeEqual(a, (
      index: 0,
      x: 174.08616723117228,
      y: 66.51743051995625,
      vy: 0.26976816231064354,
      vx: 0.677346615710878,
      fx: null,
      fy: null,
    ));
    assertNodeEqual(b, (
      index: 1,
      x: -139.73606544743998,
      y: 95.69860503079263,
      vy: 0.3545632444404687,
      vx: -0.5300880593105067,
      fx: null,
      fy: null,
    ));
    assertNodeEqual(c, (
      index: 2,
      x: -34.9275994083864,
      y: -169.69384995620052,
      vy: -0.6243314067511122,
      vx: -0.1472585564003713,
      fx: null,
      fy: null,
    ));
  });

  test('forceCollide respects fixed positions', () {
    final collide = forceCollide<SimulationNode>(1);
    final f = forceSimulation<SimulationNode>()
        .force('collide', collide)
        .stop();
    final a = node(fx: 0, fy: 0);
    final b = node();
    final c = node();
    f
      ..nodes = [a, b, c]
      ..tick(10);
    assertNodeEqual(a, (fx: 0, fy: 0, index: 0, x: 0, y: 0, vy: 0, vx: 0));
    collide.radiusConst(100);
    f.tick(10);
    assertNodeEqual(a, (fx: 0, fy: 0, index: 0, x: 0, y: 0, vy: 0, vx: 0));
  });

  test('forceCollide jiggles equal positions', () {
    final collide = forceCollide<SimulationNode>(1);
    final f = forceSimulation<SimulationNode>()
        .force('collide', collide)
        .stop();
    final a = node(x: 0, y: 0);
    final b = node(x: 0, y: 0);
    f
      ..nodes = [a, b]
      ..tick();
    expect(a.x != b.x, isTrue);
    expect(a.y != b.y, isTrue);
    expect(a.vx, -b.vx);
    expect(a.vy, -b.vy);
  });

  test('forceCollide jiggles in a reproducible way', () {
    final nodes = List.generate(10, (_) => node(x: 0, y: 0));
    forceSimulation<SimulationNode>(nodes)
        .force('collide', forceCollide<SimulationNode>())
        .stop()
        .tick(50);
    assertNodeEqual(nodes[0], (
      x: -5.371433857229194,
      y: -2.6644608278592576,
      index: 0,
      vy: 0,
      vx: 0,
      fx: null,
      fy: null,
    ));
  });
}
