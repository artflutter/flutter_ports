// Ported from d3-selection v3.0.0 src/selection/empty.js (ISC, Mike Bostock).

import 'package:flutter_d3_selection_port/src/selection/node.dart';

/// Returns `true` if [groups] contains no non-null nodes.
///
/// Ported from `selection_empty` in `d3-selection/src/selection/empty.js:1-3`.
bool selectionEmpty<N>(List<List<N?>> groups) => selectionNode(groups) == null;
