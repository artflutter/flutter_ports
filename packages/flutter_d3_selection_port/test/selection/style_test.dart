// Ported from d3-selection v3.0.0 test/selection/style-test.js (ISC, Mike Bostock).
// ignore_for_file: missing_whitespace_between_adjacent_strings

import 'package:flutter_d3_selection_port/d3_selection.dart';
import 'package:test/test.dart';

import '../support/scene_harness.dart';

void main() {
  test(
    'style(node, name) returns the inline value of the style property with the '
    'specified name on the first selected element, if present',
    () {
      final node = D3Node('div')..setStyle('color', 'red');
      expect(style(node, 'color'), 'red');
    },
  );

  test(
    'style(node, name) returns the computed value of the style property with '
    'the specified name on the first selected element, if there is no inline '
    'style',
    () {},
    skip: 'diverges: adapt-selection-native-scene',
  );

  test(
    'selection.style(name) returns the inline value of the style property with '
    'the specified name on the first selected element, if present',
    () {
      final node = D3Node('div')..setStyle('color', 'red');
      expect(select(node).getStyle('color'), 'red');
      expect(selectAll(<D3Node?>[null, node]).getStyle('color'), 'red');
    },
  );

  test(
    'selection.style(name) returns the computed value of the style property '
    'with the specified name on the first selected element, if there is no '
    'inline style',
    () {},
    skip: 'diverges: adapt-selection-native-scene',
  );

  test('selection.style(name, value) sets the value of the style property with '
      'the specified name on the selected elements', () {
    final doc = TestDocument.parse(
      "<h1 id='one' class='c1 c2'>hello</h1><h1 id='two' class='c3'></h1>",
    );
    final one = doc.querySelector('#one')!;
    final two = doc.querySelector('#two')!;
    final s = selectAll(<D3Node>[one, two]);
    expect(s.style('color', 'red'), same(s));
    expect(one.getStyle('color'), 'red');
    expect(one.getStylePriority('color'), '');
    expect(two.getStyle('color'), 'red');
    expect(two.getStylePriority('color'), '');
  });

  test(
    'selection.style(name, value, priority) sets the value and priority of the '
    'style property with the specified name on the selected elements',
    () {
      final doc = TestDocument.parse(
        "<h1 id='one' class='c1 c2'>hello</h1><h1 id='two' class='c3'></h1>",
      );
      final one = doc.querySelector('#one')!;
      final two = doc.querySelector('#two')!;
      final s = selectAll(<D3Node>[one, two]);
      expect(s.style('color', 'red', priority: 'important'), same(s));
      expect(one.getStyle('color'), 'red');
      expect(one.getStylePriority('color'), 'important');
      expect(two.getStyle('color'), 'red');
      expect(two.getStylePriority('color'), 'important');
    },
  );

  test(
    'selection.style(name, null) removes the attribute with the specified name '
    'on the selected elements',
    () {
      final doc = TestDocument.parse(
        "<h1 id='one' style='color:red;' class='c1 c2'>hello</h1>"
        "<h1 id='two' style='color:red;' class='c3'></h1>",
      );
      final one = doc.querySelector('#one')!;
      final two = doc.querySelector('#two')!;
      final s = selectAll(<D3Node>[one, two]);
      expect(s.style('color', null), same(s));
      expect(one.getStyle('color'), '');
      expect(one.getStylePriority('color'), '');
      expect(two.getStyle('color'), '');
      expect(two.getStylePriority('color'), '');
    },
  );

  test(
    'selection.style(name, function) sets the value of the style property with '
    'the specified name on the selected elements',
    () {
      final doc = TestDocument.parse(
        "<h1 id='one' class='c1 c2'>hello</h1><h1 id='two' class='c3'></h1>",
      );
      final one = doc.querySelector('#one')!;
      final two = doc.querySelector('#two')!;
      final s = selectAll(<D3Node>[one, two]);
      expect(
        s.styleBy('color', (_, _, i, _) => i != 0 ? 'red' : null),
        same(s),
      );
      expect(one.getStyle('color'), '');
      expect(one.getStylePriority('color'), '');
      expect(two.getStyle('color'), 'red');
      expect(two.getStylePriority('color'), '');
    },
  );

  test(
    'selection.style(name, function, priority) sets the value and priority of '
    'the style property with the specified name on the selected elements',
    () {
      final doc = TestDocument.parse(
        "<h1 id='one' class='c1 c2'>hello</h1><h1 id='two' class='c3'></h1>",
      );
      final one = doc.querySelector('#one')!;
      final two = doc.querySelector('#two')!;
      final s = selectAll(<D3Node>[one, two]);
      expect(
        s.styleBy(
          'color',
          (_, _, i, _) => i != 0 ? 'red' : null,
          priority: 'important',
        ),
        same(s),
      );
      expect(one.getStyle('color'), '');
      expect(one.getStylePriority('color'), '');
      expect(two.getStyle('color'), 'red');
      expect(two.getStylePriority('color'), 'important');
    },
  );

  test(
    'selection.style(name, function) passes the value function data, index and '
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
          .styleBy('color', (node, d, i, nodes) {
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
