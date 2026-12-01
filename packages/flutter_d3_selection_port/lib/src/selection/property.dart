// Ported from d3-selection v3.0.0 src/selection/property.js (ISC, Mike Bostock).

import 'package:flutter_d3_selection_port/src/scene/d3_node.dart';
import 'package:flutter_d3_selection_port/src/selection/each.dart';
import 'package:flutter_d3_selection_port/src/selection/node.dart';

// DIVERGES(d3-selection): adapt-selection-typed-api, generic typed property<T>.

/// Reads typed property [name] from the first non-null node in [groups].
///
/// Ported from `selection_property` getter in
/// `d3-selection/src/selection/property.js:21-28`.
T? selectionGetProperty<T>(List<List<D3Node?>> groups, String name) =>
    selectionNode(groups)?.getProperty<T>(name);

/// Sets or removes (when [value] is `null`) typed property [name] on all
/// non-null nodes in [groups].
///
/// Ported from `selection_property` setter in
/// `d3-selection/src/selection/property.js:1-28`.
void selectionSetProperty<T>(
  List<List<D3Node?>> groups,
  String name,
  T? value,
) {
  for (var j = 0, m = groups.length; j < m; ++j) {
    final group = groups[j];
    for (var i = 0, n = group.length; i < n; ++i) {
      final node = group[i];
      if (node == null) continue;
      if (value == null) {
        node.removeProperty(name);
      } else {
        node.setProperty<T>(name, value);
      }
    }
  }
}

/// Sets or removes typed property [name] per node using [value].
///
/// Ported from `propertyFunction` in
/// `d3-selection/src/selection/property.js:13-19`.
void selectionSetPropertyBy<D, T>(
  List<List<D3Node?>> groups,
  String name,
  T? Function(D3Node node, D datum, int index, List<D3Node?> group) value,
) {
  for (var j = 0, m = groups.length; j < m; ++j) {
    final group = groups[j];
    for (var i = 0, n = group.length; i < n; ++i) {
      final node = group[i];
      if (node == null) continue;
      final v = value(node, readNodeDatum<D>(node), i, group);
      if (v == null) {
        node.removeProperty(name);
      } else {
        node.setProperty<T>(name, v);
      }
    }
  }
}
