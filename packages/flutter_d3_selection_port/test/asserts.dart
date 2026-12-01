// Ported from d3-selection v3.0.0 test/asserts.js (ISC, Mike Bostock).

import 'package:flutter_d3_selection_port/d3_selection.dart';
import 'package:test/test.dart';

// DIVERGES(d3-selection): harness-selection-scene-tree, asserts on D3Selection.

/// Asserts that [actual] has the expected [groups] and [parents] (defaulting to
/// `null` per group).
void assertSelection<D>(
  D3Selection<D> actual, {
  required List<List<D3Node?>> groups,
  List<D3Node?>? parents,
}) {
  final expectedParents = parents ?? List<D3Node?>.filled(groups.length, null);
  expect(actual.groups.length, groups.length);
  for (var j = 0; j < groups.length; j++) {
    expect(actual.groups[j], equals(groups[j]));
  }
  expect(actual.parents, equals(expectedParents));
}

/// Asserts that [actual] has the expected enter [groups] and [parents].
void assertEnterSelection<D>(
  D3EnterSelection<D> actual, {
  required List<List<D3EnterNode<D>?>> groups,
  List<D3Node?>? parents,
}) {
  final expectedParents = parents ?? List<D3Node?>.filled(groups.length, null);
  expect(actual.groups.length, groups.length);
  for (var j = 0; j < groups.length; j++) {
    expect(actual.groups[j], equals(groups[j]));
  }
  expect(actual.parents, equals(expectedParents));
}

/// Asserts that [actual] has the same groups and parents as [expected].
void assertSameSelection<D>(D3Selection<D> actual, D3Selection<D> expected) {
  assertSelection(actual, groups: expected.groups, parents: expected.parents);
}

/// Constructs a [D3EnterNode] matching upstream `enterNode(parent, data)`.
D3EnterNode<D> enterNode<D>(D3Node? parent, D data, [D3Node? next]) =>
    D3EnterNode<D>(parent, data, next: next);
