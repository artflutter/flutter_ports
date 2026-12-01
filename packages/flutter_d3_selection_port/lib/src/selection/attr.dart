// Ported from d3-selection v3.0.0 src/selection/attr.js (ISC, Mike Bostock).

import 'package:flutter_d3_selection_port/src/namespace.dart';
import 'package:flutter_d3_selection_port/src/scene/d3_node.dart';
import 'package:flutter_d3_selection_port/src/selection/each.dart';
import 'package:flutter_d3_selection_port/src/selection/node.dart';

// DIVERGES(d3-selection): adapt-selection-typed-api, split getAttr/attr/attrBy.

/// Reads attribute [name] (namespace-aware) from the first non-null node.
///
/// Ported from `selection_attr` getter in `d3-selection/src/selection/attr.js:46-51`.
String? selectionGetAttr(List<List<D3Node?>> groups, String name) {
  final node = selectionNode(groups);
  if (node == null) return null;
  final fullname = namespace(name);
  return switch (fullname) {
    D3QualifiedName(:final space, :final local) => node.getAttributeNS(
      space,
      local,
    ),
    D3LocalName(:final local) => node.getAttribute(local),
  };
}

/// Sets or removes (when [value] is `null`) attribute [name] on all non-null
/// nodes in [groups].
///
/// Ported from `selection_attr` setter in `d3-selection/src/selection/attr.js:53-57`.
void selectionSetAttr(List<List<D3Node?>> groups, String name, String? value) {
  final fullname = namespace(name);
  switch (fullname) {
    case D3QualifiedName(:final space, :final local):
      for (var j = 0, m = groups.length; j < m; ++j) {
        final group = groups[j];
        for (var i = 0, n = group.length; i < n; ++i) {
          final node = group[i];
          if (node == null) continue;
          if (value == null) {
            node.removeAttributeNS(space, local);
          } else {
            node.setAttributeNS(space, local, value);
          }
        }
      }
    case D3LocalName(:final local):
      for (var j = 0, m = groups.length; j < m; ++j) {
        final group = groups[j];
        for (var i = 0, n = group.length; i < n; ++i) {
          final node = group[i];
          if (node == null) continue;
          if (value == null) {
            node.removeAttribute(local);
          } else {
            node.setAttribute(local, value);
          }
        }
      }
  }
}

/// Sets or removes attribute [name] per node using [value].
///
/// Ported from `attrFunction` in `d3-selection/src/selection/attr.js:27-41`.
void selectionSetAttrBy<D>(
  List<List<D3Node?>> groups,
  String name,
  String? Function(D3Node node, D datum, int index, List<D3Node?> group) value,
) {
  final fullname = namespace(name);
  switch (fullname) {
    case D3QualifiedName(:final space, :final local):
      for (var j = 0, m = groups.length; j < m; ++j) {
        final group = groups[j];
        for (var i = 0, n = group.length; i < n; ++i) {
          final node = group[i];
          if (node == null) continue;
          final v = value(node, readNodeDatum<D>(node), i, group);
          if (v == null) {
            node.removeAttributeNS(space, local);
          } else {
            node.setAttributeNS(space, local, v);
          }
        }
      }
    case D3LocalName(:final local):
      for (var j = 0, m = groups.length; j < m; ++j) {
        final group = groups[j];
        for (var i = 0, n = group.length; i < n; ++i) {
          final node = group[i];
          if (node == null) continue;
          final v = value(node, readNodeDatum<D>(node), i, group);
          if (v == null) {
            node.removeAttribute(local);
          } else {
            node.setAttribute(local, v);
          }
        }
      }
  }
}
