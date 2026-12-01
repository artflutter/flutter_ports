// Ported from d3-selection v3.0.0 src/selection/order.js (ISC, Mike Bostock).

import 'dart:typed_data';

import 'package:flutter_d3_selection_port/src/scene/d3_node.dart';

// DIVERGES(d3-selection): adapt-selection-fast-forms, O(n) in-place reorder.

/// Re-inserts elements into their parent containers so document order matches
/// selection order, skipping nodes already in order and reordering full
/// same-parent permutations in O(n) without repeated list shifts.
///
/// Ported from `selection_order` in `d3-selection/src/selection/order.js:1-13`.
void selectionOrder(List<List<D3Node?>> groups) {
  for (var j = 0, m = groups.length; j < m; ++j) {
    final group = groups[j];
    final n = group.length;
    if (n <= 1) continue;

    // Single linear scan: check if all non-null nodes share one parent and
    // whether they are already in strictly increasing childIndex order.
    D3Node? commonParent;
    var sameParent = true;
    var alreadyOrdered = true;
    var nonNullCount = 0;
    var prevIdx = -1;

    for (var i = 0; i < n; ++i) {
      final node = group[i];
      if (node == null) continue;
      nonNullCount++;
      final p = node.parent;
      if (nonNullCount == 1) {
        commonParent = p;
        prevIdx = node.childIndex;
      } else if (sameParent) {
        if (!identical(p, commonParent)) {
          sameParent = false;
          alreadyOrdered = false;
        } else {
          final idx = node.childIndex;
          if (idx <= prevIdx) alreadyOrdered = false;
          prevIdx = idx;
        }
      }
    }

    if (nonNullCount <= 1) continue;

    if (sameParent && commonParent != null) {
      if (alreadyOrdered) continue;

      final parentKids = commonParent.rawChildren;
      if (parentKids != null && nonNullCount == parentKids.length) {
        // Verify all non-null nodes are distinct in O(n) using childIndex.
        final seen = Uint8List(nonNullCount);
        var distinct = true;
        for (var i = 0; i < n; ++i) {
          final node = group[i];
          if (node == null) continue;
          final ci = node.childIndex;
          if (seen[ci] != 0) {
            distinct = false;
            break;
          }
          seen[ci] = 1;
        }
        if (distinct) {
          commonParent.reorderAllChildrenInPlace(group);
          continue;
        }
      }
    }

    // General backwards pass (partial subsets or multi-parent groups).
    var i = n - 1;
    var next = group[i];
    while (--i >= 0) {
      final node = group[i];
      if (node != null) {
        if (next != null) {
          final nextParent = next.parent;
          if (nextParent != null) {
            if (identical(node.parent, nextParent)) {
              if (node.childIndex >= next.childIndex) {
                nextParent.insertBefore(node, next);
              }
            } else if ((node.compareDocumentPosition(next) ^
                    d3PositionFollowing) !=
                0) {
              nextParent.insertBefore(node, next);
            }
          }
        }
        next = node;
      }
    }
  }
}
