// Ported from d3-selection v3.0.0 src/selection/merge.js (ISC, Mike Bostock).

import 'dart:math' as math;

import 'package:flutter_d3_selection_port/src/scene/d3_node.dart';
import 'package:flutter_d3_selection_port/src/selection/index.dart';

// DIVERGES(d3-selection): adapt-selection-fast-forms, fixed-length merge list.

/// Merges [groups0] with [groups1], filling any missing slots in [groups0] from
/// the corresponding slot in [groups1].
///
/// Ported from `selection_merge` in `d3-selection/src/selection/merge.js:3-19`.
D3Selection<D> selectionMerge<D>(
  List<List<D3Node?>> groups0,
  List<D3Node?> parents0,
  List<List<D3Node?>> groups1,
) {
  final m0 = groups0.length;
  final m1 = groups1.length;
  final m = math.min(m0, m1);
  final merges = List<List<D3Node?>>.filled(m0, const <D3Node?>[]);

  var j = 0;
  for (; j < m; ++j) {
    final group0 = groups0[j];
    final group1 = groups1[j];
    final n = group0.length;
    final n1 = group1.length;
    final merged = List<D3Node?>.filled(n, null);
    for (var i = 0; i < n; ++i) {
      merged[i] = group0[i] ?? (i < n1 ? group1[i] : null);
    }
    merges[j] = merged;
  }
  for (; j < m0; ++j) {
    merges[j] = groups0[j];
  }

  return D3Selection<D>(merges, parents0);
}
