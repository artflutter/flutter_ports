// Ported from d3-force v3.0.0 src/center.js (ISC, Mike Bostock).

/// Port of `src/center.js` of d3-force 3.0.0.
library;

import 'package:flutter_d3_force_port/src/simulation.dart';

/// Creates a [ForceCenter] at `(x, y)`.
ForceCenter<N> forceCenter<N extends SimulationNode>([
  double x = 0,
  double y = 0,
]) => ForceCenter<N>(x, y);

// DIVERGES(d3-force): adapt-force-typed-api, a class with fields in place of
// a JavaScript function with getter-setter properties.
/// The centering force: it moves all nodes so that their mean position is
/// at `(x, y)`, with no change of their velocities.
final class ForceCenter<N extends SimulationNode>([
  /// The x coordinate of the center.
  var double x = 0,

  /// The y coordinate of the center.
  var double y = 0,
]) implements Force<N> {
  /// Creates a centering force at `(x, y)`.
  this;

  List<N> _nodes = const [];

  /// The strength of the force (1 by default).
  double strength = 1;

  @override
  void call(double alpha) {
    final nodes = _nodes;
    final n = nodes.length;
    var sx = 0.0;
    var sy = 0.0;

    for (var i = 0; i < n; ++i) {
      final node = nodes[i];
      sx += node.x;
      sy += node.y;
    }

    sx = (sx / n - x) * strength;
    sy = (sy / n - y) * strength;
    for (var i = 0; i < n; ++i) {
      nodes[i]
        ..x -= sx
        ..y -= sy;
    }
  }

  @override
  void initialize(List<N> nodes, ForceRandom random) {
    _nodes = nodes;
  }
}
