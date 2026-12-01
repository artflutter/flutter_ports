// Ported from d3-selection v3.0.0 test/selection/filter-test.js (ISC, Mike Bostock).
// ignore_for_file: missing_whitespace_between_adjacent_strings

import 'package:flutter_d3_selection_port/d3_selection.dart';
import 'package:test/test.dart';

import '../asserts.dart';
import '../support/scene_harness.dart';

void main() {
  test('selection.filter(…) returns a selection', () {
    final doc = TestDocument.parse('<h1>hello</h1>');
    expect(select(doc.body).filter('body'), isA<D3Selection<Null>>());
  });

  test(
    'selection.filter(string) retains the selected elements that matches the '
    'selector string',
    () {
      final doc = TestDocument.parse(
        "<h1><span id='one'></span><span id='two'></span></h1>"
        "<h1><span id='three'></span><span id='four'></span></h1>",
      );
      final one = doc.querySelector('#one')!;
      final three = doc.querySelector('#three')!;
      assertSelection(
        select(doc.document).selectAll('span').filter('#one,#three'),
        groups: <List<D3Node?>>[
          <D3Node?>[one, three],
        ],
        parents: <D3Node?>[doc.document],
      );
    },
  );

  test(
    'selection.filter(function) retains elements for which the given function '
    'returns true',
    () {
      final doc = TestDocument.parse(
        "<h1><span id='one'></span><span id='two'></span></h1>"
        "<h1><span id='three'></span><span id='four'></span></h1>",
      );
      final one = doc.querySelector('#one')!;
      final two = doc.querySelector('#two')!;
      final three = doc.querySelector('#three')!;
      final four = doc.querySelector('#four')!;
      assertSelection(
        selectAll(<D3Node>[one, two, three, four])
            .filterBy((_, _, i, _) => (i & 1) != 0),
        groups: <List<D3Node?>>[
          <D3Node?>[two, four],
        ],
        parents: <D3Node?>[null],
      );
    },
  );

  test(
    'selection.filter(function) passes the selector function data, index and '
    'group',
    () {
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
          .filterBy((node, d, i, nodes) {
            results.add((node, d, i, nodes));
            return false;
          });

      expectCallbackRecords(results, <(D3Node?, String, int, List<D3Node?>)>[
        (three, 'child-0-0', 0, <D3Node?>[three, four]),
        (four, 'child-0-1', 1, <D3Node?>[three, four]),
        (five, 'child-1-0', 0, <D3Node?>[five, null]),
      ]);
    },
  );

  test(
    'selection.filter(…) propagates parents from the originating selection',
    () {
      final doc = TestDocument.parse(
        '<parent><child>1</child></parent><parent><child>2</child></parent>',
      );
      final parents = select(doc.document).selectAll('parent');
      final parents2 = parents.filterBy((_, _, _, _) => true);
      assertSelection(
        parents,
        groups: <List<D3Node?>>[doc.querySelectorAll('parent')],
        parents: <D3Node?>[doc.document],
      );
      assertSelection(
        parents2,
        groups: <List<D3Node?>>[doc.querySelectorAll('parent')],
        parents: <D3Node?>[doc.document],
      );
      expect(identical(parents.parents, parents2.parents), isTrue);
    },
  );

  test(
    'selection.filter(…) can filter elements when the originating selection is '
    'nested',
    () {
      final doc = TestDocument.parse(
        "<parent id='one'><child><span id='three'></span></child></parent>"
        "<parent id='two'><child><span id='four'></span></child></parent>",
      );
      final one = doc.querySelector('#one')!;
      final two = doc.querySelector('#two')!;
      final three = doc.querySelector('#three')!;
      final four = doc.querySelector('#four')!;
      assertSelection(
        selectAll(<D3Node>[one, two]).selectAll('span').filter('*'),
        groups: <List<D3Node?>>[
          <D3Node?>[three],
          <D3Node?>[four],
        ],
        parents: <D3Node?>[one, two],
      );
    },
  );

  test('selection.filter(…) skips missing originating elements and does not '
      'retain the original indexes', () {
    final doc = TestDocument.parse('<h1>hello</h1>');
    final h1 = doc.querySelector('h1')!;
    assertSelection(
      selectAll(<D3Node?>[null, h1]).filter('*'),
      groups: <List<D3Node?>>[
        <D3Node?>[h1],
      ],
      parents: <D3Node?>[null],
    );
  });

  test('selection.filter(…) skips missing originating elements when the '
      'originating selection is nested', () {
    final doc = TestDocument.parse(
      "<parent id='one'><child></child><child id='three'></child></parent>"
      "<parent id='two'><child></child><child id='four'></child></parent>",
    );
    final one = doc.querySelector('#one')!;
    final two = doc.querySelector('#two')!;
    final three = doc.querySelector('#three')!;
    final four = doc.querySelector('#four')!;
    assertSelection(
      selectAll(<D3Node>[one, two])
          .selectAll('child')
          .selectBy((node, _, i, _) => (i & 1) != 0 ? node : null)
          .filter('*'),
      groups: <List<D3Node?>>[
        <D3Node?>[three],
        <D3Node?>[four],
      ],
      parents: <D3Node?>[one, two],
    );
  });
}
