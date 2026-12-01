// Ported from d3-selection v3.0.0 test/selection/selectAll-test.js (ISC, Mike Bostock).
// ignore_for_file: file_names, missing_whitespace_between_adjacent_strings

import 'package:flutter_d3_selection_port/d3_selection.dart';
import 'package:test/test.dart';

import '../asserts.dart';
import '../support/scene_harness.dart';

void main() {
  test('selection.selectAll(…) returns a selection', () {
    final doc = TestDocument.parse('<h1>hello</h1>');
    expect(select(doc.document).selectAll('h1'), isA<D3Selection<Null>>());
  });

  test('selection.selectAll(string) selects all descendants that match the '
      'selector string for each selected element', () {
    final doc = TestDocument.parse(
      "<h1 id='one'><span></span><span></span></h1>"
      "<h1 id='two'><span></span><span></span></h1>",
    );
    final one = doc.querySelector('#one')!;
    final two = doc.querySelector('#two')!;
    assertSelection(
      selectAll(<D3Node>[one, two]).selectAll('span'),
      groups: <List<D3Node?>>[
        one.querySelectorAll('span'),
        two.querySelectorAll('span'),
      ],
      parents: <D3Node?>[one, two],
    );
  });

  test('selection.selectAll(function) selects the return values of the given '
      'function for each selected element', () {
    final doc = TestDocument.parse("<span id='one'></span>");
    final one = doc.querySelector('#one')!;
    assertSelection(
      select(doc.document).selectAllBy((_, _, _, _) => <D3Node>[one]),
      groups: <List<D3Node?>>[
        <D3Node?>[one],
      ],
      parents: <D3Node?>[doc.document],
    );
  });

  test('selection.selectAll(function) passes the selector function data, index '
      'and group', () {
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
        .selectAllBy((node, d, i, nodes) {
          results.add((node, d, i, nodes));
          return null;
        });

    expectCallbackRecords(results, <(D3Node?, String, int, List<D3Node?>)>[
      (three, 'child-0-0', 0, <D3Node?>[three, four]),
      (four, 'child-0-1', 1, <D3Node?>[three, four]),
      (five, 'child-1-0', 0, <D3Node?>[five, null]),
    ]);
  });

  test('selection.selectAll(…) will not propagate data', () {
    final doc = TestDocument.parse('<parent><child>hello</child></parent>');
    final parent = doc.querySelector('parent')!..setDatum<int>(42);
    final child = doc.querySelector('child')!;
    selectTyped<int>(parent).selectAll('child');
    expect(child.hasDatum, isFalse);
  });

  test('selection.selectAll(…) groups selected elements by their parent in the '
      'originating selection', () {
    final doc = TestDocument.parse(
      "<parent id='one'><child id='three'></child></parent>"
      "<parent id='two'><child id='four'></child></parent>",
    );
    final one = doc.querySelector('#one')!;
    final two = doc.querySelector('#two')!;
    final three = doc.querySelector('#three')!;
    final four = doc.querySelector('#four')!;
    assertSelection(
      select(doc.document).selectAll('parent').selectAll('child'),
      groups: <List<D3Node?>>[
        <D3Node?>[three],
        <D3Node?>[four],
      ],
      parents: <D3Node?>[one, two],
    );
    assertSelection(
      select(doc.document).selectAll('child'),
      groups: <List<D3Node?>>[
        <D3Node?>[three, four],
      ],
      parents: <D3Node?>[doc.document],
    );
  });

  test(
    'selection.selectAll(…) can select elements when the originating selection '
    'is nested',
    () {
      final doc = TestDocument.parse(
        "<parent id='one'><child id='three'><span id='five'></span></child>"
        "</parent><parent id='two'><child id='four'><span id='six'></span>"
        '</child></parent>',
      );
      final one = doc.querySelector('#one')!;
      final two = doc.querySelector('#two')!;
      final three = doc.querySelector('#three')!;
      final four = doc.querySelector('#four')!;
      final five = doc.querySelector('#five')!;
      final six = doc.querySelector('#six')!;
      assertSelection(
        selectAll(<D3Node>[one, two]).selectAll('child').selectAll('span'),
        groups: <List<D3Node?>>[
          <D3Node?>[five],
          <D3Node?>[six],
        ],
        parents: <D3Node?>[three, four],
      );
    },
  );

  test('selection.selectAll(…) skips missing originating elements', () {
    final doc = TestDocument.parse('<h1><span>hello</span></h1>');
    final h1 = doc.querySelector('h1')!;
    final span = doc.querySelector('span')!;
    assertSelection(
      selectAll(<D3Node?>[null, h1]).selectAll('span'),
      groups: <List<D3Node?>>[
        <D3Node?>[span],
      ],
      parents: <D3Node?>[h1],
    );
  });

  test('selection.selectAll(…) skips missing originating elements when the '
      'originating selection is nested', () {
    final doc = TestDocument.parse(
      "<parent id='one'><child></child><child id='three'><span id='five'>"
      "</span></child></parent><parent id='two'><child></child>"
      "<child id='four'><span id='six'></span></child></parent>",
    );
    final one = doc.querySelector('#one')!;
    final two = doc.querySelector('#two')!;
    final three = doc.querySelector('#three')!;
    final four = doc.querySelector('#four')!;
    final five = doc.querySelector('#five')!;
    final six = doc.querySelector('#six')!;
    assertSelection(
      selectAll(<D3Node>[one, two])
          .selectAll('child')
          .selectBy((node, _, i, _) => (i & 1) != 0 ? node : null)
          .selectAll('span'),
      groups: <List<D3Node?>>[
        <D3Node?>[five],
        <D3Node?>[six],
      ],
      parents: <D3Node?>[three, four],
    );
  });
}
