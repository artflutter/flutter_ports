// Ported from d3-selection v3.0.0 src/select.js (ISC, Mike Bostock).

import 'package:flutter_d3_selection_port/src/scene/d3_node.dart';
import 'package:flutter_d3_selection_port/src/selection/index.dart';

// DIVERGES(d3-selection): adapt-selection-native-scene, selects D3Node root.

/// Selects a single [node] (which may be `null`), returning a one-element
/// [D3Selection].
///
/// Ported from `select` in `d3-selection/src/select.js:3-7`.
D3Selection<Null> select(D3Node? node) => D3Selection<Null>(<List<D3Node?>>[
  <D3Node?>[node],
], d3RootParents);

/// Selects a single [node] with an explicit bound datum type [D].
D3Selection<D> selectTyped<D>(D3Node? node) => D3Selection<D>(<List<D3Node?>>[
  <D3Node?>[node],
], d3RootParents);

/// Selects the first descendant of [root] matching CSS [selector], preserving
/// [root] as the selection's parent node.
D3Selection<Null> selectFrom(D3Node root, String selector) => D3Selection<Null>(
  <List<D3Node?>>[
    <D3Node?>[root.querySelector(selector)],
  ],
  <D3Node?>[root],
);
