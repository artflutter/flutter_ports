// Original code, not ported from d3-selection: Node.js reference data.
// ignore_for_file: lines_longer_than_80_chars

/// Recorded General Update Pattern join step from upstream Node.js d3-selection.
final class const RefJoinStep({
  required final List<String> data,
  required final List<String?> enterData,
  required final List<String?> enterNext,
  required final List<String?> updateData,
  required final List<String?> exitData,
  required final List<String> domOrder,
  required final List<String> selOrder,
}) {
  /// Creates a reference join step.
  this;
}

/// Recorded namespace resolution from upstream Node.js d3-selection.
final class const RefNamespaceCase({
  required final String name,
  required final String? space,
  required final String local,
}) {
  /// Creates a reference namespace case.
  this;
}

/// Upstream Node.js version used to generate this reference file.
const String refNodeVersion = 'v24.22.1';

/// Keyed General Update Pattern reference trace.
const List<RefJoinStep> refKeyedTrace = <RefJoinStep>[
  RefJoinStep(
    data: <String>['A', 'B', 'C', 'D', 'E'],
    enterData: <String?>['A', 'B', 'C', 'D', 'E'],
    enterNext: <String?>[null, null, null, null, null],
    updateData: <String?>[null, null, null, null, null],
    exitData: <String?>[],
    domOrder: <String>['A', 'B', 'C', 'D', 'E'],
    selOrder: <String>['A', 'B', 'C', 'D', 'E'],
  ),
  RefJoinStep(
    data: <String>['D', 'B', 'F', 'A', 'G'],
    enterData: <String?>[null, null, 'F', null, 'G'],
    enterNext: <String?>[null, null, 'A', null, null],
    updateData: <String?>['D', 'B', null, 'A', null],
    exitData: <String?>[null, null, 'C', null, 'E'],
    domOrder: <String>['D', 'B', 'F', 'A', 'G'],
    selOrder: <String>['D', 'B', 'F', 'A', 'G'],
  ),
  RefJoinStep(
    data: <String>['G', 'A', 'H'],
    enterData: <String?>[null, null, 'H'],
    enterNext: <String?>[null, null, null],
    updateData: <String?>['G', 'A', null],
    exitData: <String?>['D', 'B', 'F', null, null],
    domOrder: <String>['G', 'A', 'H'],
    selOrder: <String>['G', 'A', 'H'],
  ),
  RefJoinStep(
    data: <String>['C', 'B', 'A'],
    enterData: <String?>['C', 'B', null],
    enterNext: <String?>['A', 'A', null],
    updateData: <String?>[null, null, 'A'],
    exitData: <String?>['G', null, 'H'],
    domOrder: <String>['C', 'B', 'A'],
    selOrder: <String>['C', 'B', 'A'],
  ),
  RefJoinStep(
    data: <String>[],
    enterData: <String?>[],
    enterNext: <String?>[],
    updateData: <String?>[],
    exitData: <String?>['C', 'B', 'A'],
    domOrder: <String>[],
    selOrder: <String>[],
  ),
  RefJoinStep(
    data: <String>['X', 'Y', 'Z'],
    enterData: <String?>['X', 'Y', 'Z'],
    enterNext: <String?>[null, null, null],
    updateData: <String?>[null, null, null],
    exitData: <String?>[],
    domOrder: <String>['X', 'Y', 'Z'],
    selOrder: <String>['X', 'Y', 'Z'],
  ),
];

