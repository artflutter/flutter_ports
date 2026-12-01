// Ported from d3-selection v3.0.0 test/selection/text-test.js (ISC, Mike Bostock).
// ignore_for_file: missing_whitespace_between_adjacent_strings

import 'package:flutter_d3_selection_port/d3_selection.dart';
import 'package:test/test.dart';

import '../support/scene_harness.dart';

void main() {
  test(
    'selection.text() returns the text content on the first selected element',
    () {
      final node = D3Node('div', textContent: 'hello');
      expect(select(node).getText(), 'hello');
      expect(selectAll(<D3Node?>[null, node]).getText(), 'hello');
    },
  );

  test('selection.text(value) sets text content on the selected elements', () {
    final one = D3Node('div');
    final two = D3Node('div');
    final s = selectAll(<D3Node>[one, two]);
    expect(s.text('bar'), same(s));
    expect(one.textContent, 'bar');
    expect(two.textContent, 'bar');
  });

  test(
    'selection.text(null) clears the text content on the selected elements',
    () {
      final one = D3Node('div', textContent: 'bar');
      final two = D3Node('div', textContent: 'bar');
      final s = selectAll(<D3Node>[one, two]);
      expect(s.text(null), same(s));
      expect(one.textContent, '');
      expect(two.textContent, '');
    },
  );

  test('selection.text(function) sets the value of the text content on the '
      'selected elements', () {
    final one = D3Node('div', textContent: 'bar');
    final two = D3Node('div', textContent: 'bar');
    final s = selectAll(<D3Node>[one, two]);
    expect(s.textBy((_, _, i, _) => i != 0 ? 'baz' : null), same(s));
    expect(one.textContent, '');
    expect(two.textContent, 'baz');
  });

  test(
    'selection.text(function) passes the value function data, index and group',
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
          .textBy((node, d, i, nodes) {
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
