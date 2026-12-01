// Original code, not ported from d3-force: baseline twin of src/manyBody.js.
// ignore_for_file: file_names

/// Port of `src/manyBody.js` of d3-force 3.0.0.
library;

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_d3_quadtree_port/d3_quadtree.dart';

import 'constant.dart';
import 'jiggle.dart';
import 'simulation.dart';

/// Creates a [ForceManyBody] with the strength -30.
ForceManyBody<N> forceManyBody<N extends SimulationNode>() =>
    ForceManyBody<N>();

double _x(SimulationNode d) => d.x;
double _y(SimulationNode d) => d.y;

final class _Quad() {
  double value = 0;
  double x = 0;
  double y = 0;
}

// First port: adapt-force-typed-api, a class with typed accessors in
// place of a JavaScript function with getter-setter properties.
/// The many-body force: each node attracts (positive strength) or repels
/// (negative strength) each other node, with the Barnes-Hut approximation.
final class ForceManyBody<N extends SimulationNode>() implements Force<N> {
  /// Creates a many-body force with the strength -30.
  this;

  List<N>? _nodes;
  late N _node;
  ForceRandom _random = _noRandom;
  double _alpha = 0;
  NodeAccessor<N> _strength = forceConstant<N>(-30);
  Float64List _strengths = Float64List(0);
  double _distanceMin2 = 1;
  double _distanceMax2 = double.infinity;
  double _theta2 = 0.81;
  final Expando<_Quad> _quads = Expando<_Quad>();

  static double _noRandom() => 0.5;

  @override
  void call(double alpha) {
    final nodes = _nodes!;
    final tree = Quadtree<N>(x: _x, y: _y, data: nodes)
      ..visitAfter(_accumulate);
    _alpha = alpha;
    for (var i = 0, n = nodes.length; i < n; ++i) {
      _node = nodes[i];
      tree.visit(_apply);
    }
  }

  void _initialize() {
    final nodes = _nodes;
    if (nodes == null) return;
    final n = nodes.length;
    final strengths = _strengths = Float64List(n);
    for (var i = 0; i < n; ++i) {
      final node = nodes[i];
      strengths[node.index] = _strength(node, i, nodes);
    }
  }

  _Quad _quad(QuadtreeNode<N> node) => _quads[node] ??= _Quad();

  void _accumulate(
    QuadtreeNode<N> node,
    double x0,
    double y0,
    double x1,
    double y1,
  ) {
    final quad = _quad(node);
    var strength = 0.0;

    // For internal nodes, accumulate forces from child quadrants.
    if (node is QuadtreeInternalNode<N>) {
      var weight = 0.0;
      var x = 0.0;
      var y = 0.0;
      for (var i = 0; i < 4; ++i) {
        final child = node[i];
        if (child == null) continue;
        final q = _quad(child);
        final c = q.value.abs();
        if (c != 0 && !c.isNaN) {
          strength += q.value;
          weight += c;
          x += c * q.x;
          y += c * q.y;
        }
      }
      quad
        ..x = x / weight
        ..y = y / weight;
    }
    // For leaf nodes, accumulate forces from coincident quadrants.
    else if (node is QuadtreeLeafNode<N>) {
      quad
        ..x = node.data.x
        ..y = node.data.y;
      QuadtreeLeafNode<N>? q = node;
      do {
        strength += _strengths[q!.data.index];
      } while ((q = q.next) != null);
    }

    quad.value = strength;
  }

  bool _apply(
    QuadtreeNode<N> node,
    double x1,
    double y0,
    double x2,
    double y1,
  ) {
    final quad = _quads[node]!;
    final value = quad.value;
    if (value == 0 || value.isNaN) return true;

    final target = _node;
    var x = quad.x - target.x;
    var y = quad.y - target.y;
    var w = x2 - x1;
    var l = x * x + y * y;

    // Apply the Barnes-Hut approximation if possible.
    // Limit forces for very close nodes; randomize direction if coincident.
    if (w * w / _theta2 < l) {
      if (l < _distanceMax2) {
        if (x == 0) {
          x = forceJiggle(_random);
          l += x * x;
        }
        if (y == 0) {
          y = forceJiggle(_random);
          l += y * y;
        }
        if (l < _distanceMin2) l = math.sqrt(_distanceMin2 * l);
        target
          ..vx += x * value * _alpha / l
          ..vy += y * value * _alpha / l;
      }
      return true;
    }
    // Otherwise, process points directly.
    else if (node is QuadtreeInternalNode<N> || l >= _distanceMax2) {
      return false;
    }

    final leaf = node as QuadtreeLeafNode<N>;
    // Limit forces for very close nodes; randomize direction if coincident.
    if (!identical(leaf.data, target) || leaf.next != null) {
      if (x == 0) {
        x = forceJiggle(_random);
        l += x * x;
      }
      if (y == 0) {
        y = forceJiggle(_random);
        l += y * y;
      }
      if (l < _distanceMin2) l = math.sqrt(_distanceMin2 * l);
    }

    QuadtreeLeafNode<N>? q = leaf;
    do {
      if (!identical(q!.data, target)) {
        w = _strengths[q.data.index] * _alpha / l;
        target
          ..vx += x * w
          ..vy += y * w;
      }
    } while ((q = q.next) != null);
    return false;
  }

  @override
  void initialize(List<N> nodes, ForceRandom random) {
    _nodes = nodes;
    _random = random;
    _initialize();
  }

  /// The strength accessor (-30 by default).
  ///
  /// A negative strength repels, and a positive strength attracts.
  NodeAccessor<N> get strength => _strength;
  set strength(NodeAccessor<N> value) {
    _strength = value;
    _initialize();
  }

  /// Sets a constant strength.
  void strengthConst(double value) => strength = forceConstant<N>(value);

  /// The minimum distance between nodes (1 by default).
  ///
  /// It limits the force between two very close nodes.
  double get distanceMin => math.sqrt(_distanceMin2);
  set distanceMin(double value) => _distanceMin2 = value * value;

  /// The maximum distance between nodes (infinity by default).
  double get distanceMax => math.sqrt(_distanceMax2);
  set distanceMax(double value) => _distanceMax2 = value * value;

  /// The Barnes-Hut criterion (0.9 by default).
  double get theta => math.sqrt(_theta2);
  set theta(double value) => _theta2 = value * value;
}
