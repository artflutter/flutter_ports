// Ported from d3-selection v3.0.0 src/selection/filter.js (ISC, Mike Bostock).

import 'package:flutter_d3_selection_port/src/matcher.dart';
import 'package:flutter_d3_selection_port/src/scene/d3_node.dart';
import 'package:flutter_d3_selection_port/src/selection/each.dart';
import 'package:flutter_d3_selection_port/src/selection/index.dart';

/// Filters [groups] to elements matching CSS [selectorText], preserving
/// [parents].
///
/// Ported from `selection_filter` in
/// `d3-selection/src/selection/filter.js:4-16`.
D3Selection<D> selectionFilter<D>(
  List<List<D3Node?>> groups,
  List<D3Node?> parents,
  String selectorText,
) {
  final match = matcher(selectorText);
  final m = groups.length;
  final subgroups = List<List<D3Node?>>.generate(m, (j) {
    final group = groups[j];
    final subgroup = <D3Node?>[];
    for (var i = 0, n = group.length; i < n; ++i) {
      final node = group[i];
      if (node != null && match(node)) subgroup.add(node);
    }
    return subgroup;
  });
  return D3Selection<D>(subgroups, parents);
}

/// Filters [groups] to elements for which [match] returns `true`, preserving
/// [parents].
///
/// Ported from `selection_filter` function form in
/// `d3-selection/src/selection/filter.js:4-16`.
D3Selection<D> selectionFilterBy<D>(
  List<List<D3Node?>> groups,
  List<D3Node?> parents,
  bool Function(D3Node node, D datum, int index, List<D3Node?> group) match,
) {
  final m = groups.length;
  final subgroups = List<List<D3Node?>>.generate(m, (j) {
    final group = groups[j];
    final subgroup = <D3Node?>[];
    for (var i = 0, n = group.length; i < n; ++i) {
      final node = group[i];
      if (node != null && match(node, readNodeDatum<D>(node), i, group)) {
        subgroup.add(node);
      }
    }
    return subgroup;
  });
  return D3Selection<D>(subgroups, parents);
}
