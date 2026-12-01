// Ported from d3-selection v3.0.0 src/selection/dispatch.js (ISC, Mike Bostock).

import 'package:flutter_d3_selection_port/src/scene/d3_node.dart';
import 'package:flutter_d3_selection_port/src/selection/each.dart';

// DIVERGES(d3-selection): adapt-selection-native-scene, dispatches D3Event<T>.

/// Dispatches a [D3Event<T>] of [type] with constant parameters to every
/// non-null node in [groups] in order.
///
/// Ported from `selection_dispatch` in
/// `d3-selection/src/selection/dispatch.js:30-34`.
void selectionDispatch<T>(
  List<List<D3Node?>> groups,
  String type, {
  bool bubbles = false,
  bool cancelable = false,
  T? detail,
}) {
  for (var j = 0, m = groups.length; j < m; ++j) {
    final group = groups[j];
    for (var i = 0, n = group.length; i < n; ++i) {
      final node = group[i];
      if (node == null) continue;
      node.dispatchEvent<T>(
        D3Event<T>(
          type,
          bubbles: bubbles,
          cancelable: cancelable,
          detail: detail,
        ),
      );
    }
  }
}

/// Dispatches a [D3Event<T>] of [type] with per-node parameters computed by
/// [params] to every non-null node in [groups].
///
/// Ported from `dispatchFunction` in
/// `d3-selection/src/selection/dispatch.js:24-28`.
void selectionDispatchBy<D, T>(
  List<List<D3Node?>> groups,
  String type,
  D3EventInit<T> Function(D3Node node, D datum, int index, List<D3Node?> group)
  params,
) {
  for (var j = 0, m = groups.length; j < m; ++j) {
    final group = groups[j];
    for (var i = 0, n = group.length; i < n; ++i) {
      final node = group[i];
      if (node == null) continue;
      final init = params(node, readNodeDatum<D>(node), i, group);
      node.dispatchEvent<T>(
        D3Event<T>(
          type,
          bubbles: init.bubbles,
          cancelable: init.cancelable,
          detail: init.detail,
        ),
      );
    }
  }
}
