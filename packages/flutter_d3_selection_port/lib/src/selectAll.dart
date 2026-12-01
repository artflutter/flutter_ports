// Ported from d3-selection v3.0.0 src/selectAll.js (ISC, Mike Bostock).
// ignore_for_file: file_names

import 'package:flutter_d3_selection_port/src/array.dart';
import 'package:flutter_d3_selection_port/src/scene/d3_node.dart';
import 'package:flutter_d3_selection_port/src/selection/index.dart';

// DIVERGES(d3-selection): adapt-selection-native-scene, selects D3Node list.

/// Selects all [nodes] (or an empty list if `null`), returning a [D3Selection].
///
/// Ported from `selectAll` in `d3-selection/src/selectAll.js:4-8`.
D3Selection<Null> selectAll([Iterable<D3Node?>? nodes]) =>
    D3Selection<Null>(<List<D3Node?>>[d3Array<D3Node?>(nodes)], d3RootParents);

/// Selects all [nodes] with an explicit bound datum type [D].
D3Selection<D> selectAllTyped<D>([Iterable<D3Node?>? nodes]) =>
    D3Selection<D>(<List<D3Node?>>[d3Array<D3Node?>(nodes)], d3RootParents);

/// Selects all descendants of [root] matching CSS [selector], preserving [root]
/// as the selection's parent node.
D3Selection<Null> selectAllFrom(D3Node root, String selector) =>
    D3Selection<Null>(
      <List<D3Node?>>[List<D3Node?>.of(root.querySelectorAll(selector))],
      <D3Node?>[root],
    );
