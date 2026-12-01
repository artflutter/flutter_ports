// Ported from d3-selection v3.0.0 src/selection/insert.js (ISC, Mike Bostock).

import 'package:flutter_d3_selection_port/src/creator.dart';
import 'package:flutter_d3_selection_port/src/scene/d3_node.dart';
import 'package:flutter_d3_selection_port/src/selection/index.dart';
import 'package:flutter_d3_selection_port/src/selection/select.dart';
import 'package:flutter_d3_selection_port/src/selector.dart';

/// Inserts a newly created element of [name] before the first child matching
/// [before] (or appends at the end when [before] is `null`).
///
/// Ported from `selection_insert` in
/// `d3-selection/src/selection/insert.js:8-14`.
D3Selection<D> selectionInsert<D>(
  List<List<D3Node?>> groups,
  List<D3Node?> parents,
  String name, [
  String? before,
]) {
  final createFn = creator(name);
  final selectBefore = before == null ? null : selector(before);
  return selectionSelectBy<D>(
    groups,
    parents,
    (node, _, _, _) => node.insertBefore(
      createFn(node),
      selectBefore != null ? selectBefore(node) : null,
    ),
  );
}

/// Inserts the element returned by [createFn] before the node returned by
/// [beforeFn] (or appends at the end when [beforeFn] is `null`).
///
/// Ported from `selection_insert` function form in
/// `d3-selection/src/selection/insert.js:8-14`.
D3Selection<D> selectionInsertBy<D>(
  List<List<D3Node?>> groups,
  List<D3Node?> parents,
  D3Node Function(D3Node node, D datum, int index, List<D3Node?> group)
  createFn, [
  D3Node? Function(D3Node node, D datum, int index, List<D3Node?> group)?
  beforeFn,
]) => selectionSelectBy<D>(
  groups,
  parents,
  (node, d, i, group) => node.insertBefore(
    createFn(node, d, i, group),
    beforeFn?.call(node, d, i, group),
  ),
);
