// Ported from d3-selection v3.0.0 test/selection/classed-test.js (ISC, Mike Bostock).
// ignore_for_file: missing_whitespace_between_adjacent_strings

import 'package:flutter_d3_selection_port/d3_selection.dart';
import 'package:test/test.dart';

import '../support/scene_harness.dart';

void main() {
  test(
    'selection.classed(classes) returns true if and only if the first element '
    'has the specified classes',
    () {
      final doc = TestDocument.parse(
        "<h1 class='c1 c2'>hello</h1><h1 class='c3'></h1>",
      );
      expect(select(doc.document).select('h1').getClassed(''), isTrue);
      expect(select(doc.document).select('h1').getClassed('c1'), isTrue);
      expect(select(doc.document).select('h1').getClassed('c2'), isTrue);
      expect(select(doc.document).select('h1').getClassed('c3'), isFalse);
      expect(select(doc.document).select('h1').getClassed('c1 c2'), isTrue);
      expect(select(doc.document).select('h1').getClassed('c2 c1'), isTrue);
      expect(select(doc.document).select('h1').getClassed('c1 c3'), isFalse);
      expect(
        selectAll(<D3Node?>[null, doc.document]).select('h1').getClassed('c1'),
        isTrue,
      );
      expect(
        selectAll(<D3Node?>[null, doc.document]).select('h1').getClassed('c2'),
        isTrue,
      );
      expect(
        selectAll(<D3Node?>[null, doc.document]).select('h1').getClassed('c3'),
        isFalse,
      );
    },
  );

  test(
    'selection.classed(classes) coerces the specified classes to a string',
    () {},
    skip: 'diverges: adapt-selection-native-scene',
  );

  test(
    'selection.classed(classes) gets the class attribute if classList is not '
    'supported',
    () {
      final node = D3Node('div')..setAttribute('class', 'c1 c2');
      expect(select(node).getClassed(''), isTrue);
      expect(select(node).getClassed('c1'), isTrue);
      expect(select(node).getClassed('c2'), isTrue);
      expect(select(node).getClassed('c3'), isFalse);
      expect(select(node).getClassed('c1 c2'), isTrue);
      expect(select(node).getClassed('c2 c1'), isTrue);
      expect(select(node).getClassed('c1 c3'), isFalse);
    },
  );

  test(
    'selection.classed(classes, value) sets whether the selected elements have '
    'the specified classes',
    () {
      final doc = TestDocument.parse();
      final s = select(doc.body);
      expect(s.getClassed('c1'), isFalse);
      expect(s.getAttr('class'), isNull);
      expect(s.classed('c1', true), same(s));
      expect(s.getClassed('c1'), isTrue);
      expect(s.getAttr('class'), 'c1');
      expect(s.classed('c1 c2', true), same(s));
      expect(s.getClassed('c1'), isTrue);
      expect(s.getClassed('c2'), isTrue);
      expect(s.getClassed('c1 c2'), isTrue);
      expect(s.getAttr('class'), 'c1 c2');
      expect(s.classed('c1', false), same(s));
      expect(s.getClassed('c1'), isFalse);
      expect(s.getClassed('c2'), isTrue);
      expect(s.getClassed('c1 c2'), isFalse);
      expect(s.getAttr('class'), 'c2');
      expect(s.classed('c1 c2', false), same(s));
      expect(s.getClassed('c1'), isFalse);
      expect(s.getClassed('c2'), isFalse);
      expect(s.getAttr('class'), '');
    },
  );

  test(
    'selection.classed(classes, function) sets whether the selected elements '
    'have the specified classes',
    () {
      final doc = TestDocument.parse();
      final s = select(doc.body);
      expect(s.classedBy('c1 c2', (_, _, _, _) => true), same(s));
      expect(s.getAttr('class'), 'c1 c2');
      expect(s.classedBy('c1 c2', (_, _, _, _) => false), same(s));
      expect(s.getAttr('class'), '');
    },
  );

  test('selection.classed(classes, function) passes the value function data, '
      'index and group', () {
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
        .classedBy('c1 c2', (node, d, i, nodes) {
          results.add((node, d, i, nodes));
          return false;
        });

    expectCallbackRecords(results, <(D3Node?, String, int, List<D3Node?>)>[
      (three, 'child-0-0', 0, <D3Node?>[three, four]),
      (four, 'child-0-1', 1, <D3Node?>[three, four]),
      (five, 'child-1-0', 0, <D3Node?>[five, null]),
    ]);
  });

  test(
    'selection.classed(classes, value) sets the class attribute if classList '
    'is not supported',
    () {
      final node = D3Node('div');
      final s = select(node);
      expect(s.getClassed('c1'), isFalse);
      expect(s.getAttr('class'), isNull);
      expect(s.classed('c1', true), same(s));
      expect(s.getClassed('c1'), isTrue);
      expect(s.getAttr('class'), 'c1');
      expect(s.classed('c1 c2', true), same(s));
      expect(s.getAttr('class'), 'c1 c2');
      expect(s.classed('c1', false), same(s));
      expect(s.getAttr('class'), 'c2');
      expect(s.classed('c1 c2', false), same(s));
      expect(s.getAttr('class'), '');
    },
  );

  test(
    'selection.classed(classes, value) coerces the specified classes to a '
    'string',
    () {},
    skip: 'diverges: adapt-selection-native-scene',
  );
}
