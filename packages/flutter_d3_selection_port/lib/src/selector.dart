// Ported from d3-selection v3.0.0 src/selector.js (ISC, Mike Bostock).

import 'package:flutter_d3_selection_port/src/scene/css_selector.dart';
import 'package:flutter_d3_selection_port/src/scene/d3_node.dart';

// DIVERGES(d3-selection): adapt-selection-native-scene, queries D3Node tree.

D3Node? _none(D3Node _) => null;

/// Given a CSS [selector], returns a function that returns the first descendant
/// of a [D3Node] matching [selector], or `null`.
///
/// Ported from `selector` in `d3-selection/src/selector.js:3-7`.
D3Node? Function(D3Node node) selector(String? selector) {
  if (selector == null) return _none;
  final compiled = D3CompiledSelector.parse(selector);
  return compiled.queryFirst;
}
