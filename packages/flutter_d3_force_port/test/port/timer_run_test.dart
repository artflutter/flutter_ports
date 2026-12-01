// Original code, not ported from d3-force: the timer-driven simulation.

import 'package:flutter_d3_force_port/d3_force.dart';
import 'package:test/test.dart';

import '../support/clock_setup.dart';
import 'd3_force_reference.dart';
import 'reference_case.dart';

void main() {
  final clock = setUpFakeClock();

  RefCase graph() => referenceCases.firstWhere((c) => c.name == 'graph');

  // The case 'graph' with the default simulation settings, as the generator
  // runs it, with its timer started again.
  ForceSimulation<SimulationNode> start() {
    final c = graph();
    return buildCase(
      RefCase(
        name: c.name,
        exact: c.exact,
        nodes: c.nodes,
        simulation: RefSimulation(),
        forces: c.forces,
        steps: c.steps,
        frames: c.frames,
      ),
    ).restart();
  }

  test('the timer ticks until alpha < alphaMin, then ends', () {
    final sim = start();
    var ticks = 0;
    var ends = 0;
    double? endAlpha;
    sim
      ..on('tick', (s) {
        expect(s, same(sim));
        ticks++;
      })
      ..on('end', (s) {
        ends++;
        endAlpha = s.alpha;
      });
    clock().advance(17.0 * 400);
    expect(ticks, timerRunTicks);
    expect(ends, 1);
    expect(endAlpha! < sim.alphaMin, isTrue);
    expect(frameOf(sim), timerRunFrame);
    clock().advance(17.0 * 10);
    expect(ticks, timerRunTicks);
  });

  test('stop halts the ticks and restart resumes them', () {
    final sim = start();
    var ticks = 0;
    sim.on('tick.count', (_) => ticks++);
    clock().advance(17.0 * 10);
    final before = ticks;
    expect(before, greaterThan(0));
    sim.stop();
    clock().advance(17.0 * 10);
    expect(ticks, before);
    sim.restart();
    clock().advance(17.0 * 10);
    expect(ticks, greaterThan(before));
    sim.stop();
  });

  test('reheat: alpha = 1 and restart after the end', () {
    final sim = start();
    var ends = 0;
    sim.on('end', (_) => ends++);
    clock().advance(17.0 * 400);
    expect(ends, 1);
    sim
      ..alpha = 1
      ..restart();
    clock().advance(17.0 * 400);
    expect(ends, 2);
  });

  test('a namespaced listener is replaced and removed by name', () {
    final sim = start()..stop();
    void a(ForceSimulation<SimulationNode> _) {}
    void b(ForceSimulation<SimulationNode> _) {}
    sim.on('tick.a', a);
    expect(sim.onGet('tick.a'), same(a));
    sim.on('tick.a', b);
    expect(sim.onGet('tick.a'), same(b));
    sim.onRemove('tick.a');
    expect(sim.onGet('tick.a'), isNull);
  });
}
