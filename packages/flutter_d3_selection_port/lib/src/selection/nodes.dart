// Ported from d3-selection v3.0.0 src/selection/nodes.js (ISC, Mike Bostock).

/// Returns a list of all non-null nodes in [groups] in traversal order.
///
/// Ported from `selection_nodes` in `d3-selection/src/selection/nodes.js:1-3`.
List<N> selectionNodes<N>(List<List<N?>> groups) {
  final result = <N>[];
  for (var j = 0, m = groups.length; j < m; ++j) {
    final group = groups[j];
    for (var i = 0, n = group.length; i < n; ++i) {
      final node = group[i];
      if (node != null) result.add(node);
    }
  }
  return result;
}
