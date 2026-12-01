// Ported from d3-selection v3.0.0 src/selection/selectChild.js (ISC, Mike Bostock).
// ignore_for_file: file_names

import 'package:flutter_d3_selection_port/src/matcher.dart';
import 'package:flutter_d3_selection_port/src/scene/d3_node.dart';
import 'package:flutter_d3_selection_port/src/selection/index.dart';
import 'package:flutter_d3_selection_port/src/selection/select.dart';

/// Selects the first direct child matching optional CSS [selectorText].
///
/// Ported from `selection_selectChild` in
/// `d3-selection/src/selection/selectChild.js:15-18`.
D3Selection<D> selectionSelectChild<D>(
  List<List<D3Node?>> groups,
  List<D3Node?> parents, [
  String? selectorText,
]) {
  if (selectorText == null) {
    return selectionSelectBy<D>(
      groups,
      parents,
      (node, _, _, _) => node.firstChild,
    );
  }
  final match = childMatcher(selectorText);
  return selectionSelectBy<D>(groups, parents, (node, _, _, _) {
    final kids = node.rawChildren;
    if (kids == null) return null;
    for (var i = 0; i < kids.length; ++i) {
      if (match(kids[i])) return kids[i];
    }
    return null;
  });
}

/// Selects the first direct child satisfying [match].
///
/// Ported from `selection_selectChild` function form in
/// `d3-selection/src/selection/selectChild.js:15-18`.
D3Selection<D> selectionSelectChildBy<D>(
  List<List<D3Node?>> groups,
  List<D3Node?> parents,
  bool Function(D3Node child, int index, List<D3Node> children) match,
) => selectionSelectBy<D>(groups, parents, (node, _, _, _) {
  final kids = node.children;
  for (var i = 0; i < kids.length; ++i) {
    if (match(kids[i], i, kids)) return kids[i];
  }
  return null;
});
