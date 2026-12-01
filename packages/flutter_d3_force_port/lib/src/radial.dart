// Ported from d3-force v3.0.0 src/radial.js (ISC, Mike Bostock).

/// Port of `src/radial.js` of d3-force 3.0.0.
library;

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_d3_force_port/src/constant.dart';
import 'package:flutter_d3_force_port/src/simulation.dart';

/// Creates a [ForceRadial] toward the circle of the constant [radius] around
/// `(x, y)`.
ForceRadial<N> forceRadial<N extends SimulationNode>(
  double radius, [
  double x = 0,
  double y = 0,
]) => ForceRadial<N>(forceConstant<N>(radius), x, y);

// DIVERGES(d3-force): adapt-force-typed-api, a class with typed accessors in
// place of a JavaScript function with getter-setter properties.
/// The radial positioning force: it pushes each node toward the circle of its
/// radius around `(x, y)`.
final class ForceRadial<N extends SimulationNode>(
  NodeAccessor<N> radius, [

  /// The x coordinate of the center.
  var double x = 0,

  /// The y coordinate of the center.
  var double y = 0,
]) implements Force<N> {
  /// Creates a radial force toward the radius of the accessor [radius].
  this;

  NodeAccessor<N> _radius = radius;
  NodeAccessor<N> _strength = forceConstant<N>(0.1);
  List<N>? _nodes;
  Float64List _strengths = Float64List(0);
  Float64List _radiuses = Float64List(0);

  @override
  void call(double alpha) {
    final nodes = _nodes!;
    final strengths = _strengths;
    final radiuses = _radiuses;
    for (var i = 0, n = nodes.length; i < n; ++i) {
      final node = nodes[i];
      var dx = node.x - x;
      if (dx == 0 || dx.isNaN) dx = 1e-6;
      var dy = node.y - y;
      if (dy == 0 || dy.isNaN) dy = 1e-6;
      final r = math.sqrt(dx * dx + dy * dy);
      final k = (radiuses[i] - r) * strengths[i] * alpha / r;
      node
        ..vx += dx * k
        ..vy += dy * k;
    }
  }

  void _initialize() {
    final nodes = _nodes;
    if (nodes == null) return;
    final n = nodes.length;
    final strengths = _strengths = Float64List(n);
    final radiuses = _radiuses = Float64List(n);
    for (var i = 0; i < n; ++i) {
      radiuses[i] = _radius(nodes[i], i, nodes);
      strengths[i] = radiuses[i].isNaN ? 0 : _strength(nodes[i], i, nodes);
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

  /// The accessor of the target radius of each node.
  NodeAccessor<N> get radius => _radius;
  set radius(NodeAccessor<N> value) {
    _radius = value;
    _initialize();
  }

  /// Sets a constant target radius.
  void radiusConst(double value) => radius = forceConstant<N>(value);
}
