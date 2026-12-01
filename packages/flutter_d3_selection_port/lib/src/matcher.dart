// Ported from d3-selection v3.0.0 src/matcher.js (ISC, Mike Bostock).

import 'package:flutter_d3_selection_port/src/scene/css_selector.dart';
import 'package:flutter_d3_selection_port/src/scene/d3_node.dart';

// DIVERGES(d3-selection): adapt-selection-native-scene, compiles CSS selector.

/// Given a CSS [selector], returns a predicate that returns `true` if a
/// [D3Node] matches the selector.
///
/// Ported from `matcher` in `d3-selection/src/matcher.js:1-5`.
bool Function(D3Node node) matcher(String selector) {
  final compiled = D3CompiledSelector.parse(selector);
  return compiled.matches;
}

/// Child-element matcher predicate used by `selectChild` and `selectChildren`.
///
/// Ported from `childMatcher` in `d3-selection/src/matcher.js:7-11`.
bool Function(D3Node node) childMatcher(String selector) => matcher(selector);
