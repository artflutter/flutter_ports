// Ported from d3-force v3.0.0 src/manyBody.js (ISC, Mike Bostock).

part of 'force_tree.dart';

/// Creates a [ForceManyBody] with the strength -30.
ForceManyBody<N> forceManyBody<N extends SimulationNode>() =>
    ForceManyBody<N>();

// DIVERGES(d3-force): adapt-force-typed-api, a class with typed accessors in
// place of a JavaScript function with getter-setter properties.
/// The many-body force: each node attracts (positive strength) or repels
/// (negative strength) each other node, with the Barnes-Hut approximation.
final class ForceManyBody<N extends SimulationNode>() implements Force<N> {
  /// Creates a many-body force with the strength -30.
  this;

  List<N>? _nodes;
  ForceRandom _random = _noRandom;
  NodeAccessor<N> _strength = forceConstant<N>(-30);
  Float64List _strengths = Float64List(0);
  double _distanceMin2 = 1;
  double _distanceMax2 = double.infinity;
  double _theta2 = 0.81;

  // DIVERGES(d3-force): adapt-force-flat-quadtree, the quad properties value,
  // x and y in typed arrays: by internal id, and by position for a leaf.
  final _ForceTree _tree = _ForceTree();
  Float64List _value = Float64List(64);
  Float64List _cx = Float64List(64);
  Float64List _cy = Float64List(64);
  Float64List _leafValue = Float64List(0);
  Float64List _strengthAt = Float64List(0);

  static double _noRandom() => 0.5;

