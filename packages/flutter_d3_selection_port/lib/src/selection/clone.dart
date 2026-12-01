// Ported from d3-selection v3.0.0 src/selection/clone.js (ISC, Mike Bostock).

import 'package:flutter_d3_selection_port/src/scene/d3_node.dart';

/// Clones each non-null node in [groups] (shallow or [deep]) and inserts each
/// clone immediately after its original node in its parent, propagating datum.
///
/// Ported from `selection_clone` in `d3-selection/src/selection/clone.js:1-13`.
List<List<D3Node?>> selectionCloneGroups(
  List<List<D3Node?>> groups, {
  required bool deep,
}) {
  final m = groups.length;
  final subgroups = List<List<D3Node?>>.generate(m, (j) {
    final group = groups[j];
    final n = group.length;
    final subgroup = List<D3Node?>.filled(n, null);
    for (var i = 0; i < n; ++i) {
      final node = group[i];
      if (node == null) continue;
      final copy = node.cloneNode(deep: deep);
      final parent = node.parent;
      final inserted = parent != null
          ? parent.insertBefore(copy, node.nextSibling)
          : copy;
      if (node.hasDatum) {
        inserted.datum = node.datum;
      }
      subgroup[i] = inserted;
    }
    return subgroup;
  });
  return subgroups;
}
