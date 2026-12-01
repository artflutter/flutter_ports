// Ported from d3-selection v3.0.0 src/selection/remove.js (ISC, Mike Bostock).

import 'package:flutter_d3_selection_port/src/scene/d3_node.dart';

// DIVERGES(d3-selection): adapt-selection-fast-forms, O(n) batch compaction.

/// Removes every non-null node in [groups] from its parent (if attached) using
/// single-pass O(n) child compaction per affected parent.
///
/// Ported from `selection_remove` in
/// `d3-selection/src/selection/remove.js:1-8`.
void selectionRemove(List<List<D3Node?>> groups) {
  for (var j = 0, m = groups.length; j < m; ++j) {
    final group = groups[j];
    final n = group.length;
    if (n == 0) continue;
    if (n == 1) {
      final node = group[0];
      node?.parent?.removeChild(node);
      continue;
    }

    D3Node? singleParent;
    List<D3Node>? extraParents;
    for (var i = 0; i < n; ++i) {
      final node = group[i];
      if (node == null) continue;
      final p = node.parent;
      if (p == null) continue;
      node.markDetached();
      if (singleParent == null) {
        singleParent = p;
      } else if (!identical(singleParent, p)) {
        final extras = extraParents ??= <D3Node>[];
        if (!extras.contains(p)) extras.add(p);
      }
    }

    singleParent?.compactDetachedChildren();
    if (extraParents != null) {
      for (var k = 0; k < extraParents.length; ++k) {
        extraParents[k].compactDetachedChildren();
      }
    }
  }
}
