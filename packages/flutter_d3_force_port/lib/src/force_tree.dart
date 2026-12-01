// Original code, not ported from d3-force: the flat quadtree of the forces.

/// The library of the two quadtree forces, [ForceCollide] (`collide.dart`)
/// and [ForceManyBody] (`manyBody.dart`), and of their private flat
/// quadtree (D3 ADR 0034).
library;

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_d3_force_port/src/constant.dart';
import 'package:flutter_d3_force_port/src/jiggle.dart';
import 'package:flutter_d3_force_port/src/simulation.dart';

part 'collide.dart';
part 'manyBody.dart';

// DIVERGES(d3-force): adapt-force-flat-quadtree, typed arrays in place of
// the quad objects of d3-quadtree and their added properties.
/// A quadtree of node positions in typed arrays, which the forces build
/// again at each tick with no allocation.
///
/// [build] repeats `quadtree(nodes, x, y)` of d3-quadtree 3.0.1: the extent
/// of `addAll` and `cover`, then `add` of each node in order. The tree thus
/// has the upstream quadrants, leaves and coincident chains, and a traversal
/// of the forces visits them in the upstream order.
///
/// A leaf is the position `j` of its first datum in the node list; [next]
/// links the coincident data, newest first, as `leaf.next`. An internal node
/// has an id from 1, and the four entries of [kids] at `4 * id` are its
/// quadrants: 0 for none, an internal id, or `-(j + 1)` for a leaf. A child
/// has a larger id than its parent: a loop from the last id down to 1 is a
/// post-order, as `visitAfter`.
final class _ForceTree() {
  /// The x of each datum at the build, by position.
  Float64List px = Float64List(0);

  /// The y of each datum at the build, by position.
  Float64List py = Float64List(0);

  /// The next coincident datum of each datum, or -1.
  Int32List next = Int32List(0);

  /// The four quadrants of each internal node.
  Int32List kids = Int32List(256);

  /// The number of internal nodes.
  int count = 0;

  /// The root: 0 for an empty tree, an internal id, or a leaf.
  int root = 0;

  /// The extent of the tree.
  double x0 = double.nan;
  double y0 = double.nan;
  double x1 = double.nan;
  double y1 = double.nan;

  /// The traversal stack: a node and its bounds `x0, y0, x1, y1`.
  Int32List stack = Int32List(64);
  Float64List bounds = Float64List(256);

  int _depth = 0;

  /// Makes room for [n] data.
  void reserve(int n) {
    if (px.length >= n) return;
    final size = math.max(n, px.length * 2);
    px = Float64List(size);
    py = Float64List(size);
    next = Int32List(size);
  }

  /// The capacity of [kids] for internal ids up to [id].
  void _reserveIds(int id) {
    final need = 4 * id + 4;
    if (kids.length >= need) return;
    final grown = Int32List(math.max(need, kids.length * 2))
      ..setRange(0, kids.length, kids);
    kids = grown;
  }

