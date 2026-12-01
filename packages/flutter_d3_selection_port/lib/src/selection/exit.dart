// Ported from d3-selection v3.0.0 src/selection/exit.js (ISC, Mike Bostock).

import 'package:flutter_d3_selection_port/src/scene/d3_node.dart';
import 'package:flutter_d3_selection_port/src/selection/index.dart';
import 'package:flutter_d3_selection_port/src/selection/sparse.dart';

/// Returns an empty sparse exit selection sharing [parents] when called on a
/// selection that has not performed a data join.
///
/// Ported from `selection_exit` in `d3-selection/src/selection/exit.js:4-6`.
D3Selection<D?> selectionExitEmpty<D>(
  List<List<D3Node?>> groups,
  List<D3Node?> parents,
) => D3Selection<D?>(<List<D3Node?>>[
  for (final g in groups) selectionSparse<D3Node>(g),
], parents);
