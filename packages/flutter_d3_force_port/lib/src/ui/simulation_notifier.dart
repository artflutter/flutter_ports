// Original code, not ported from d3-force: a Flutter repaint bridge.

import 'package:flutter/foundation.dart';
import 'package:flutter_d3_force_port/d3_force.dart';

/// A [ChangeNotifier] that notifies its listeners at each `tick` and `end`
/// event of a [ForceSimulation].
///
/// Give it to `CustomPainter(repaint: notifier)`: the painter then repaints
/// at each tick of the simulation, with no widget rebuild. The notifier
/// listens with the namespace [name], so other listeners of the simulation
/// stay. [dispose] removes its listeners.
final class ForceSimulationNotifier<N extends SimulationNode>(
  /// The simulation of the notifier.
  final ForceSimulation<N> simulation, {

  /// The listener namespace of the notifier.
  final String name = 'flutter',
}) extends ChangeNotifier {
  /// Listens to [simulation] with the namespace [name].
  this {
    simulation.on('tick.$name end.$name', _notify);
  }

  /// The number of ticks since the notifier was created.
  int ticks = 0;

  void _notify(ForceSimulation<N> simulation) {
    ticks++;
    notifyListeners();
  }

  @override
  void dispose() {
    simulation.onRemove('tick.$name end.$name');
    super.dispose();
  }
}
