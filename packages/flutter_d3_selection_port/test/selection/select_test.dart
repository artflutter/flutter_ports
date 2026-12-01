// Ported from d3-selection v3.0.0 test/selection/select-test.js (ISC, Mike Bostock).
// ignore_for_file: missing_whitespace_between_adjacent_strings

import 'package:flutter_d3_selection_port/d3_selection.dart';
import 'package:test/test.dart';

import '../asserts.dart';
import '../support/scene_harness.dart';

void main() {
  test('selection.select(…) returns a selection', () {
    final doc = TestDocument.parse('<h1>hello</h1>');
    expect(select(doc.document).select('h1'), isA<D3Selection<Null>>());
  });

  test('selection.select(string) selects the first descendant that matches the '
      'selector string for each selected element', () {
    final doc = TestDocument.parse(
      "<h1><span id='one'></span><span id='two'></span></h1>"
      "<h1><span id='three'></span><span id='four'></span></h1>",
    );
    final one = doc.querySelector('#one')!;
    final three = doc.querySelector('#three')!;
    assertSelection(
      select(doc.document).selectAll('h1').select('span'),
      groups: <List<D3Node?>>[
        <D3Node?>[one, three],
      ],
      parents: <D3Node?>[doc.document],
    );
  });

  test(
    'selection.select(function) selects the return value of the given function '
    'for each selected element',
    () {
      final doc = TestDocument.parse("<span id='one'></span>");
      final one = doc.querySelector('#one')!;
      assertSelection(
        select(doc.document).selectBy((_, _, _, _) => one),
        groups: <List<D3Node?>>[
          <D3Node?>[one],
        ],
        parents: <D3Node?>[null],
      );
    },
  );

  test(
    'selection.select(function) passes the selector function data, index and '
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
          .selectBy((node, d, i, nodes) {
            results.add((node, d, i, nodes));
            return null;
          });

      expectCallbackRecords(results, <(D3Node?, String, int, List<D3Node?>)>[
        (three, 'child-0-0', 0, <D3Node?>[three, four]),
        (four, 'child-0-1', 1, <D3Node?>[three, four]),
        (five, 'child-1-0', 0, <D3Node?>[five, null]),
      ]);
    },
  );

  test(
    'selection.select(…) propagates data if defined on the originating element',
    () {
      final doc = TestDocument.parse('<parent><child>hello</child></parent>');
      final parent = doc.querySelector('parent')!..setDatum<int>(0);
      final child = doc.querySelector('child')!..setDatum<int>(42);
      selectTyped<int>(parent).select('child');
      expect(child.datumAs<int>(), 0);
    },
  );

  test('selection.select(…) will not propagate data if not defined on the '
      'originating element', () {
    final doc = TestDocument.parse('<parent><child>hello</child></parent>');
    final parent = doc.querySelector('parent')!;
    final child = doc.querySelector('child')!..setDatum<int>(42);
    select(parent).select('child');
    expect(child.datumAs<int>(), 42);
  });

  test(
    'selection.select(…) propagates parents from the originating selection',
    () {
      final doc = TestDocument.parse(
        '<parent><child>1</child></parent><parent><child>2</child></parent>',
      );
      final parents = select(doc.document).selectAll('parent');
      final childs = parents.select('child');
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
    'selection.select(…) can select elements when the originating selection is '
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
        selectAll(<D3Node>[one, two]).selectAll('child').select('span'),
        groups: <List<D3Node?>>[
          <D3Node?>[three],
          <D3Node?>[four],
        ],
        parents: <D3Node?>[one, two],
      );
    },
  );

  test('selection.select(…) skips missing originating elements', () {
    final doc = TestDocument.parse('<h1><span>hello</span></h1>');
    final h1 = doc.querySelector('h1')!;
    final span = doc.querySelector('span')!;
    assertSelection(
      selectAll(<D3Node?>[null, h1]).select('span'),
      groups: <List<D3Node?>>[
        <D3Node?>[null, span],
      ],
      parents: <D3Node?>[null],
    );
  });

  test('selection.select(…) skips missing originating elements when the '
      'originating selection is nested', () {
    final doc = TestDocument.parse(
      "<parent id='one'><child></child><child><span id='three'></span></child>"
      "</parent><parent id='two'><child></child><child><span id='four'>"
      '</span></child></parent>',
    );
    final one = doc.querySelector('#one')!;
    final two = doc.querySelector('#two')!;
    final three = doc.querySelector('#three')!;
    final four = doc.querySelector('#four')!;
    assertSelection(
      selectAll(<D3Node>[one, two])
          .selectAll('child')
          .selectBy((node, _, i, _) => (i & 1) != 0 ? node : null)
          .select('span'),
      groups: <List<D3Node?>>[
        <D3Node?>[null, three],
        <D3Node?>[null, four],
      ],
      parents: <D3Node?>[one, two],
    );
  });

  test('selection.selection() returns itself', () {
    final doc = TestDocument.parse('<h1>hello</h1>');
    final sel = select(doc.document).select('h1');
    expect(identical(sel, sel.selection()), isTrue);
    expect(identical(sel, sel.selection().selection()), isTrue);
  });
}
