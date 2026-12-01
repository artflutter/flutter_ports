// Ported from d3-selection v3.0.0 src/selection/sort.js (ISC, Mike Bostock).

import 'package:flutter_d3_selection_port/src/scene/d3_node.dart';
import 'package:flutter_d3_selection_port/src/selection/each.dart';
import 'package:flutter_d3_selection_port/src/selection/index.dart';
import 'package:flutter_d3_selection_port/src/selection/order.dart';

// DIVERGES(d3-selection): adapt-selection-fast-forms, in-place sparse sort.

int _defaultAscending<D>(D a, D b) {
  if (a is num && b is num) {
    if (a < b) return -1;
    if (a > b) return 1;
    return 0;
  }
  if (a is Comparable<Object?> && b is Comparable<Object?>) {
    return a.compareTo(b);
  }
  return 0;
}

/// Returns a new selection with each group sorted by [compare] (defaulting to
/// ascending datum order) and reordered in the scene tree via [selectionOrder].
///
/// Ported from `selection_sort` in `d3-selection/src/selection/sort.js:3-24`.
D3Selection<D> selectionSort<D>(
  List<List<D3Node?>> groups,
  List<D3Node?> parents, [
  int Function(D a, D b)? compare,
]) {
  final cmp = compare ?? _defaultAscending<D>;
  final m = groups.length;
  final sortGroups = List<List<D3Node?>>.generate(m, (j) {
    final group = groups[j];
    final n = group.length;
    // Partition non-null nodes to the front, preserving trailing sparse nulls
    // (matches upstream `!a - !b` with zero null checks in the comparator).
    final nonNull = <D3Node>[];
    for (var i = 0; i < n; ++i) {
      final node = group[i];
      if (node != null) nonNull.add(node);
    }
    nonNull.sort((a, b) => cmp(readNodeDatum<D>(a), readNodeDatum<D>(b)));
    if (nonNull.length == n) {
      return List<D3Node?>.of(nonNull);
    }
    final sortGroup = List<D3Node?>.filled(n, null);
    for (var i = 0; i < nonNull.length; ++i) {
      sortGroup[i] = nonNull[i];
    }
    return sortGroup;
  });

  selectionOrder(sortGroups);
  return D3Selection<D>(sortGroups, parents);
}
