// Ported from d3-selection v3.0.0 test/selection/sort-test.js (ISC, Mike Bostock).
// ignore_for_file: missing_whitespace_between_adjacent_strings

import 'package:flutter_d3_selection_port/d3_selection.dart';
import 'package:test/test.dart';

import '../asserts.dart';
import '../support/scene_harness.dart';

void main() {
  test("selection.sort(…) returns a new selection, sorting each group's data, "
      'and then ordering the elements to match', () {
    final doc = TestDocument.parse(
      "<h1 id='one' data-value='1'></h1>"
      "<h1 id='two' data-value='0'></h1>"
      "<h1 id='three' data-value='2'></h1>",
    );
    final one = doc.querySelector('#one')!;
    final two = doc.querySelector('#two')!;
    final three = doc.querySelector('#three')!;
    final selection0 = selectAll(<D3Node>[two, three, one]).datumBy<int>(
      (node, _, _, _) => int.parse(node.getAttribute('data-value')!),
    );
    final selection1 = selection0.sort((a, b) => a - b);
    assertSelection(
      selection0,
      groups: <List<D3Node?>>[
        <D3Node?>[two, three, one],
      ],
      parents: <D3Node?>[null],
    );
    assertSelection(
      selection1,
      groups: <List<D3Node?>>[
        <D3Node?>[two, one, three],
      ],
      parents: <D3Node?>[null],
    );
    expect(two.nextSibling, one);
    expect(one.nextSibling, three);
    expect(three.nextSibling, isNull);
  });

  test('selection.sort(…) sorts each group separately', () {
    final doc = TestDocument.parse(
      "<div id='one'><h1 id='three' data-value='1'></h1>"
      "<h1 id='four' data-value='0'></h1></div>"
      "<div id='two'><h1 id='five' data-value='3'></h1>"
      "<h1 id='six' data-value='-1'></h1></div>",
    );
    final one = doc.querySelector('#one')!;
    final two = doc.querySelector('#two')!;
    final three = doc.querySelector('#three')!;
    final four = doc.querySelector('#four')!;
    final five = doc.querySelector('#five')!;
    final six = doc.querySelector('#six')!;
    final s = selectAll(<D3Node>[one, two])
        .selectAll('h1')
        .datumBy<int>(
          (node, _, _, _) => int.parse(node.getAttribute('data-value')!),
        );
    assertSelection(
      s.sort((a, b) => a - b),
      groups: <List<D3Node?>>[
        <D3Node?>[four, three],
        <D3Node?>[six, five],
      ],
      parents: <D3Node?>[one, two],
    );
    expect(four.nextSibling, three);
    expect(three.nextSibling, isNull);
    expect(six.nextSibling, five);
    expect(five.nextSibling, isNull);
  });

  test('selection.sort() uses natural ascending order', () {
    final doc = TestDocument.parse("<h1 id='one'></h1><h1 id='two'></h1>");
    final one = doc.querySelector('#one')!;
    final two = doc.querySelector('#two')!;
    final s = selectAll(<D3Node>[two, one]).datumBy<int>((_, _, i, _) => i);
    assertSelection(
      s.sort(),
      groups: <List<D3Node?>>[
        <D3Node?>[two, one],
      ],
      parents: <D3Node?>[null],
    );
    expect(one.nextSibling, isNull);
    expect(two.nextSibling, one);
  });

  test('selection.sort() puts missing elements at the end of each group', () {
    final doc = TestDocument.parse("<h1 id='one'></h1><h1 id='two'></h1>");
    final one = doc.querySelector('#one')!;
    final two = doc.querySelector('#two')!;
    selectAll(<D3Node>[two, one]).datumBy<int>((_, _, i, _) => i);
    assertSelection(
      selectAllTyped<int>(<D3Node?>[null, one, null, two]).sort(),
      groups: <List<D3Node?>>[
        <D3Node?>[two, one, null, null],
      ],
      parents: <D3Node?>[null],
    );
    expect(two.nextSibling, one);
    expect(one.nextSibling, isNull);
  });

  test(
    'selection.sort(function) puts missing elements at the end of each group',
    () {
      final doc = TestDocument.parse("<h1 id='one'></h1><h1 id='two'></h1>");
      final one = doc.querySelector('#one')!;
      final two = doc.querySelector('#two')!;
      selectAll(<D3Node>[two, one]).datumBy<int>((_, _, i, _) => i);
      assertSelection(
        selectAllTyped<int>(<D3Node?>[null, one, null, two])
            .sort((a, b) => b - a),
        groups: <List<D3Node?>>[
          <D3Node?>[one, two, null, null],
        ],
        parents: <D3Node?>[null],
      );
      expect(one.nextSibling, two);
      expect(two.nextSibling, isNull);
    },
  );

  test(
    'selection.sort(function) uses the specified data comparator function',
    () {
      final doc = TestDocument.parse("<h1 id='one'></h1><h1 id='two'></h1>");
      final one = doc.querySelector('#one')!;
      final two = doc.querySelector('#two')!;
      final s = selectAll(<D3Node>[two, one]).datumBy<int>((_, _, i, _) => i);
      assertSelection(
        s.sort((a, b) => b - a),
        groups: <List<D3Node?>>[
          <D3Node?>[one, two],
        ],
        parents: <D3Node?>[null],
      );
      expect(one.nextSibling, two);
      expect(two.nextSibling, isNull);
    },
  );

  test(
    'selection.sort(function) returns a new selection, and does not modify the '
    'groups array in-place',
    () {
      final doc = TestDocument.parse("<h1 id='one'></h1><h1 id='two'></h1>");
      final one = doc.querySelector('#one')!;
      final two = doc.querySelector('#two')!;
      final selection0 = selectAll(<D3Node>[one, two])
          .datumBy<int>((_, _, i, _) => i);
      final selection1 = selection0.sort((a, b) => b - a);
      final selection2 = selection1.sort();
      assertSelection(
        selection0,
        groups: <List<D3Node?>>[
          <D3Node?>[one, two],
        ],
        parents: <D3Node?>[null],
      );
      assertSelection(
        selection1,
        groups: <List<D3Node?>>[
          <D3Node?>[two, one],
        ],
        parents: <D3Node?>[null],
      );
      assertSelection(
        selection2,
        groups: <List<D3Node?>>[
          <D3Node?>[one, two],
        ],
        parents: <D3Node?>[null],
      );
    },
  );
}
