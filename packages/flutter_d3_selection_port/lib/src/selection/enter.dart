// Ported from d3-selection v3.0.0 src/selection/enter.js (ISC, Mike Bostock).
// ignore_for_file: avoid_equals_and_hash_code_on_mutable_classes

import 'package:flutter_d3_selection_port/src/namespaces.dart';
import 'package:flutter_d3_selection_port/src/scene/d3_node.dart';
import 'package:flutter_d3_selection_port/src/selection/index.dart';
import 'package:flutter_d3_selection_port/src/selection/sparse.dart';

// DIVERGES(d3-selection): adapt-selection-typed-api, generic D3EnterNode<D>.

/// Placeholder node for an entering datum in a [D3EnterSelection].
///
/// When materialized via `append` or `insert`, [appendChild] inserts the new
/// [D3Node] into [parent] immediately before [next] (the following update
/// node), preserving data order.
///
/// Ported from `EnterNode` in `d3-selection/src/selection/enter.js:8-22`.
final class D3EnterNode<D>(
  /// The parent container node into which the materialized node is inserted.
  final D3Node? parent,

  /// The entering datum of type [D].
  final D datum, {

  /// The next following update node in the group, or `null` to append at end.
  var D3Node? next,
}) {
  /// Creates an enter placeholder bound to [datum] under [parent].
  this;

  /// The inherited XML namespace URI of [parent] (defaults to [xhtml]).
  String get namespace => parent?.namespace ?? xhtml;

  /// Inserts [child] into [parent] before [next] and returns [child].
  D3Node appendChild(D3Node child) => parent!.insertBefore(child, next);

  /// Inserts [child] into [parent] before [before] and returns [child].
  D3Node insertBefore(D3Node child, D3Node? before) =>
      parent!.insertBefore(child, before);

  /// Queries the first matching descendant under [parent].
  D3Node? querySelector(String selector) => parent?.querySelector(selector);

  /// Queries all matching descendants under [parent].
  List<D3Node> querySelectorAll(String selector) =>
      parent?.querySelectorAll(selector) ?? <D3Node>[];

  @override
  bool operator ==(Object other) =>
      other is D3EnterNode<D> &&
      identical(other.parent, parent) &&
      other.datum == datum &&
      identical(other.next, next);

  @override
  int get hashCode =>
      Object.hash(identityHashCode(parent), datum, identityHashCode(next));

  @override
  String toString() => 'D3EnterNode<$D>(datum: $datum, parent: $parent)';
}

/// Returns an empty sparse [D3EnterSelection] sharing [parents] when called on
/// a selection that has not performed a data join.
///
/// Ported from `selection_enter` in `d3-selection/src/selection/enter.js:4-6`.
D3EnterSelection<D> selectionEnterEmpty<D>(
  List<List<D3Node?>> groups,
  List<D3Node?> parents,
) => D3EnterSelection<D>(<List<D3EnterNode<D>?>>[
  for (final g in groups) selectionSparse<D3EnterNode<D>>(g),
], parents);
