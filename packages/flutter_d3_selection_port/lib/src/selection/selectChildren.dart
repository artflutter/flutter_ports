// Ported from d3-selection v3.0.0 src/selection/selectChildren.js (ISC, Mike Bostock).
// ignore_for_file: file_names

import 'package:flutter_d3_selection_port/src/matcher.dart';
import 'package:flutter_d3_selection_port/src/scene/d3_node.dart';
import 'package:flutter_d3_selection_port/src/selection/index.dart';
import 'package:flutter_d3_selection_port/src/selection/selectAll.dart';

/// Selects all direct children matching optional CSS [selectorText].
///
/// Ported from `selection_selectChildren` in
/// `d3-selection/src/selection/selectChildren.js:15-18`.
D3Selection<Null> selectionSelectChildren<D>(
  List<List<D3Node?>> groups, [
  String? selectorText,
]) {
  if (selectorText == null) {
    return selectionSelectAllBy<D, Null>(
      groups,
      (node, _, _, _) => node.children,
    );
  }
  final match = childMatcher(selectorText);
  return selectionSelectAllBy<D, Null>(groups, (node, _, _, _) {
    final kids = node.rawChildren;
    if (kids == null || kids.isEmpty) return const <D3Node>[];
    return [
      for (var i = 0; i < kids.length; ++i)
        if (match(kids[i])) kids[i],
    ];
  });
}

/// Selects all direct children satisfying [match].
///
/// Ported from `selection_selectChildren` function form in
/// `d3-selection/src/selection/selectChildren.js:15-18`.
D3Selection<Null> selectionSelectChildrenBy<D>(
  List<List<D3Node?>> groups,
  bool Function(D3Node child, int index, List<D3Node> children) match,
) => selectionSelectAllBy<D, Null>(groups, (node, _, _, _) {
  final kids = node.children;
  return [
    for (var i = 0; i < kids.length; ++i)
      if (match(kids[i], i, kids)) kids[i],
  ];
});
