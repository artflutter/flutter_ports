// Ported from d3-selection v3.0.0 src/selectorAll.js (ISC, Mike Bostock).
// ignore_for_file: file_names

import 'package:flutter_d3_selection_port/src/scene/css_selector.dart';
import 'package:flutter_d3_selection_port/src/scene/d3_node.dart';

// DIVERGES(d3-selection): adapt-selection-native-scene, queries D3Node tree.

List<D3Node> _empty(D3Node _) => <D3Node>[];

/// Given a CSS [selector], returns a function that returns all descendants of a
/// [D3Node] matching [selector] in pre-order (or a fresh empty list if
/// [selector] is `null`).
///
/// Ported from `selectorAll` in `d3-selection/src/selectorAll.js:5-9`.
List<D3Node> Function(D3Node node) selectorAll(String? selector) {
  if (selector == null) return _empty;
  final compiled = D3CompiledSelector.parse(selector);
  return compiled.queryAll;
}
