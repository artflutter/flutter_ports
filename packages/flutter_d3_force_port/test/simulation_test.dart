// Ported from d3-force v3.0.0 test/simulation-test.js (ISC, Mike Bostock).

import 'package:flutter_d3_force_port/d3_force.dart';
import 'package:test/test.dart';

import 'asserts.dart';
import 'support/clock_setup.dart';

void main() {
  setUpFakeClock();

  // DIVERGES(d3-force): harness-force-typed-specs, the member list of the
  // typed class in place of Object.keys of the JavaScript object.
  test('forceSimulation() returns a simulation', () {
    final f = forceSimulation<SimulationNode>().stop();
    // Each of the 13 upstream keys, sorted: a member of the typed class.
    final members = <String, Object>{
      'alpha': f.alpha,
      'alphaDecay': f.alphaDecay,
      'alphaMin': f.alphaMin,
      'alphaTarget': f.alphaTarget,
      'find': f.find,
      'force': f.force,
      'nodes': f.nodes,
      'on': f.on,
      'randomSource': f.randomSource,
      'restart': f.restart,
      'stop': f.stop,
      'tick': f.tick,
      'velocityDecay': f.velocityDecay,
    };
    expect(members.keys.toList()..sort(), [
      'alpha',
      'alphaDecay',
      'alphaMin',
      'alphaTarget',
      'find',
      'force',
      'nodes',
      'on',
      'randomSource',
      'restart',
      'stop',
      'tick',
      'velocityDecay',
    ]);
  });

  test('simulation.nodes(nodes) initializes a simulation with indices & '
      'phyllotaxis positions, 0 speed', () {
    final f = forceSimulation<SimulationNode>().stop();
    final a = node();
    final b = node();
    final c = node();
    f.nodes = [a, b, c];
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
  });
}