  /// Builds the tree of the first [n] data of [px] and [py], with no NaN
  /// datum, as `quadtree(nodes, x, y)`.
  void build(int n) {
    count = 0;
    root = 0;
    _depth = 0;
    final px = this.px;
    final py = this.py;

    // addAll: the extent of the valid points.
    var ex0 = double.infinity;
    var ey0 = double.infinity;
    var ex1 = double.negativeInfinity;
    var ey1 = double.negativeInfinity;
    for (var i = 0; i < n; ++i) {
      final x = px[i];
      final y = py[i];
      if (x.isNaN || y.isNaN) continue;
      if (x < ex0) ex0 = x;
      if (x > ex1) ex1 = x;
      if (y < ey0) ey0 = y;
      if (y > ey1) ey1 = y;
    }
    if (ex0 > ex1 || ey0 > ey1) {
      x0 = y0 = x1 = y1 = double.nan;
      return;
    }

    // cover(x0, y0) of an empty tree: an integer extent of width 1.
    var tx0 = ex0.isFinite ? ex0.floorToDouble() : ex0;
    var tx1 = tx0 + 1;
    var ty0 = ey0.isFinite ? ey0.floorToDouble() : ey0;
    var ty1 = ty0 + 1;
    // cover(x1, y1): double the extent until it covers the point. The root
    // is empty, so no node wraps it.
    var z = tx1 - tx0;
    if (z == 0 || z.isNaN) z = 1;
    while (tx0 > ex1 || ex1 >= tx1 || ty0 > ey1 || ey1 >= ty1) {
      final left = ex1 < tx0;
      final top = ey1 < ty0;
      z *= 2;
      if (left) {
        tx0 = tx1 - z;
      } else {
        tx1 = tx0 + z;
      }
      if (top) {
        ty0 = ty1 - z;
      } else {
        ty1 = ty0 + z;
      }
    }
    x0 = tx0;
    y0 = ty0;
    x1 = tx1;
    y1 = ty1;

    final next = this.next;
    for (var i = 0; i < n; ++i) {
      next[i] = -1;
      final x = px[i];
      final y = py[i];
      if (x.isNaN || y.isNaN) continue;
      _add(i, x, y);
    }

    // A pre-order visit pushes at most three siblings at each level.
    final need = 3 * _depth + 4;
    if (stack.length < need) {
      stack = Int32List(need * 2);
      bounds = Float64List(need * 8);
    }
  }

  void _add(int i, double x, double y) {
    final leaf = -(i + 1);
    var node = root;
    if (node == 0) {
      root = leaf;
      return;
    }
    var bx0 = x0;
    var by0 = y0;
    var bx1 = x1;
    var by1 = y1;
    var parent = 0;
    var q = 0;
    var depth = 0;

    // Find the existing leaf for the new point, or add it.
    while (node > 0) {
      final xm = (bx0 + bx1) / 2;
      final ym = (by0 + by1) / 2;
      final right = x >= xm;
      if (right) {
        bx0 = xm;
      } else {
        bx1 = xm;
      }
      final bottom = y >= ym;
      if (bottom) {
        by0 = ym;
      } else {
        by1 = ym;
      }
      parent = node;
      q = (bottom ? 2 : 0) | (right ? 1 : 0);
      node = kids[4 * parent + q];
      ++depth;
      if (node == 0) {
        kids[4 * parent + q] = leaf;
        if (depth > _depth) _depth = depth;
        return;
      }
    }

    // Is the new point exactly coincident with the existing point?
    final j = -node - 1;
    final xp = px[j];
    final yp = py[j];
    if (x == xp && y == yp) {
      next[i] = j;
      if (parent != 0) {
        kids[4 * parent + q] = leaf;
      } else {
        root = leaf;
      }
      return;
    }

    // Otherwise, split the leaf node until the old and new point are
    // separated.
    int qj;
    do {
      final split = ++count;
      _reserveIds(split);
      final base = 4 * split;
      kids
        ..[base] = 0
        ..[base + 1] = 0
        ..[base + 2] = 0
        ..[base + 3] = 0;
      if (parent != 0) {
        kids[4 * parent + q] = split;
      } else {
        root = split;
      }
      parent = split;
      ++depth;
      final xm = (bx0 + bx1) / 2;
      final right = x >= xm;
      if (right) {
        bx0 = xm;
      } else {
        bx1 = xm;
      }
      final ym = (by0 + by1) / 2;
      final bottom = y >= ym;
      if (bottom) {
        by0 = ym;
      } else {
        by1 = ym;
      }
      q = (bottom ? 2 : 0) | (right ? 1 : 0);
      qj = (yp >= ym ? 2 : 0) | (xp >= xm ? 1 : 0);
    } while (q == qj);
    kids
      ..[4 * parent + qj] = node
      ..[4 * parent + q] = leaf;
    if (depth > _depth) _depth = depth;
  }
}
