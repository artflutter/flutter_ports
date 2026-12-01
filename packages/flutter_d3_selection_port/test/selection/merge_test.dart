// Ported from d3-selection v3.0.0 test/selection/merge-test.js (ISC, Mike Bostock).
// ignore_for_file: missing_whitespace_between_adjacent_strings

import 'package:flutter_d3_selection_port/d3_selection.dart';
import 'package:test/test.dart';

import '../asserts.dart';
import '../support/scene_harness.dart';

void main() {
  test('selection.merge(selection) returns a new selection, merging the two '
      'selections', () {
    final doc = TestDocument.parse(
      "<h1 id='one'>one</h1><h1 id='two'>two</h1>",
    );
    final one = doc.querySelector('#one')!;
    final two = doc.querySelector('#two')!;
    final selection0 = select(doc.body).selectAll('h1');
    final selection1 = selection0.selectBy(
      (node, _, i, _) => (i & 1) != 0 ? node : null,
    );
    final selection2 = selection0.selectBy(
      (node, _, i, _) => (i & 1) != 0 ? null : node,
    );
    assertSelection(
      selection1.merge(selection2),
      groups: <List<D3Node?>>[
        <D3Node?>[one, two],
      ],
      parents: <D3Node?>[doc.body],
    );
    assertSelection(
      selection1,
      groups: <List<D3Node?>>[
        <D3Node?>[null, two],
      ],
      parents: <D3Node?>[doc.body],
    );
    assertSelection(
      selection2,
      groups: <List<D3Node?>>[
        <D3Node?>[one, null],
      ],
      parents: <D3Node?>[doc.body],
    );
  });

  test('selection.merge(selection) returns a selection with the same size and '
      'parents as this selection', () {
    final doc = TestDocument.parse(
      "<div id='body0'><h1 name='one'>one</h1><h1 name='two'>two</h1></div>"
      "<div id='body1'><h1 name='one'>one</h1><h1 name='two'>two</h1>"
      "<h1 name='three'>three</h1></div>",
    );
    final body0 = doc.querySelector('#body0')!;
    final body1 = doc.querySelector('#body1')!;
    final one0 = body0.querySelector("[name='one']")!;
    final one1 = body1.querySelector("[name='one']")!;
    final two0 = body0.querySelector("[name='two']")!;
    final two1 = body1.querySelector("[name='two']")!;
    final three1 = body1.querySelector("[name='three']")!;
    assertSelection(
      select(body0).selectAll('h1').merge(select(body1).selectAll('h1')),
      groups: <List<D3Node?>>[
        <D3Node?>[one0, two0],
      ],
      parents: <D3Node?>[body0],
    );
    assertSelection(
      select(body1).selectAll('h1').merge(select(body0).selectAll('h1')),
      groups: <List<D3Node?>>[
        <D3Node?>[one1, two1, three1],
      ],
      parents: <D3Node?>[body1],
    );
  });

  test(
    'selection.merge(selection) reuses groups from this selection if the other '
    'selection has fewer groups',
    () {
      final doc = TestDocument.parse(
        '<parent><child></child><child></child></parent>'
        '<parent><child></child><child></child></parent>',
      );
      final selection0 = selectAllFrom(doc.body, 'parent').selectAll('child');
      final selection1 = selectAllFrom(
        doc.body,
        'parent:first-child',
      ).selectAll('child');
      final selection01 = selection0.merge(selection1);
      final selection10 = selection1.merge(selection0);
      assertSameSelection(selection01, selection0);
      assertSameSelection(selection10, selection1);
      expect(identical(selection01.groups[1], selection0.groups[1]), isTrue);
    },
  );

  test("selection.merge(selection) reuses this selection's parents", () {
    final doc = TestDocument.parse(
      '<parent><child></child><child></child></parent>'
      '<parent><child></child><child></child></parent>',
    );
    final selection0 = selectAllFrom(doc.body, 'parent').selectAll('child');
    final selection1 = selectAllFrom(
      doc.body,
      'parent:first-child',
    ).selectAll('child');
    final selection01 = selection0.merge(selection1);
    final selection10 = selection1.merge(selection0);
    expect(identical(selection01.parents, selection0.parents), isTrue);
    expect(identical(selection10.parents, selection1.parents), isTrue);
  });

  test(
    'selection.merge(transition) returns a new selection, merging the two '
    'selections',
    () {},
    skip: 'diverges: adapt-selection-native-scene',
  );
}
