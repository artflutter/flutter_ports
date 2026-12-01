// Ported from d3-selection v3.0.0 src/selection/iterator.js (ISC, Mike Bostock).

/// Lazily yields every non-null node across all groups in order.
///
/// Ported from `selection_iterator` in
/// `d3-selection/src/selection/iterator.js:1-7`.
Iterable<N> selectionElements<N>(List<List<N?>> groups) sync* {
  for (var j = 0, m = groups.length; j < m; ++j) {
    final group = groups[j];
    for (var i = 0, n = group.length; i < n; ++i) {
      final node = group[i];
      if (node != null) yield node;
    }
  }
}
