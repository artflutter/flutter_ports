// Ported from d3-selection v3.0.0 test/selection/attr-test.js (ISC, Mike Bostock).
// ignore_for_file: missing_whitespace_between_adjacent_strings

import 'package:flutter_d3_selection_port/d3_selection.dart';
import 'package:test/test.dart';

import '../support/scene_harness.dart';

void main() {
  test('selection.attr(name) returns the value of the attribute with the '
      'specified name on the first selected element', () {
    final doc = TestDocument.parse(
      "<h1 class='c1 c2'>hello</h1><h1 class='c3'></h1>",
    );
    expect(select(doc.document).select('h1').getAttr('class'), 'c1 c2');
    expect(
      selectAll(<D3Node?>[null, doc.document]).select('h1').getAttr('class'),
      'c1 c2',
    );
  });

  test(
    'selection.attr(name) coerces the specified name to a string',
    () {},
    skip: 'diverges: adapt-selection-native-scene',
  );

  test('selection.attr(name) observes the namespace prefix, if any', () {
    final node = D3Node('div')
      ..setAttribute('foo', 'bar')
      ..setAttributeNS('http://www.w3.org/2000/svg', 'foo', 'svg:bar');
    final s = select(node);
    expect(s.getAttr('foo'), 'bar');
    expect(s.getAttr('svg:foo'), 'svg:bar');
  });

  test('selection.attr(name) observes a custom namespace prefix, if any', () {
    final node = D3Node('div')
      ..setAttributeNS('https://d3js.org/2016/namespace', 'pie', 'tasty');
    final s = select(node);
    try {
      namespaces['d3js'] = 'https://d3js.org/2016/namespace';
      expect(s.getAttr('d3js:pie'), 'tasty');
    } finally {
      namespaces.remove('d3js');
    }
  });

  test('selection.attr(name, value) observes the namespace prefix, if any', () {
    final node = D3Node('div');
    final s = select(node)
      ..attr('foo', 'bar')
      ..attr('svg:foo', 'svg:bar');
    expect(node.getAttribute('foo'), 'bar');
    expect(node.getAttributeNS('http://www.w3.org/2000/svg', 'foo'), 'svg:bar');
    s
      ..attrBy('foo', (_, _, _, _) => 'bar2')
      ..attrBy('svg:foo', (_, _, _, _) => 'svg:bar2');
    expect(node.getAttribute('foo'), 'bar2');
    expect(
      node.getAttributeNS('http://www.w3.org/2000/svg', 'foo'),
      'svg:bar2',
    );
  });

  test('selection.attr(name, null) observes the namespace prefix, if any', () {
    final node = D3Node('div')
      ..setAttribute('foo', 'bar')
      ..setAttributeNS('http://www.w3.org/2000/svg', 'foo', 'svg:bar');
    final s = select(node)
      ..attr('foo', null)
      ..attr('svg:foo', null);
    expect(node.getAttribute('foo'), isNull);
    expect(node.getAttributeNS('http://www.w3.org/2000/svg', 'foo'), isNull);

    node
      ..setAttribute('foo', 'bar')
      ..setAttributeNS('http://www.w3.org/2000/svg', 'foo', 'svg:bar');
    s
      ..attrBy('foo', (_, _, _, _) => null)
      ..attrBy('svg:foo', (_, _, _, _) => null);
    expect(node.getAttribute('foo'), isNull);
    expect(node.getAttributeNS('http://www.w3.org/2000/svg', 'foo'), isNull);
  });

  test('selection.attr(name, value) sets the value of the attribute with the '
      'specified name on the selected elements', () {
    final doc = TestDocument.parse(
      "<h1 id='one' class='c1 c2'>hello</h1><h1 id='two' class='c3'></h1>",
    );
    final one = doc.querySelector('#one')!;
    final two = doc.querySelector('#two')!;
    final s = selectAll(<D3Node>[one, two]);
    expect(s.attr('foo', 'bar'), same(s));
    expect(one.getAttribute('foo'), 'bar');
    expect(two.getAttribute('foo'), 'bar');
  });

  test(
    'selection.attr(name, null) removes the attribute with the specified name '
    'on the selected elements',
    () {
      final doc = TestDocument.parse(
        "<h1 id='one' foo='bar' class='c1 c2'>hello</h1>"
        "<h1 id='two' foo='bar' class='c3'></h1>",
      );
      final one = doc.querySelector('#one')!;
      final two = doc.querySelector('#two')!;
      final s = selectAll(<D3Node>[one, two]);
      expect(s.attr('foo', null), same(s));
      expect(one.hasAttribute('foo'), isFalse);
      expect(two.hasAttribute('foo'), isFalse);
    },
  );

  test(
    'selection.attr(name, function) sets the value of the attribute with the '
    'specified name on the selected elements',
    () {
      final doc = TestDocument.parse(
        "<h1 id='one' class='c1 c2'>hello</h1><h1 id='two' class='c3'></h1>",
      );
      final one = doc.querySelector('#one')!;
      final two = doc.querySelector('#two')!;
      final s = selectAll(<D3Node>[one, two]);
      expect(
        s.attrBy('foo', (_, _, i, _) => i != 0 ? 'bar-$i' : null),
        same(s),
      );
      expect(one.hasAttribute('foo'), isFalse);
      expect(two.getAttribute('foo'), 'bar-1');
    },
  );

  test(
    'selection.attr(name, function) passes the value function data, index and '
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
          .attrBy('foo', (node, d, i, nodes) {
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