  @override
  void call(double alpha) {
    final nodes = _nodes!;
    final n = nodes.length;
    final tree = _tree..reserve(n);
    if (_strengthAt.length < tree.px.length) {
      _strengthAt = Float64List(tree.px.length);
      _leafValue = Float64List(tree.px.length);
    }
    final px = tree.px;
    final py = tree.py;
    final strengthAt = _strengthAt;
    final strengths = _strengths;
    // DIVERGES(d3-force): adapt-force-flat-quadtree, the positions and the
    // strengths by position, read once for the build and the visits.
    for (var i = 0; i < n; ++i) {
      final node = nodes[i];
      px[i] = node.x;
      py[i] = node.y;
      strengthAt[i] = strengths[node.index];
    }
    tree.build(n);
    _accumulate();
    for (var i = 0; i < n; ++i) {
      _apply(nodes[i], i, alpha);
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

  /// The sum of the strengths of the coincident chain of the leaf [j].
  double _chain(int j) {
    final next = _tree.next;
    final strengthAt = _strengthAt;
    var strength = 0.0;
    var q = j;
    do {
      strength += strengthAt[q];
    } while ((q = next[q]) >= 0);
    return strength;
  }

  // DIVERGES(d3-force): adapt-force-flat-quadtree, visitAfter(accumulate) as
  // a loop over the internal ids from the last one, a post-order.
  void _accumulate() {
    final tree = _tree;
    final count = tree.count;
    if (_value.length <= count) {
      final size = math.max(count + 1, _value.length * 2);
      _value = Float64List(size);
      _cx = Float64List(size);
      _cy = Float64List(size);
    }
    final kids = tree.kids;
    final px = tree.px;
    final py = tree.py;
    final valueOf = _value;
    final cxOf = _cx;
    final cyOf = _cy;
    final leafValue = _leafValue;
    if (tree.root < 0) {
      final j = -tree.root - 1;
      leafValue[j] = _chain(j);
    }
    for (var id = count; id > 0; --id) {
      // For internal nodes, accumulate forces from child quadrants.
      var strength = 0.0;
      var weight = 0.0;
      var x = 0.0;
      var y = 0.0;
      final base = 4 * id;
      for (var i = 0; i < 4; ++i) {
        final q = kids[base + i];
        if (q == 0) continue;
        double value;
        double qx;
        double qy;
        if (q > 0) {
          value = valueOf[q];
          qx = cxOf[q];
          qy = cyOf[q];
        } else {
          // For leaf nodes, accumulate forces from coincident quadrants.
          final j = -q - 1;
          value = leafValue[j] = _chain(j);
          qx = px[j];
          qy = py[j];
        }
        final c = value.abs();
        if (c != 0 && !c.isNaN) {
          strength += value;
          weight += c;
          x += c * qx;
          y += c * qy;
        }
      }
      cxOf[id] = x / weight;
      cyOf[id] = y / weight;
      valueOf[id] = strength;
    }
  }

  // DIVERGES(d3-force): adapt-force-flat-quadtree, tree.visit(apply) as a
  // loop on a typed stack, with the velocity of the node in locals.
  void _apply(N node, int i, double alpha) {
    final tree = _tree;
    final root = tree.root;
    if (root == 0) return;
    final kids = tree.kids;
    final next = tree.next;
    final px = tree.px;
    final py = tree.py;
    final valueOf = _value;
    final cxOf = _cx;
    final cyOf = _cy;
    final leafValue = _leafValue;
    final strengthAt = _strengthAt;
    final stack = tree.stack;
    final bounds = tree.bounds;
    final theta2 = _theta2;
    final distanceMin2 = _distanceMin2;
    final distanceMax2 = _distanceMax2;
    final random = _random;
    final nodeX = node.x;
    final nodeY = node.y;
    var vx = node.vx;
    var vy = node.vy;

    // The stack keeps the x bounds of each quad: apply reads only its width.
    stack[0] = root;
    bounds
      ..[0] = tree.x0
      ..[1] = tree.x1;
    var sp = 1;
    while (sp > 0) {
      --sp;
      final quad = stack[sp];
      final x1 = bounds[2 * sp];
      final x2 = bounds[2 * sp + 1];
      final internal = quad > 0;
      final j = internal ? 0 : -quad - 1;
      final value = internal ? valueOf[quad] : leafValue[j];
      if (value == 0 || value.isNaN) continue;

      var x = (internal ? cxOf[quad] : px[j]) - nodeX;
      var y = (internal ? cyOf[quad] : py[j]) - nodeY;
      var w = x2 - x1;
      var l = x * x + y * y;

      // Apply the Barnes-Hut approximation if possible.
      // Limit forces for very close nodes; randomize direction if coincident.
      if (w * w / theta2 < l) {
        if (l < distanceMax2) {
          if (x == 0) {
            x = forceJiggle(random);
            l += x * x;
          }
          if (y == 0) {
            y = forceJiggle(random);
            l += y * y;
          }
          if (l < distanceMin2) l = math.sqrt(distanceMin2 * l);
          vx += x * value * alpha / l;
          vy += y * value * alpha / l;
        }
        continue;
      }

      // Otherwise, process points directly.
      if (internal) {
        // Push the quadrants se, sw, ne, nw: the visit pops nw first.
        final xm = (x1 + x2) / 2;
        final base = 4 * quad;
        for (var c = 3; c >= 0; --c) {
          final child = kids[base + c];
          if (child == 0) continue;
          stack[sp] = child;
          final b = 2 * sp;
          if (c & 1 == 0) {
            bounds
              ..[b] = x1
              ..[b + 1] = xm;
          } else {
            bounds
              ..[b] = xm
              ..[b + 1] = x2;
          }
          ++sp;
        }
        continue;
      }
      if (l >= distanceMax2) continue;

      // Limit forces for very close nodes; randomize direction if coincident.
      if (j != i || next[j] >= 0) {
        if (x == 0) {
          x = forceJiggle(random);
          l += x * x;
        }
        if (y == 0) {
          y = forceJiggle(random);
          l += y * y;
        }
        if (l < distanceMin2) l = math.sqrt(distanceMin2 * l);
      }

      var q = j;
      do {
        if (q != i) {
          w = strengthAt[q] * alpha / l;
          vx += x * w;
          vy += y * w;
        }
      } while ((q = next[q]) >= 0);
    }
    node
      ..vx = vx
      ..vy = vy;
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
