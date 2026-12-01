// Ported from d3-selection v3.0.0 src/selection/text.js (ISC, Mike Bostock).

import 'package:flutter_d3_selection_port/src/scene/d3_node.dart';
import 'package:flutter_d3_selection_port/src/selection/each.dart';
import 'package:flutter_d3_selection_port/src/selection/node.dart';

// DIVERGES(d3-selection): adapt-selection-typed-api, split getText/text/textBy.

/// Returns the `textContent` of the first non-null node in [groups] (`''` if
/// empty).
///
/// Ported from `selection_text` getter in
/// `d3-selection/src/selection/text.js:18-24`.
String selectionGetText(List<List<D3Node?>> groups) =>
    selectionNode(groups)?.textContent ?? '';

/// Sets `textContent` on all non-null nodes in [groups] (`''` when [value] is
/// `null`).
///
/// Ported from `selection_text` setter in
/// `d3-selection/src/selection/text.js:1-24`.
void selectionSetText(List<List<D3Node?>> groups, String? value) {
  final text = value ?? '';
  for (var j = 0, m = groups.length; j < m; ++j) {
    final group = groups[j];
    for (var i = 0, n = group.length; i < n; ++i) {
      final node = group[i];
      if (node != null) node.textContent = text;
    }
  }
}

/// Sets `textContent` per node using [value].
///
/// Ported from `textFunction` in `d3-selection/src/selection/text.js:11-16`.
void selectionSetTextBy<D>(
  List<List<D3Node?>> groups,
  String? Function(D3Node node, D datum, int index, List<D3Node?> group) value,
) {
  for (var j = 0, m = groups.length; j < m; ++j) {
    final group = groups[j];
    for (var i = 0, n = group.length; i < n; ++i) {
      final node = group[i];
      if (node == null) continue;
      final v = value(node, readNodeDatum<D>(node), i, group);
      node.textContent = v ?? '';
    }
  }
}
