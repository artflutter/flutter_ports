// Original code, not ported from d3-force: a standalone typed example.
// ignore_for_file: avoid_print

import 'package:flutter_d3_force_port/d3_force.dart' as d3;

/// A node of the example: a person in a group.
final class Person(final String name, final int group) with d3.SimulationNode;

void main() {
  final people = [for (var i = 0; i < 12; ++i) Person('p$i', i % 3)];
  final links = [
    for (var i = 1; i < people.length; ++i)
      d3.SimulationLink(people[(i - 1) ~/ 2], people[i]),
  ];

  final simulation = d3.forceSimulation(people)
    ..force('link', d3.forceLink(links)..distanceConst(40))
    ..force('charge', d3.forceManyBody()..strengthConst(-60))
    ..force('center', d3.forceCenter())
    ..force('collide', d3.forceCollide(8))
    // Run by hand: no timer, 300 ticks to the default alphaMin.
    ..stop()
    ..tick(300);

  for (final p in simulation.nodes) {
    print('${p.name}: (${p.x.toStringAsFixed(1)}, ${p.y.toStringAsFixed(1)})');
  }
  final nearest = simulation.find(0, 0);
  print('Nearest to the center: ${nearest?.name}');
}
