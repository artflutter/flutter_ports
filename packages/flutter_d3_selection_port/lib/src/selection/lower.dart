// Ported from d3-selection v3.0.0 src/selection/lower.js (ISC, Mike Bostock).

import 'package:flutter_d3_selection_port/src/scene/d3_node.dart';

/// Re-inserts every non-null node in [groups] as the first child of its parent.
///
/// Ported from `selection_lower` in `d3-selection/src/selection/lower.js:1-7`.
void selectionLower(List<List<D3Node?>> groups) {
  for (var j = 0, m = groups.length; j < m; ++j) {
    final group = groups[j];
    for (var i = 0, n = group.length; i < n; ++i) {
      final node = group[i];
      if (node != null && node.previousSibling != null) {
        final parent = node.parent!;
        parent.insertBefore(node, parent.firstChild);
      }
    }
  }
}
