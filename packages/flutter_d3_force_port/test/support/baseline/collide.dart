// Original code, not ported from d3-force: baseline twin of src/collide.js.

/// Port of `src/collide.js` of d3-force 3.0.0.
library;

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_d3_quadtree_port/d3_quadtree.dart';

import 'constant.dart';
import 'jiggle.dart';
import 'simulation.dart';

double _x(SimulationNode d) => d.x + d.vx;
double _y(SimulationNode d) => d.y + d.vy;

/// Creates a [ForceCollide] with the constant [radius].
ForceCollide<N> forceCollide<N extends SimulationNode>([double radius = 1]) =>
    ForceCollide<N>(forceConstant<N>(radius));

final class _Quad() {
  double r = 0;
}

// First port: adapt-force-typed-api, a class with typed accessors in
// place of a JavaScript function with getter-setter properties.
/// The collision force: it treats each node as a circle of its radius and
/// pushes overlapping nodes apart.
final class ForceCollide<N extends SimulationNode>(NodeAccessor<N> radius)
    implements Force<N> {
  /// Creates a collision force with the radius accessor [radius].
  this;

  NodeAccessor<N> _radius = radius;
  List<N>? _nodes;
  Float64List _radii = Float64List(0);
  ForceRandom _random = _noRandom;
  final Expando<_Quad> _quads = Expando<_Quad>();
  late N _node;
  double _xi = 0;
  double _yi = 0;
  double _ri = 0;
  double _ri2 = 0;

  /// The strength of the force (1 by default).
  double strength = 1;

  /// The number of iterations of each tick (1 by default).
  int iterations = 1;

  static double _noRandom() => 0.5;

  @override
  void call(double alpha) {
    final nodes = _nodes!;
    final n = nodes.length;
    for (var k = 0; k < iterations; ++k) {
      final tree = Quadtree<N>(x: _x, y: _y, data: nodes)..visitAfter(_prepare);
      for (var i = 0; i < n; ++i) {
        final node = _node = nodes[i];
        _ri = _radii[node.index];
        _ri2 = _ri * _ri;
        _xi = node.x + node.vx;
        _yi = node.y + node.vy;
        tree.visit(_apply);
      }
    }
  }

  bool _apply(
    QuadtreeNode<N> quad,
    double x0,
    double y0,
    double x1,
    double y1,
  ) {
    var rj = _quads[quad]!.r;
    var r = _ri + rj;
    if (quad is QuadtreeLeafNode<N>) {
      final data = quad.data;
      final node = _node;
      if (data.index > node.index) {
        var x = _xi - data.x - data.vx;
        var y = _yi - data.y - data.vy;
        var l = x * x + y * y;
        if (l < r * r) {
          if (x == 0) {
            x = forceJiggle(_random);
            l += x * x;
          }
          if (y == 0) {
            y = forceJiggle(_random);
            l += y * y;
          }
          l = math.sqrt(l);
          l = (r - l) / l * strength;
          x *= l;
          y *= l;
          rj *= rj;
          r = rj / (_ri2 + rj);
          node
            ..vx += x * r
            ..vy += y * r;
          r = 1 - r;
          data
            ..vx -= x * r
            ..vy -= y * r;
        }
      }
      return false;
    }
    return x0 > _xi + r || x1 < _xi - r || y0 > _yi + r || y1 < _yi - r;
  }

  void _prepare(
    QuadtreeNode<N> node,
    double x0,
    double y0,
    double x1,
    double y1,
  ) {
    final quad = _quads[node] ??= _Quad();
    if (node is QuadtreeLeafNode<N>) {
      quad.r = _radii[node.data.index];
      return;
    }
    final internal = node as QuadtreeInternalNode<N>;
    quad.r = 0;
    for (var i = 0; i < 4; ++i) {
      final child = internal[i];
      if (child != null) {
        final r = _quads[child]!.r;
        if (r > quad.r) quad.r = r;
      }
    }
  }

  void _initialize() {
    final nodes = _nodes;
    if (nodes == null) return;
    final n = nodes.length;
    final radii = _radii = Float64List(n);
    for (var i = 0; i < n; ++i) {
      final node = nodes[i];
      radii[node.index] = _radius(node, i, nodes);
    }
  }

  @override
  void initialize(List<N> nodes, ForceRandom random) {
    _nodes = nodes;
    _random = random;
    _initialize();
  }

  /// The radius accessor (1 by default).
  NodeAccessor<N> get radius => _radius;
  set radius(NodeAccessor<N> value) {
    _radius = value;
    _initialize();
  }

  /// Sets a constant radius.
  void radiusConst(double value) => radius = forceConstant<N>(value);
}
