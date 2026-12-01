// Ported from d3-selection v3.0.0 test/selection/insert-test.js (ISC, Mike Bostock).
// ignore_for_file: missing_whitespace_between_adjacent_strings

import 'package:flutter_d3_selection_port/d3_selection.dart';
import 'package:test/test.dart';

import '../asserts.dart';
import '../support/scene_harness.dart';

void main() {
  test('selection.insert(name, before) inserts a new element of the specified '
      'name before the specified child of each selected element', () {
    final doc = TestDocument.parse(
      "<div id='one'><span class='before'></span></div>"
      "<div id='two'><span class='before'></span></div>",
    );
    final one = doc.querySelector('#one')!;
    final two = doc.querySelector('#two')!;
    final s = selectAll(<D3Node>[one, two]).insert('span', '.before');
    final three = one.querySelector('span:first-child')!;
    final four = two.querySelector('span:first-child')!;
    assertSelection(
      s,
      groups: <List<D3Node?>>[
        <D3Node?>[three, four],
      ],
      parents: <D3Node?>[null],
    );
  });

  test(
    'selection.insert(function, function) inserts the returned element before '
    'the specified child of each selected element',
    () {
      final doc = TestDocument.parse(
        "<div id='one'><span class='before'></span></div>"
        "<div id='two'><span class='before'></span></div>",
      );
      final one = doc.querySelector('#one')!;
      final two = doc.querySelector('#two')!;
      final s = selectAll(<D3Node>[one, two]).insertBy(
        (_, _, _, _) => D3Node('SPAN', namespace: xhtml),
        (node, _, _, _) => node.firstChild,
      );
      final three = one.querySelector('span:first-child')!;
      final four = two.querySelector('span:first-child')!;
      assertSelection(
        s,
        groups: <List<D3Node?>>[
          <D3Node?>[three, four],
        ],
        parents: <D3Node?>[null],
      );
    },
  );

  test(
    'selection.insert(function, function) inserts the returned element as the '
    'last child if the selector function returns null',
    () {
      final doc = TestDocument.parse(
        "<div id='one'><span class='before'></span></div>"
        "<div id='two'><span class='before'></span></div>",
      );
      final one = doc.querySelector('#one')!;
      final two = doc.querySelector('#two')!;
      final s = selectAll(<D3Node>[one, two]).insertBy(
        (_, _, _, _) => D3Node('SPAN', namespace: xhtml),
        (_, _, _, _) => null,
      );
      final three = one.querySelector('span:last-child')!;
      final four = two.querySelector('span:last-child')!;
      assertSelection(
        s,
        groups: <List<D3Node?>>[
          <D3Node?>[three, four],
        ],
        parents: <D3Node?>[null],
      );
    },
  );

  test(
    'selection.insert(name, function) passes the selector function data, index '
    'and group',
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
          .insertBy((node, _, _, _) => creator('span')(node), (
            node,
            d,
            i,
            nodes,
          ) {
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
}
