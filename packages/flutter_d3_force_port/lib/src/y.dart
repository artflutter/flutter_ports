// Ported from d3-force v3.0.0 src/y.js (ISC, Mike Bostock).

/// Port of `src/y.js` of d3-force 3.0.0.
library;

import 'dart:typed_data';

import 'package:flutter_d3_force_port/src/constant.dart';
import 'package:flutter_d3_force_port/src/simulation.dart';

/// Creates a [ForceY] toward the constant coordinate [y].
ForceY<N> forceY<N extends SimulationNode>([double y = 0]) =>
    ForceY<N>(forceConstant<N>(y));

// DIVERGES(d3-force): adapt-force-typed-api, a class with typed accessors in
// place of a JavaScript function with getter-setter properties.
/// The y-positioning force: it pushes each node toward its target y with a
/// strength proportional to the distance.
final class ForceY<N extends SimulationNode>(NodeAccessor<N> y)
    implements Force<N> {
  /// Creates a positioning force toward the target y of the accessor [y].
  this;

  NodeAccessor<N> _y = y;
  NodeAccessor<N> _strength = forceConstant<N>(0.1);
  List<N>? _nodes;
  Float64List _strengths = Float64List(0);
  Float64List _yz = Float64List(0);

  @override
  void call(double alpha) {
    final nodes = _nodes!;
    final strengths = _strengths;
    final yz = _yz;
    for (var i = 0, n = nodes.length; i < n; ++i) {
      final node = nodes[i];
      node.vy += (yz[i] - node.y) * strengths[i] * alpha;
    }
  }

  void _initialize() {
    final nodes = _nodes;
    if (nodes == null) return;
    final n = nodes.length;
    final strengths = _strengths = Float64List(n);
    final yz = _yz = Float64List(n);
    for (var i = 0; i < n; ++i) {
      strengths[i] = (yz[i] = _y(nodes[i], i, nodes)).isNaN
          ? 0
          : _strength(nodes[i], i, nodes);
    }
  }

  @override
  void initialize(List<N> nodes, ForceRandom random) {
    _nodes = nodes;
    _initialize();
  }

  /// The strength accessor (0.1 by default).
  NodeAccessor<N> get strength => _strength;
  set strength(NodeAccessor<N> value) {
    _strength = value;
    _initialize();
  }

  /// Sets a constant strength.
  void strengthConst(double value) => strength = forceConstant<N>(value);

  /// The accessor of the target y of each node.
  NodeAccessor<N> get y => _y;
  set y(NodeAccessor<N> value) {
    _y = value;
    _initialize();
  }

  /// Sets a constant target y.
  void yConst(double value) => y = forceConstant<N>(value);
}
