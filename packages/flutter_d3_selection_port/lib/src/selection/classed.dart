// Ported from d3-selection v3.0.0 src/selection/classed.js (ISC, Mike Bostock).

import 'package:flutter_d3_selection_port/src/scene/d3_node.dart';
import 'package:flutter_d3_selection_port/src/selection/each.dart';
import 'package:flutter_d3_selection_port/src/selection/node.dart';

// DIVERGES(d3-selection): adapt-selection-typed-api, split get/set classed.

List<String> _classArray(String string) {
  final trimmed = string.trim();
  if (trimmed.isEmpty) return const <String>[];
  final names = <String>[];
  var start = 0;
  final len = trimmed.length;
  while (start < len) {
    while (start < len && trimmed.codeUnitAt(start) <= 32) {
      start++;
    }
    if (start >= len) break;
    var end = start;
    while (end < len && trimmed.codeUnitAt(end) > 32) {
      end++;
    }
    names.add(trimmed.substring(start, end));
    start = end;
  }
  return names;
}

/// Returns `true` iff the first non-null node in [groups] has every class in
/// whitespace-separated [names].
///
/// Ported from `selection_classed` getter in
/// `d3-selection/src/selection/classed.js:61-68`.
bool selectionGetClassed(List<List<D3Node?>> groups, String names) {
  final node = selectionNode(groups);
  if (node == null) return false;
  final list = _classArray(names);
  for (var i = 0; i < list.length; ++i) {
    if (!node.hasClass(list[i])) return false;
  }
  return true;
}

/// Adds (`value == true`) or removes (`value == false`) all classes in [names]
/// on each non-null node in [groups].
///
/// Ported from `selection_classed` setter in
/// `d3-selection/src/selection/classed.js:70-74`.
void selectionSetClassed(List<List<D3Node?>> groups, String names, bool value) {
  final list = _classArray(names);
  if (list.isEmpty) return;
  for (var j = 0, m = groups.length; j < m; ++j) {
    final group = groups[j];
    for (var i = 0, n = group.length; i < n; ++i) {
      final node = group[i];
      if (node == null) continue;
      if (value) {
        for (var k = 0; k < list.length; ++k) {
          node.addClass(list[k]);
        }
      } else {
        for (var k = 0; k < list.length; ++k) {
          node.removeClass(list[k]);
        }
      }
    }
  }
}

/// Adds or removes all classes in [names] per node according to [value].
///
/// Ported from `classedFunction` in
/// `d3-selection/src/selection/classed.js:55-59`.
void selectionSetClassedBy<D>(
  List<List<D3Node?>> groups,
  String names,
  bool Function(D3Node node, D datum, int index, List<D3Node?> group) value,
) {
  final list = _classArray(names);
  for (var j = 0, m = groups.length; j < m; ++j) {
    final group = groups[j];
    for (var i = 0, n = group.length; i < n; ++i) {
      final node = group[i];
      if (node == null) continue;
      final add = value(node, readNodeDatum<D>(node), i, group);
      if (list.isEmpty) continue;
      if (add) {
        for (var k = 0; k < list.length; ++k) {
          node.addClass(list[k]);
        }
      } else {
        for (var k = 0; k < list.length; ++k) {
          node.removeClass(list[k]);
        }
      }
    }
  }
}