/// Index-based General Update Pattern reference trace.
const List<RefJoinStep> refIndexTrace = <RefJoinStep>[
  RefJoinStep(
    data: <String>['A', 'B', 'C'],
    enterData: <String?>['A', 'B', 'C'],
    enterNext: <String?>[null, null, null],
    updateData: <String?>[null, null, null],
    exitData: <String?>[],
    domOrder: <String>['A', 'B', 'C'],
    selOrder: <String>['A', 'B', 'C'],
  ),
  RefJoinStep(
    data: <String>['D', 'E', 'F', 'G', 'H'],
    enterData: <String?>[null, null, null, 'G', 'H'],
    enterNext: <String?>[null, null, null, null, null],
    updateData: <String?>['D', 'E', 'F', null, null],
    exitData: <String?>[null, null, null],
    domOrder: <String>['D', 'E', 'F', 'G', 'H'],
    selOrder: <String>['D', 'E', 'F', 'G', 'H'],
  ),
  RefJoinStep(
    data: <String>['X', 'Y'],
    enterData: <String?>[null, null],
    enterNext: <String?>[null, null],
    updateData: <String?>['X', 'Y'],
    exitData: <String?>[null, null, 'F', 'G', 'H'],
    domOrder: <String>['X', 'Y'],
    selOrder: <String>['X', 'Y'],
  ),
  RefJoinStep(
    data: <String>['Z'],
    enterData: <String?>[null],
    enterNext: <String?>[null],
    updateData: <String?>['Z'],
    exitData: <String?>[null, 'Y'],
    domOrder: <String>['Z'],
    selOrder: <String>['Z'],
  ),
];

/// Duplicate-key General Update Pattern reference trace.
const List<RefJoinStep> refDuplicateTrace = <RefJoinStep>[
  RefJoinStep(
    data: <String>['a', 'b', 'c'],
    enterData: <String?>['a', 'b', 'c'],
    enterNext: <String?>[null, null, null],
    updateData: <String?>[null, null, null],
    exitData: <String?>[],
    domOrder: <String>['a', 'b', 'c'],
    selOrder: <String>['a', 'b', 'c'],
  ),
  RefJoinStep(
    data: <String>['a', 'a', 'c', 'd', 'd'],
    enterData: <String?>[null, 'a', null, 'd', 'd'],
    enterNext: <String?>[null, 'c', null, null, null],
    updateData: <String?>['a', null, 'c', null, null],
    exitData: <String?>[null, 'b', null],
    domOrder: <String>['a', 'a', 'c', 'd', 'd'],
    selOrder: <String>['a', 'a', 'c', 'd', 'd'],
  ),
  RefJoinStep(
    data: <String>['c', 'b'],
    enterData: <String?>[null, 'b'],
    enterNext: <String?>[null, null],
    updateData: <String?>['c', null],
    exitData: <String?>['a', 'a', null, 'd', 'd'],
    domOrder: <String>['c', 'b'],
    selOrder: <String>['c', 'b'],
  ),
];

/// Upstream sorted ascending order.
const List<int> refSortedAsc = <int>[1, 2, 3, 4, 5];

/// Upstream sorted descending order.
const List<int> refSortedDesc = <int>[5, 4, 3, 2, 1];

/// Upstream local inheritance expectations before removal.
const Map<String, String?> refLocalBeforeRemove = <String, String?>{
  'rA': 'root-A',
  'c1A': 'c1-A',
  'c2A': 'root-A',
  'leaf1A': 'c1-A',
  'leaf2A': 'root-A',
  'rB': null,
  'leaf1B': null,
  'leaf2B': 'c2-B',
};

/// Upstream local removal return values and post-remove lookup.
const bool refLocalRemovedC1 = true;
const bool refLocalRemovedLeaf1 = false;
const String refLocalLeaf1After = 'root-A';

/// Upstream namespace() resolutions.
const List<RefNamespaceCase> refNamespaceCases = <RefNamespaceCase>[
  RefNamespaceCase(name: 'foo', space: null, local: 'foo'),
  RefNamespaceCase(name: 'foo:bar', space: null, local: 'bar'),
  RefNamespaceCase(
    name: 'svg',
    space: 'http://www.w3.org/2000/svg',
    local: 'svg',
  ),
  RefNamespaceCase(
    name: 'svg:g',
    space: 'http://www.w3.org/2000/svg',
    local: 'g',
  ),
  RefNamespaceCase(
    name: 'xhtml:div',
    space: 'http://www.w3.org/1999/xhtml',
    local: 'div',
  ),
  RefNamespaceCase(
    name: 'xlink:href',
    space: 'http://www.w3.org/1999/xlink',
    local: 'href',
  ),
  RefNamespaceCase(
    name: 'xml:lang',
    space: 'http://www.w3.org/XML/1998/namespace',
    local: 'lang',
  ),
  RefNamespaceCase(
    name: 'xmlns:xlink',
    space: 'http://www.w3.org/2000/xmlns/',
    local: 'xmlns:xlink',
  ),
];
