// Ported from d3-selection v3.0.0 src/selection/raise.js (ISC, Mike Bostock).

import 'package:flutter_d3_selection_port/src/scene/d3_node.dart';

/// Re-inserts every non-null node in [groups] as the last child of its parent.
///
/// Ported from `selection_raise` in `d3-selection/src/selection/raise.js:1-7`.
void selectionRaise(List<List<D3Node?>> groups) {
  for (var j = 0, m = groups.length; j < m; ++j) {
    final group = groups[j];
    for (var i = 0, n = group.length; i < n; ++i) {
      final node = group[i];
      if (node != null && node.nextSibling != null) {
        node.parent!.appendChild(node);
      }
    }
  }
}
