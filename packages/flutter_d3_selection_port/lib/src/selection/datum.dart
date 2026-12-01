// Ported from d3-selection v3.0.0 src/selection/datum.js (ISC, Mike Bostock).

import 'package:flutter_d3_selection_port/src/scene/d3_node.dart';
import 'package:flutter_d3_selection_port/src/selection/each.dart';
import 'package:flutter_d3_selection_port/src/selection/node.dart';

// DIVERGES(d3-selection): adapt-selection-typed-api, generic datum<N>/getDatum.

/// Returns the bound datum of type [D] on the first non-null node in [groups].
///
/// Ported from `selection_datum` getter in
/// `d3-selection/src/selection/datum.js:1-5`.
D? selectionGetDatum<D>(List<List<D3Node?>> groups) =>
    selectionNode(groups)?.datumAs<D>();

/// Binds constant [value] of type [N] onto every non-null node in [groups]
/// (clearing the datum when [value] is `null`).
///
/// Ported from `selection_datum` setter in
/// `d3-selection/src/selection/datum.js:1-5`.
void selectionSetDatum<N>(List<List<D3Node?>> groups, N value) {
  for (var j = 0, m = groups.length; j < m; ++j) {
    final group = groups[j];
    for (var i = 0, n = group.length; i < n; ++i) {
      final node = group[i];
      if (node == null) continue;
      if (value == null) {
        node.clearDatum();
      } else {
        node.setDatum<N>(value);
      }
    }
  }
}

/// Binds a computed datum of type [N] onto every non-null node in [groups].
///
/// Ported from `selection_datum` function form in
/// `d3-selection/src/selection/datum.js:1-5`.
void selectionSetDatumBy<D, N>(
  List<List<D3Node?>> groups,
  N Function(D3Node node, D datum, int index, List<D3Node?> group) value,
) {
  for (var j = 0, m = groups.length; j < m; ++j) {
    final group = groups[j];
    for (var i = 0, n = group.length; i < n; ++i) {
      final node = group[i];
      if (node == null) continue;
      final v = value(node, readNodeDatum<D>(node), i, group);
      if (v == null) {
        node.clearDatum();
      } else {
        node.setDatum<N>(v);
      }
    }
  }
}

/// Clears the bound datum from every non-null node in [groups].
void selectionClearDatum(List<List<D3Node?>> groups) {
  for (var j = 0, m = groups.length; j < m; ++j) {
    final group = groups[j];
    for (var i = 0, n = group.length; i < n; ++i) {
      group[i]?.clearDatum();
    }
  }
}
