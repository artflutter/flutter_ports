// Ported from d3-selection v3.0.0 test/selection/append-test.js (ISC, Mike Bostock).
// ignore_for_file: missing_whitespace_between_adjacent_strings

import 'package:flutter_d3_selection_port/d3_selection.dart';
import 'package:test/test.dart';

import '../asserts.dart';
import '../support/scene_harness.dart';

void main() {
  test('selection.append(…) returns a selection', () {
    final doc = TestDocument.parse();
    expect(select(doc.body).append('h1'), isA<D3Selection<Null>>());
  });

  test(
    'selection.append(name) appends a new element of the specified name as the '
    'last child of each selected element',
    () {
      final doc = TestDocument.parse(
        "<div id='one'><span class='before'></span></div>"
        "<div id='two'><span class='before'></span></div>",
      );
      final one = doc.querySelector('#one')!;
      final two = doc.querySelector('#two')!;
      final s = selectAll(<D3Node>[one, two]).append('span');
      final three = one.querySelector('span:last-child')!;
      final four = two.querySelector('span:last-child')!;
      assertSelection(
        s,
        groups: <List<D3Node?>>[
          <D3Node?>[three, four],
        ],
      );
    },
  );

  test('selection.append(name) observes the specified namespace, if any', () {
    final doc = TestDocument.parse("<div id='one'></div><div id='two'></div>");
    final one = doc.querySelector('#one')!;
    final two = doc.querySelector('#two')!;
    final s = selectAll(<D3Node>[one, two]).append('svg:g');
    final three = one.querySelector('g')!;
    final four = two.querySelector('g')!;
    expect(three.namespaceUri, 'http://www.w3.org/2000/svg');
    expect(four.namespaceUri, 'http://www.w3.org/2000/svg');
    assertSelection(
      s,
      groups: <List<D3Node?>>[
        <D3Node?>[three, four],
      ],
    );
  });

  test('selection.append(name) uses createElement, not createElementNS, if the '
      'implied namespace is the same as the document', () {
    final doc = TestDocument.parse("<div id='one'></div><div id='two'></div>");
    final one = doc.querySelector('#one')!;
    final two = doc.querySelector('#two')!;
    final s = selectAll(<D3Node>[one, two]).append('P');
    final three = one.querySelector('p')!;
    final four = two.querySelector('p')!;
    expect(three.namespaceUri, xhtml);
    expect(four.namespaceUri, xhtml);
    assertSelection(
      s,
      groups: <List<D3Node?>>[
        <D3Node?>[three, four],
      ],
    );
  });

  test('selection.append(name) observes the implicit namespace, if any', () {
    final doc = TestDocument.parse("<div id='one'></div><div id='two'></div>");
    final one = doc.querySelector('#one')!;
    final two = doc.querySelector('#two')!;
    final s = selectAll(<D3Node>[one, two]).append('svg');
    final three = one.querySelector('svg')!;
    final four = two.querySelector('svg')!;
    expect(three.namespaceUri, 'http://www.w3.org/2000/svg');
    expect(four.namespaceUri, 'http://www.w3.org/2000/svg');
    assertSelection(
      s,
      groups: <List<D3Node?>>[
        <D3Node?>[three, four],
      ],
    );
  });

  test('selection.append(name) observes the inherited namespace, if any', () {
    final doc = TestDocument.parse("<div id='one'></div><div id='two'></div>");
    final one = doc.querySelector('#one')!;
    final two = doc.querySelector('#two')!;
    final s = selectAll(<D3Node>[one, two]).append('svg').append('g');
    final three = one.querySelector('g')!;
    final four = two.querySelector('g')!;
    expect(three.namespaceUri, 'http://www.w3.org/2000/svg');
    expect(four.namespaceUri, 'http://www.w3.org/2000/svg');
    assertSelection(
      s,
      groups: <List<D3Node?>>[
        <D3Node?>[three, four],
      ],
    );
  });

  test('selection.append(name) observes a custom namespace, if any', () {
    try {
      namespaces['d3js'] = 'https://d3js.org/2016/namespace';
      final doc = TestDocument.parse(
        "<div id='one'></div><div id='two'></div>",
      );
      final one = doc.querySelector('#one')!;
      final two = doc.querySelector('#two')!;
      final s = selectAll(<D3Node>[one, two]).append('d3js');
      final three = one.querySelector('d3js')!;
      final four = two.querySelector('d3js')!;
      expect(three.namespaceUri, 'https://d3js.org/2016/namespace');
      expect(four.namespaceUri, 'https://d3js.org/2016/namespace');
      assertSelection(
        s,
        groups: <List<D3Node?>>[
          <D3Node?>[three, four],
        ],
      );
    } finally {
      namespaces.remove('d3js');
    }
  });

  test(
    'selection.append(function) appends the returned element as the last child '
    'of each selected element',
    () {
      final doc = TestDocument.parse(
        "<div id='one'><span class='before'></span></div>"
        "<div id='two'><span class='before'></span></div>",
      );
      final one = doc.querySelector('#one')!;
      final two = doc.querySelector('#two')!;
      final s = selectAll(<D3Node>[one, two])
          .appendBy((_, _, _, _) => D3Node('SPAN', namespace: xhtml));
      final three = one.querySelector('span:last-child')!;
      final four = two.querySelector('span:last-child')!;
      assertSelection(
        s,
        groups: <List<D3Node?>>[
          <D3Node?>[three, four],
        ],
      );
    },
  );

  test('selection.append(function) passes the creator function data, index and '
      'group', () {
    final doc = TestDocument.parse(
      "<parent id='one'><child id='three'></child><child id='four'></child>"
      "</parent><parent id='two'><child id='five'></child></parent>",
    );
    final one = doc.querySelector('#one')!;
    final two = doc.querySelector('#two')!;
    final three = doc.querySelector('#three')!;
    final four = doc.querySelector('#four')!;
    final five = doc.querySelector('#five')!;
    final results = <(D3Node, String, int, List<D3Node?>)>[];

    selectAll(<D3Node>[one, two])
        .datumBy<String>((_, _, i, _) => 'parent-$i')
        .selectAll('child')
        .dataBy<String, String>(
          (_, _, i, _) => <String>['child-$i-0', 'child-$i-1'],
        )
        .appendBy((node, d, i, nodes) {
          results.add((node, d, i, nodes));
          return D3Node('span', namespace: xhtml);
        });

    expectCallbackRecords(results, <(D3Node?, String, int, List<D3Node?>)>[
      (three, 'child-0-0', 0, <D3Node?>[three, four]),
      (four, 'child-0-1', 1, <D3Node?>[three, four]),
      (five, 'child-1-0', 0, <D3Node?>[five, null]),
    ]);
  });

  test(
    'selection.append(…) propagates data if defined on the originating element',
    () {
      final doc = TestDocument.parse('<parent><child>hello</child></parent>');
      final parent = doc.querySelector('parent')!..setDatum<int>(0);
      expect(selectTyped<int>(parent).append('child').getDatum(), 0);
    },
  );

  test('selection.append(…) will not propagate data if not defined on the '
      'originating element', () {
    final doc = TestDocument.parse('<parent><child>hello</child></parent>');
    final parent = doc.querySelector('parent')!;
    final child = doc.querySelector('child')!..setDatum<int>(42);
    select(parent).appendBy((_, _, _, _) => child);
    expect(child.datumAs<int>(), 42);
  });

  test(
    'selection.append(…) propagates parents from the originating selection',
    () {
      final doc = TestDocument.parse('<parent></parent><parent></parent>');
      final parents = select(doc.document).selectAll('parent');
      final childs = parents.append('child');
      assertSelection(
        parents,
        groups: <List<D3Node?>>[doc.querySelectorAll('parent')],
        parents: <D3Node?>[doc.document],
      );
      assertSelection(
        childs,
        groups: <List<D3Node?>>[doc.querySelectorAll('child')],
        parents: <D3Node?>[doc.document],
      );
      expect(identical(parents.parents, childs.parents), isTrue);
    },
  );

  test(
    'selection.append(…) can select elements when the originating selection is '
    'nested',
    () {
      final doc = TestDocument.parse(
        "<parent id='one'><child></child></parent>"
        "<parent id='two'><child></child></parent>",
      );
      final one = doc.querySelector('#one')!;
      final two = doc.querySelector('#two')!;
      final s = selectAll(<D3Node>[one, two]).selectAll('child').append('span');
      final three = one.querySelector('span')!;
      final four = two.querySelector('span')!;
      assertSelection(
        s,
        groups: <List<D3Node?>>[
          <D3Node?>[three],
          <D3Node?>[four],
        ],
        parents: <D3Node?>[one, two],
      );
    },
  );

  test('selection.append(…) skips missing originating elements', () {
    final doc = TestDocument.parse('<h1></h1>');
    final h1 = doc.querySelector('h1')!;
    final s = selectAll(<D3Node?>[null, h1]).append('span');
    final span = h1.querySelector('span')!;
    assertSelection(
      s,
      groups: <List<D3Node?>>[
        <D3Node?>[null, span],
      ],
    );
  });
}
