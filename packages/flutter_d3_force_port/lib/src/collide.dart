// Ported from d3-force v3.0.0 src/collide.js (ISC, Mike Bostock).

part of 'force_tree.dart';

/// Creates a [ForceCollide] with the constant [radius].
ForceCollide<N> forceCollide<N extends SimulationNode>([double radius = 1]) =>
    ForceCollide<N>(forceConstant<N>(radius));

// DIVERGES(d3-force): adapt-force-typed-api, a class with typed accessors in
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

  /// The strength of the force (1 by default).
  double strength = 1;

  /// The number of iterations of each tick (1 by default).
  int iterations = 1;

  // DIVERGES(d3-force): adapt-force-flat-quadtree, the quad property r in a
  // typed array by internal id, and the nodes in arrays by position.
  final _ForceTree _tree = _ForceTree();
  Float64List _r = Float64List(64);
  Float64List _x = Float64List(0);
  Float64List _y = Float64List(0);
  Float64List _vx = Float64List(0);
  Float64List _vy = Float64List(0);
  Float64List _radiusAt = Float64List(0);
  Int32List _index = Int32List(0);

  static double _noRandom() => 0.5;

  @override
  void call(double alpha) {
    final nodes = _nodes!;
    final n = nodes.length;
    final tree = _tree..reserve(n);
    if (_x.length < tree.px.length) {
      final size = tree.px.length;
      _x = Float64List(size);
      _y = Float64List(size);
      _vx = Float64List(size);
      _vy = Float64List(size);
      _radiusAt = Float64List(size);
      _index = Int32List(size);
    }
    final xs = _x;
    final ys = _y;
    final vxs = _vx;
    final vys = _vy;
    final radiusAt = _radiusAt;
    final index = _index;
    final radii = _radii;
    // DIVERGES(d3-force): adapt-force-flat-quadtree, the force reads each
    // node once and writes its velocity back after the iterations.
    for (var i = 0; i < n; ++i) {
      final node = nodes[i];
      xs[i] = node.x;
      ys[i] = node.y;
      vxs[i] = node.vx;
      vys[i] = node.vy;
      radiusAt[i] = radii[index[i] = node.index];
    }

    final px = tree.px;
    final py = tree.py;
    for (var k = 0; k < iterations; ++k) {
      for (var i = 0; i < n; ++i) {
        px[i] = xs[i] + vxs[i];
        py[i] = ys[i] + vys[i];
      }
      tree.build(n);
      _prepare();
      for (var i = 0; i < n; ++i) {
        _apply(i);
      }
    }

    for (var i = 0; i < n; ++i) {
      nodes[i]
        ..vx = vxs[i]
        ..vy = vys[i];
    }
  }

  // DIVERGES(d3-force): adapt-force-flat-quadtree, tree.visit(apply) as a
  // loop on a typed stack.
  void _apply(int i) {
    final tree = _tree;
    final root = tree.root;
    if (root == 0) return;
    final kids = tree.kids;
    final stack = tree.stack;
    final bounds = tree.bounds;
    final rOf = _r;
    final xs = _x;
    final ys = _y;
    final vxs = _vx;
    final vys = _vy;
    final radiusAt = _radiusAt;
    final index = _index;
    final strength = this.strength;
    final random = _random;
    final ri = radiusAt[i];
    final ri2 = ri * ri;
    final xi = xs[i] + vxs[i];
    final yi = ys[i] + vys[i];
    final nodeIndex = index[i];

    stack[0] = root;
    bounds
      ..[0] = tree.x0
      ..[1] = tree.y0
      ..[2] = tree.x1
      ..[3] = tree.y1;
    var sp = 1;
    while (sp > 0) {
      --sp;
      final quad = stack[sp];
      if (quad < 0) {
        final j = -quad - 1;
        var rj = radiusAt[j];
        var r = ri + rj;
        if (index[j] > nodeIndex) {
          var x = xi - xs[j] - vxs[j];
          var y = yi - ys[j] - vys[j];
          var l = x * x + y * y;
          if (l < r * r) {
            if (x == 0) {
              x = forceJiggle(random);
              l += x * x;
            }
            if (y == 0) {
              y = forceJiggle(random);
              l += y * y;
            }
            l = math.sqrt(l);
            l = (r - l) / l * strength;
            x *= l;
            y *= l;
            rj *= rj;
            r = rj / (ri2 + rj);
            vxs[i] += x * r;
            vys[i] += y * r;
            r = 1 - r;
            vxs[j] -= x * r;
            vys[j] -= y * r;
          }
        }
        continue;
      }
      final r = ri + rOf[quad];
      final b = 4 * sp;
      final x0 = bounds[b];
      final y0 = bounds[b + 1];
      final x1 = bounds[b + 2];
      final y1 = bounds[b + 3];
      if (x0 > xi + r || x1 < xi - r || y0 > yi + r || y1 < yi - r) continue;

      // Push the quadrants se, sw, ne, nw: the visit pops nw first.
      final xm = (x0 + x1) / 2;
      final ym = (y0 + y1) / 2;
      final base = 4 * quad;
      for (var c = 3; c >= 0; --c) {
        final child = kids[base + c];
        if (child == 0) continue;
        stack[sp] = child;
        final o = 4 * sp;
        final right = c & 1 != 0;
        final bottom = c & 2 != 0;
        bounds
          ..[o] = right ? xm : x0
          ..[o + 1] = bottom ? ym : y0
          ..[o + 2] = right ? x1 : xm
          ..[o + 3] = bottom ? y1 : ym;
        ++sp;
      }
    }
  }

  // DIVERGES(d3-force): adapt-force-flat-quadtree, visitAfter(prepare) as a
  // loop over the internal ids from the last one, a post-order.
  void _prepare() {
    final tree = _tree;
    final count = tree.count;
    if (_r.length <= count) {
      _r = Float64List(math.max(count + 1, _r.length * 2));
    }
    final kids = tree.kids;
    final rOf = _r;
    final radiusAt = _radiusAt;
    for (var id = count; id > 0; --id) {
      var r = 0.0;
      final base = 4 * id;
      for (var c = 0; c < 4; ++c) {
        final q = kids[base + c];
        if (q == 0) continue;
        final rq = q > 0 ? rOf[q] : radiusAt[-q - 1];
        if (rq > r) r = rq;
      }
      rOf[id] = r;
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
