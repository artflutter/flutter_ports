// Ported from d3-selection v3.0.0 test/selection/exit-test.js (ISC, Mike Bostock).

import 'package:flutter_d3_selection_port/d3_selection.dart';
import 'package:test/test.dart';

import '../asserts.dart';
import '../support/scene_harness.dart';

void main() {
  test('selection.exit() returns an empty selection before a data-join', () {
    final doc = TestDocument.parse('<h1>hello</h1>');
    final s = select(doc.body);
    assertSelection(
      s.exit(),
      groups: <List<D3Node?>>[
        <D3Node?>[null],
      ],
    );
  });

  test("selection.exit() shares the update selection's parents", () {
    final doc = TestDocument.parse('<h1>hello</h1>');
    final s = select(doc.body);
    expect(identical(s.exit().parents, s.parents), isTrue);
  });

  test('selection.exit() returns the same selection each time', () {
    final doc = TestDocument.parse('<h1>hello</h1>');
    final s = select(doc.body);
    expect(s.exit().groups, equals(s.exit().groups));
    expect(s.exit().parents, equals(s.exit().parents));
  });

  test('selection.exit() contains unbound elements after a data-join', () {
    final doc = TestDocument.parse("<div id='one'></div><div id='two'></div>");
    final s = select(doc.body).selectAll('div').data<String>(<String>['foo']);
    assertSelection(
      s.exit(),
      groups: <List<D3Node?>>[
        <D3Node?>[null, doc.body.querySelector('#two')],
      ],
      parents: <D3Node?>[doc.body],
    );
  });

  test('selection.exit() uses the order of the originating selection', () {
    final doc = TestDocument.parse(
      "<div id='one'></div><div id='two'></div><div id='three'></div>",
    );
    final s = select(doc.body)
        .selectAll('div')
        .data<String>(
          <String>['three', 'one'],
          key: (d, _) => d,
          nodeKey: (node, _, _, _) => node.id ?? '',
        );
    assertSelection(
      s.exit(),
      groups: <List<D3Node?>>[
        <D3Node?>[null, doc.body.querySelector('#two'), null],
      ],
      parents: <D3Node?>[doc.body],
    );
  });
}
