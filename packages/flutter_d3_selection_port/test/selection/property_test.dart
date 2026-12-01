// Ported from d3-selection v3.0.0 test/selection/property-test.js (ISC, Mike Bostock).
// ignore_for_file: missing_whitespace_between_adjacent_strings

import 'package:flutter_d3_selection_port/d3_selection.dart';
import 'package:test/test.dart';

import '../support/scene_harness.dart';

void main() {
  test(
    'selection.property(name) returns the property with the specified name on '
    'the first selected element',
    () {
      final node = D3Node('div')..setProperty<int>('foo', 42);
      expect(select(node).getProperty<int>('foo'), 42);
      expect(selectAll(<D3Node?>[null, node]).getProperty<int>('foo'), 42);
    },
  );

  test(
    'selection.property(name, value) sets property with the specified name on '
    'the selected elements',
    () {
      final one = D3Node('div');
      final two = D3Node('div');
      final s = selectAll(<D3Node>[one, two]);
      expect(s.property<String>('foo', 'bar'), same(s));
      expect(one.getProperty<String>('foo'), 'bar');
      expect(two.getProperty<String>('foo'), 'bar');
    },
  );

  test('selection.property(name, null) removes the property with the specified '
      'name on the selected elements', () {
    final one = D3Node('div')..setProperty<String>('foo', 'bar');
    final two = D3Node('div')..setProperty<String>('foo', 'bar');
    final s = selectAll(<D3Node>[one, two]);
    expect(s.property<String>('foo', null), same(s));
    expect(one.hasProperty('foo'), isFalse);
    expect(two.hasProperty('foo'), isFalse);
  });

  test('selection.property(name, function) sets the value of the property with '
      'the specified name on the selected elements', () {
    final one = D3Node('div')..setProperty<String>('foo', 'bar');
    final two = D3Node('div')..setProperty<String>('foo', 'bar');
    final s = selectAll(<D3Node>[one, two]);
    expect(
      s.propertyBy<String>('foo', (_, _, i, _) => i != 0 ? 'baz' : null),
      same(s),
    );
    expect(one.hasProperty('foo'), isFalse);
    expect(two.getProperty<String>('foo'), 'baz');
  });

  test(
    'selection.property(name, function) passes the value function data, index '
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
          .propertyBy<String>('color', (node, d, i, nodes) {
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
