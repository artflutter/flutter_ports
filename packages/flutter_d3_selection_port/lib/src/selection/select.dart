// Ported from d3-selection v3.0.0 src/selection/select.js (ISC, Mike Bostock).

import 'package:flutter_d3_selection_port/src/scene/d3_node.dart';
import 'package:flutter_d3_selection_port/src/selection/each.dart';
import 'package:flutter_d3_selection_port/src/selection/index.dart';
import 'package:flutter_d3_selection_port/src/selector.dart';

/// Selects the first matching descendant for each selected element, propagating
/// bound data and preserving parents.
///
/// Ported from `selection_select` in
/// `d3-selection/src/selection/select.js:4-17`.
D3Selection<D> selectionSelect<D>(
  List<List<D3Node?>> groups,
  List<D3Node?> parents,
  String? selectorText,
) {
  final selectFn = selector(selectorText);
  final m = groups.length;
  final subgroups = List<List<D3Node?>>.generate(m, (j) {
    final group = groups[j];
    final n = group.length;
    final subgroup = List<D3Node?>.filled(n, null);
    for (var i = 0; i < n; ++i) {
      final node = group[i];
      if (node == null) continue;
      final subnode = selectFn(node);
      if (subnode != null) {
        if (node.hasDatum) subnode.datum = node.datum;
        subgroup[i] = subnode;
      }
    }
    return subgroup;
  });
  return D3Selection<D>(subgroups, parents);
}

/// Selects a single node per selected element using [selectFn], propagating
/// bound data and preserving parents.
///
/// Ported from `selection_select` function form in
/// `d3-selection/src/selection/select.js:4-17`.
D3Selection<D> selectionSelectBy<D>(
  List<List<D3Node?>> groups,
  List<D3Node?> parents,
  D3Node? Function(D3Node node, D datum, int index, List<D3Node?> group)
  selectFn,
) {
  final m = groups.length;
  final subgroups = List<List<D3Node?>>.generate(m, (j) {
    final group = groups[j];
    final n = group.length;
    final subgroup = List<D3Node?>.filled(n, null);
    for (var i = 0; i < n; ++i) {
      final node = group[i];
      if (node == null) continue;
      final subnode = selectFn(node, readNodeDatum<D>(node), i, group);
      if (subnode != null) {
        if (node.hasDatum) subnode.datum = node.datum;
        subgroup[i] = subnode;
      }
    }
    return subgroup;
  });
  return D3Selection<D>(subgroups, parents);
}
