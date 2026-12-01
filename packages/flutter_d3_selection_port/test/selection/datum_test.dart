// Ported from d3-selection v3.0.0 test/selection/datum-test.js (ISC, Mike Bostock).
// ignore_for_file: missing_whitespace_between_adjacent_strings

import 'package:flutter_d3_selection_port/d3_selection.dart';
import 'package:test/test.dart';

import '../support/scene_harness.dart';

void main() {
  test('selection.datum() returns the datum on the first selected element', () {
    final node = D3Node('div')..setDatum<String>('hello');
    expect(selectTyped<String>(node).getDatum(), 'hello');
    expect(selectAllTyped<String>(<D3Node?>[null, node]).getDatum(), 'hello');
  });

  test('selection.datum(value) sets datum on the selected elements', () {
    final one = D3Node('div')..setDatum<String>('');
    final two = D3Node('div')..setDatum<String>('');
    final s = selectAll(<D3Node>[one, two]).datum<String>('bar');
    expect(s.nodes(), <D3Node>[one, two]);
    expect(one.datumAs<String>(), 'bar');
    expect(two.datumAs<String>(), 'bar');
  });

  test('selection.datum(null) clears the datum on the selected elements', () {
    final one = D3Node('div')..setDatum<String>('bar');
    final two = D3Node('div')..setDatum<String>('bar');
    selectAll(<D3Node>[one, two]).clearDatum();
    expect(one.hasDatum, isFalse);
    expect(two.hasDatum, isFalse);
  });

  test('selection.datum(function) sets the value of the datum on the selected '
      'elements', () {
    final one = D3Node('div')..setDatum<String>('bar');
    final two = D3Node('div')..setDatum<String>('bar');
    selectAllTyped<String>(<D3Node>[one, two])
        .datumBy<String?>((_, _, i, _) => i != 0 ? 'baz' : null);
    expect(one.hasDatum, isFalse);
    expect(two.datumAs<String>(), 'baz');
  });

  test(
    'selection.datum(function) passes the value function data, index and group',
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
          .datumBy<Null>((node, d, i, nodes) {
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
