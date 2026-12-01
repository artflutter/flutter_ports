// Ported from d3-selection v3.0.0 src/selection/style.js (ISC, Mike Bostock).

import 'package:flutter_d3_selection_port/src/scene/d3_node.dart';
import 'package:flutter_d3_selection_port/src/selection/each.dart';
import 'package:flutter_d3_selection_port/src/selection/node.dart';

// DIVERGES(d3-selection): adapt-selection-native-scene, reads D3Node inline
// styles without browser getComputedStyle.

/// Returns the current value of style property [name] for [node] (`''` if
/// unset).
///
/// Ported from `styleValue` in `d3-selection/src/selection/style.js:31-34`.
String style(D3Node node, String name) => node.getStyle(name);

/// Reads style property [name] from the first non-null node in [groups].
///
/// Ported from `selection_style` getter in
/// `d3-selection/src/selection/style.js:23-29`.
String selectionGetStyle(List<List<D3Node?>> groups, String name) {
  final node = selectionNode(groups);
  return node == null ? '' : style(node, name);
}

/// Sets or removes (when [value] is `null`) style property [name] with optional
/// [priority] on all non-null nodes in [groups].
///
/// Ported from `selection_style` setter in
/// `d3-selection/src/selection/style.js:3-29`.
void selectionSetStyle(
  List<List<D3Node?>> groups,
  String name,
  String? value,
  String priority,
) {
  for (var j = 0, m = groups.length; j < m; ++j) {
    final group = groups[j];
    for (var i = 0, n = group.length; i < n; ++i) {
      final node = group[i];
      if (node == null) continue;
      if (value == null) {
        node.removeStyle(name);
      } else {
        node.setStyle(name, value, priority);
      }
    }
  }
}

/// Sets or removes style property [name] per node using [value].
///
/// Ported from `styleFunction` in `d3-selection/src/selection/style.js:15-21`.
void selectionSetStyleBy<D>(
  List<List<D3Node?>> groups,
  String name,
  String? Function(D3Node node, D datum, int index, List<D3Node?> group) value,
  String priority,
) {
  for (var j = 0, m = groups.length; j < m; ++j) {
    final group = groups[j];
    for (var i = 0, n = group.length; i < n; ++i) {
      final node = group[i];
      if (node == null) continue;
      final v = value(node, readNodeDatum<D>(node), i, group);
      if (v == null) {
        node.removeStyle(name);
      } else {
        node.setStyle(name, v, priority);
      }
    }
  }
}
