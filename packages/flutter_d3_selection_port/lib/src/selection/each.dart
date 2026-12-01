// Ported from d3-selection v3.0.0 src/selection/each.js (ISC, Mike Bostock).

import 'package:flutter_d3_selection_port/src/scene/d3_node.dart';

// DIVERGES(d3-selection): adapt-selection-typed-api, typed D3Node callback.

/// Reads the bound datum on [node] as [D] (allowing `null` when [D] is
/// nullable).
@pragma('vm:prefer-inline')
D readNodeDatum<D>(D3Node node) =>
    node.hasDatum && node.datum is D ? node.datum as D : null as D;

/// Invokes [callback] for each non-null node in [groups].
///
/// Ported from `selection_each` in `d3-selection/src/selection/each.js:1-10`.
void selectionEach<D>(
  List<List<D3Node?>> groups,
  void Function(D3Node node, D datum, int index, List<D3Node?> group) callback,
) {
  for (var j = 0, m = groups.length; j < m; ++j) {
    final group = groups[j];
    for (var i = 0, n = group.length; i < n; ++i) {
      final node = group[i];
      if (node != null) {
        callback(node, readNodeDatum<D>(node), i, group);
      }
    }
  }
}
