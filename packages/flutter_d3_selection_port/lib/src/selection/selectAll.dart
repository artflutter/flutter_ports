// Ported from d3-selection v3.0.0 src/selection/selectAll.js (ISC, Mike Bostock).
// ignore_for_file: file_names

import 'package:flutter_d3_selection_port/src/array.dart';
import 'package:flutter_d3_selection_port/src/scene/d3_node.dart';
import 'package:flutter_d3_selection_port/src/selection/each.dart';
import 'package:flutter_d3_selection_port/src/selection/index.dart';
import 'package:flutter_d3_selection_port/src/selectorAll.dart';

/// Selects all matching descendants for each selected element, grouping by
/// originating element as parent.
///
/// Ported from `selection_selectAll` in
/// `d3-selection/src/selection/selectAll.js:11-26`.
D3Selection<C> selectionSelectAll<C>(
  List<List<D3Node?>> groups,
  String? selectorText,
) {
  final selectFn = selectorAll(selectorText);
  final subgroups = <List<D3Node?>>[];
  final parents = <D3Node?>[];
  for (var j = 0, m = groups.length; j < m; ++j) {
    final group = groups[j];
    for (var i = 0, n = group.length; i < n; ++i) {
      final node = group[i];
      if (node != null) {
        subgroups.add(List<D3Node?>.of(selectFn(node)));
        parents.add(node);
      }
    }
  }
  return D3Selection<C>(subgroups, parents);
}

/// Selects child/descendant lists per selected element using [selectFn].
///
/// Ported from `selection_selectAll` function form in
/// `d3-selection/src/selection/selectAll.js:11-26`.
D3Selection<C> selectionSelectAllBy<D, C>(
  List<List<D3Node?>> groups,
  Iterable<D3Node?>? Function(
    D3Node node,
    D datum,
    int index,
    List<D3Node?> group,
  )
  selectFn,
) {
  final subgroups = <List<D3Node?>>[];
  final parents = <D3Node?>[];
  for (var j = 0, m = groups.length; j < m; ++j) {
    final group = groups[j];
    for (var i = 0, n = group.length; i < n; ++i) {
      final node = group[i];
      if (node != null) {
        subgroups.add(
          d3Array<D3Node?>(selectFn(node, readNodeDatum<D>(node), i, group)),
        );
        parents.add(node);
      }
    }
  }
  return D3Selection<C>(subgroups, parents);
}
