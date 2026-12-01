// Original code, not ported from d3-force: the Flutter repaint bridge.

import 'package:flutter_d3_force_port/flutter_d3_force_port.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/clock_setup.dart';

void main() {
  final clock = setUpFakeClock();

  test('the notifier notifies at each tick and at the end', () {
    final sim = forceSimulation<SimulationNode>([
      for (var i = 0; i < 10; ++i) SimulationNode(),
    ])..force('charge', forceManyBody());
    final notifier = ForceSimulationNotifier(sim);
    var notified = 0;
    var ends = 0;
    notifier.addListener(() => notified++);
    sim.on('end.test', (_) => ends++);
    clock().advance(17.0 * 400);
    expect(ends, 1);
    // 300 ticks and one end.
    expect(notified, 301);
    expect(notifier.ticks, 301);
    notifier.dispose();
  });

  test('dispose removes only the listeners of its namespace', () {
    final sim = forceSimulation<SimulationNode>([SimulationNode()]);
    void other(ForceSimulation<SimulationNode> _) {}
    sim.on('tick.other', other);
    final notifier = ForceSimulationNotifier(sim, name: 'paint');
    expect(sim.onGet('tick.paint'), isNotNull);
    notifier.dispose();
    expect(sim.onGet('tick.paint'), isNull);
    expect(sim.onGet('end.paint'), isNull);
    expect(sim.onGet('tick.other'), same(other));
    sim.stop();
  });
}
