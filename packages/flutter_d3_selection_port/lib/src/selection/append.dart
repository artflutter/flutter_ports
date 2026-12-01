// Ported from d3-selection v3.0.0 src/selection/append.js (ISC, Mike Bostock).

import 'package:flutter_d3_selection_port/src/creator.dart';
import 'package:flutter_d3_selection_port/src/scene/d3_node.dart';
import 'package:flutter_d3_selection_port/src/selection/index.dart';
import 'package:flutter_d3_selection_port/src/selection/select.dart';

/// Appends a newly created element of [name] to each selected element.
///
/// Ported from `selection_append` in
/// `d3-selection/src/selection/append.js:3-8`.
D3Selection<D> selectionAppend<D>(
  List<List<D3Node?>> groups,
  List<D3Node?> parents,
  String name,
) {
  final createFn = creator(name);
  return selectionSelectBy<D>(
    groups,
    parents,
    (node, _, _, _) => node.appendChild(createFn(node)),
  );
}

/// Appends the element returned by [createFn] to each selected element.
///
/// Ported from `selection_append` function form in
/// `d3-selection/src/selection/append.js:3-8`.
D3Selection<D> selectionAppendBy<D>(
  List<List<D3Node?>> groups,
  List<D3Node?> parents,
  D3Node Function(D3Node node, D datum, int index, List<D3Node?> group)
  createFn,
) => selectionSelectBy<D>(
  groups,
  parents,
  (node, d, i, group) => node.appendChild(createFn(node, d, i, group)),
);
