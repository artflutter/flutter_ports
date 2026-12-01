// Ported from d3-selection v3.0.0 src/selection/size.js (ISC, Mike Bostock).

/// Returns the total number of non-null nodes in [groups].
///
/// Ported from `selection_size` in `d3-selection/src/selection/size.js:1-5`.
int selectionSize<N>(List<List<N?>> groups) {
  var size = 0;
  for (var j = 0, m = groups.length; j < m; ++j) {
    final group = groups[j];
    for (var i = 0, n = group.length; i < n; ++i) {
      if (group[i] != null) ++size;
    }
  }
  return size;
}
