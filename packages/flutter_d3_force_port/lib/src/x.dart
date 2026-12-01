// Ported from d3-force v3.0.0 src/x.js (ISC, Mike Bostock).

/// Port of `src/x.js` of d3-force 3.0.0.
library;

import 'dart:typed_data';

import 'package:flutter_d3_force_port/src/constant.dart';
import 'package:flutter_d3_force_port/src/simulation.dart';

/// Creates a [ForceX] toward the constant coordinate [x].
ForceX<N> forceX<N extends SimulationNode>([double x = 0]) =>
    ForceX<N>(forceConstant<N>(x));

// DIVERGES(d3-force): adapt-force-typed-api, a class with typed accessors in
// place of a JavaScript function with getter-setter properties.
/// The x-positioning force: it pushes each node toward its target x with a
/// strength proportional to the distance.
final class ForceX<N extends SimulationNode>(NodeAccessor<N> x)
    implements Force<N> {
  /// Creates a positioning force toward the target x of the accessor [x].
  this;

  NodeAccessor<N> _x = x;
  NodeAccessor<N> _strength = forceConstant<N>(0.1);
  List<N>? _nodes;
  Float64List _strengths = Float64List(0);
  Float64List _xz = Float64List(0);

  @override
  void call(double alpha) {
    final nodes = _nodes!;
    final strengths = _strengths;
    final xz = _xz;
    for (var i = 0, n = nodes.length; i < n; ++i) {
      final node = nodes[i];
      node.vx += (xz[i] - node.x) * strengths[i] * alpha;
    }
  }

  void _initialize() {
    final nodes = _nodes;
    if (nodes == null) return;
    final n = nodes.length;
    final strengths = _strengths = Float64List(n);
    final xz = _xz = Float64List(n);
    for (var i = 0; i < n; ++i) {
      strengths[i] = (xz[i] = _x(nodes[i], i, nodes)).isNaN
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

  /// The accessor of the target x of each node.
  NodeAccessor<N> get x => _x;
  set x(NodeAccessor<N> value) {
    _x = value;
    _initialize();
  }

  /// Sets a constant target x.
  void xConst(double value) => x = forceConstant<N>(value);
}
