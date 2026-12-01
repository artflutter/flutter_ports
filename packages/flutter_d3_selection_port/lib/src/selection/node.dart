// Ported from d3-selection v3.0.0 src/selection/node.js (ISC, Mike Bostock).

/// Returns the first non-null node in [groups], or `null` if empty.
///
/// Ported from `selection_node` in `d3-selection/src/selection/node.js:1-12`.
N? selectionNode<N>(List<List<N?>> groups) {
  for (var j = 0, m = groups.length; j < m; ++j) {
    final group = groups[j];
    for (var i = 0, n = group.length; i < n; ++i) {
      final node = group[i];
      if (node != null) return node;
    }
  }
  return null;
}
