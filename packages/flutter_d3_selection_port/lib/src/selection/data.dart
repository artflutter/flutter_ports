// Ported from d3-selection v3.0.0 src/selection/data.js (ISC, Mike Bostock).

import 'dart:collection';

import 'package:flutter_d3_selection_port/src/scene/d3_node.dart';
import 'package:flutter_d3_selection_port/src/selection/each.dart';
import 'package:flutter_d3_selection_port/src/selection/enter.dart';
import 'package:flutter_d3_selection_port/src/selection/index.dart';

// DIVERGES(d3-selection): adapt-selection-fast-forms, single-pass O(n) key map.

void _bindIndex<N>(
  D3Node? parent,
  List<D3Node?> group,
  List<D3EnterNode<N>?> enter,
  List<D3Node?> update,
  List<D3Node?> exit,
  List<N> data,
) {
  final groupLength = group.length;
  final dataLength = data.length;
  var i = 0;

  // Put any non-null nodes that fit into update; missing slots into enter.
  for (; i < dataLength; ++i) {
    final node = i < groupLength ? group[i] : null;
    if (node != null) {
      node.setDatumQuiet<N>(data[i]);
      update[i] = node;
    } else {
      enter[i] = D3EnterNode<N>(parent, data[i]);
    }
  }

  // Put any remaining non-null nodes that don't fit into exit.
  for (; i < groupLength; ++i) {
    final node = group[i];
    if (node != null) {
      exit[i] = node;
    }
  }
  parent?.bumpTreeRevision();
}

void _bindKey<D, N>(
  D3Node? parent,
  List<D3Node?> group,
  List<D3EnterNode<N>?> enter,
  List<D3Node?> update,
  List<D3Node?> exit,
  List<N> data,
  String Function(N datum, int index) key,
  String Function(D3Node node, D datum, int index, List<D3Node?> group)?
  nodeKey,
) {
  final groupLength = group.length;
  final dataLength = data.length;
  final indexByKey = HashMap<String, int>();
  final nullIsN = null is N;

  // Pass 1: map each existing node's key -> group index; duplicates go to exit.
  if (nodeKey != null) {
    for (var i = 0; i < groupLength; ++i) {
      final node = group[i];
      if (node == null) continue;
      final k = nodeKey(node, readNodeDatum<D>(node), i, group);
      if (indexByKey.containsKey(k)) {
        exit[i] = node;
      } else {
        indexByKey[k] = i;
      }
    }
  } else {
    for (var i = 0; i < groupLength; ++i) {
      final node = group[i];
      if (node == null) continue;
      final raw = node.datum;
      final String? k;
      if (node.hasDatum && raw is N) {
        k = key(raw, i);
      } else if (nullIsN) {
        k = key(null as N, i);
      } else {
        k = null;
      }
      if (k == null || indexByKey.containsKey(k)) {
        exit[i] = node;
      } else {
        indexByKey[k] = i;
      }
    }
  }

  // Pass 2: match each datum against indexByKey (removing matched key so
  // duplicate data keys enter).
  for (var i = 0; i < dataLength; ++i) {
    final datum = data[i];
    final k = key(datum, i);
    final idx = indexByKey.remove(k);
    if (idx != null) {
      final node = group[idx]!;
      update[i] = node;
      node.setDatumQuiet<N>(datum);
    } else {
      enter[i] = D3EnterNode<N>(parent, datum);
    }
  }

  // Pass 3: any unmatched keys remaining in indexByKey move directly to exit
  // with zero second hash lookups and zero keyValues list allocation.
  if (indexByKey.isNotEmpty) {
    for (final idx in indexByKey.values) {
      exit[idx] = group[idx];
    }
  }
  parent?.bumpTreeRevision();
}

void _linkEnterNext<N>(
  List<D3EnterNode<N>?> enterGroup,
  List<D3Node?> updateGroup,
  int dataLength,
) {
  var i1 = 0;
  for (var i0 = 0; i0 < dataLength; ++i0) {
    final previous = enterGroup[i0];
    if (previous != null) {
      if (i0 >= i1) i1 = i0 + 1;
      D3Node? next;
      while (i1 < dataLength) {
        next = updateGroup[i1];
        if (next != null) break;
        ++i1;
      }
      previous.next = next;
    }
  }
}

/// Returns all bound data of type [D] across non-null nodes in [groups].
///
/// Ported from `selection_data` getter in
/// `d3-selection/src/selection/data.js:79`.
List<D> selectionDataValues<D>(List<List<D3Node?>> groups) {
  final result = <D>[];
  for (var j = 0, m = groups.length; j < m; ++j) {
    final group = groups[j];
    for (var i = 0, n = group.length; i < n; ++i) {
      final node = group[i];
      if (node != null) {
        result.add(readNodeDatum<D>(node));
      }
    }
  }
  return result;
}

/// Joins constant [values] to each group in [groups], returning a typed
/// [D3DataJoin<N>].
///
/// Ported from `selection_data` in `d3-selection/src/selection/data.js:78-115`.
D3DataJoin<N> selectionData<D, N>(
  List<List<D3Node?>> groups,
  List<D3Node?> parents,
  List<N> values, {
  String Function(N datum, int index)? key,
  String Function(D3Node node, D datum, int index, List<D3Node?> group)?
  nodeKey,
}) {
  final m = groups.length;
  final dataLength = values.length;
  final update = List<List<D3Node?>>.filled(m, const <D3Node?>[]);
  final enter = List<List<D3EnterNode<N>?>>.filled(m, const []);
  final exit = List<List<D3Node?>>.filled(m, const <D3Node?>[]);

  for (var j = 0; j < m; ++j) {
    final parent = parents[j];
    final group = groups[j];
    final enterGroup = enter[j] = List<D3EnterNode<N>?>.filled(
      dataLength,
      null,
    );
    final updateGroup = update[j] = List<D3Node?>.filled(dataLength, null);
    final exitGroup = exit[j] = List<D3Node?>.filled(group.length, null);

    if (key != null) {
      _bindKey<D, N>(
        parent,
        group,
        enterGroup,
        updateGroup,
        exitGroup,
        values,
        key,
        nodeKey,
      );
    } else {
      _bindIndex<N>(parent, group, enterGroup, updateGroup, exitGroup, values);
    }

    _linkEnterNext<N>(enterGroup, updateGroup, dataLength);
  }

  return D3DataJoin<N>(
    groups: update,
    parents: parents,
    enterGroups: enter,
    exitGroups: exit,
  );
}

/// Joins per-group data returned by [values] to each group in [groups],
/// returning a typed [D3DataJoin<N>].
///
/// Ported from `selection_data` function form in
/// `d3-selection/src/selection/data.js:78-115`.
D3DataJoin<N> selectionDataBy<D, N, P>(
  List<List<D3Node?>> groups,
  List<D3Node?> parents,
  List<N> Function(
    D3Node? parent,
    P? parentDatum,
    int groupIndex,
    List<D3Node?> parents,
  )
  values, {
  String Function(N datum, int index)? key,
  String Function(D3Node node, D datum, int index, List<D3Node?> group)?
  nodeKey,
}) {
  final m = groups.length;
  final update = List<List<D3Node?>>.filled(m, const <D3Node?>[]);
  final enter = List<List<D3EnterNode<N>?>>.filled(m, const []);
  final exit = List<List<D3Node?>>.filled(m, const <D3Node?>[]);

  for (var j = 0; j < m; ++j) {
    final parent = parents[j];
    final group = groups[j];
    final data = values(parent, parent?.datumAs<P>(), j, parents);
    final dataLength = data.length;
    final enterGroup = enter[j] = List<D3EnterNode<N>?>.filled(
      dataLength,
      null,
    );
    final updateGroup = update[j] = List<D3Node?>.filled(dataLength, null);
    final exitGroup = exit[j] = List<D3Node?>.filled(group.length, null);

    if (key != null) {
      _bindKey<D, N>(
        parent,
        group,
        enterGroup,
        updateGroup,
        exitGroup,
        data,
        key,
        nodeKey,
      );
    } else {
      _bindIndex<N>(parent, group, enterGroup, updateGroup, exitGroup, data);
    }

    _linkEnterNext<N>(enterGroup, updateGroup, dataLength);
  }

  return D3DataJoin<N>(
    groups: update,
    parents: parents,
    enterGroups: enter,
    exitGroups: exit,
  );
}
