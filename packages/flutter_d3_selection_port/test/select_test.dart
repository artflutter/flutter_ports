// Ported from d3-selection v3.0.0 test/select-test.js (ISC, Mike Bostock).

import 'package:flutter_d3_selection_port/d3_selection.dart';
import 'package:test/test.dart';

import 'asserts.dart';
import 'support/scene_harness.dart';

void main() {
  test('select(…) returns an instanceof selection', () {
    final doc = TestDocument.parse('<h1>hello</h1>');
    expect(select(doc.document), isA<D3Selection<Null>>());
  });

  test(
    'select(string) selects the first element that matches the selector string',
    () {
      final doc = TestDocument.parse(
        "<h1 id='one'>foo</h1><h1 id='two'>bar</h1>",
      );
      assertSelection(
        selectFrom(doc.documentElement, 'h1'),
        groups: <List<D3Node?>>[
          <D3Node?>[doc.querySelector('h1')],
        ],
        parents: <D3Node?>[doc.documentElement],
      );
    },
  );

  test('select(element) selects the given element', () {
    final doc = TestDocument.parse('<h1>hello</h1>');
    assertSelection(
      select(doc.body),
      groups: <List<D3Node?>>[
        <D3Node?>[doc.body],
      ],
    );
    assertSelection(
      select(doc.documentElement),
      groups: <List<D3Node?>>[
        <D3Node?>[doc.documentElement],
      ],
    );
  });

  test(
    'select(window) selects the given window',
    () {},
    skip: 'diverges: adapt-selection-native-scene',
  );

  test('select(document) selects the given document', () {
    final doc = TestDocument.parse('<h1>hello</h1>');
    assertSelection(
      select(doc.document),
      groups: <List<D3Node?>>[
        <D3Node?>[doc.document],
      ],
    );
  });

  test('select(null) selects null', () {
    assertSelection(
      select(null),
      groups: <List<D3Node?>>[
        <D3Node?>[null],
      ],
    );
  });

  test(
    'select(object) selects an arbitrary object',
    () {},
    skip: 'diverges: adapt-selection-native-scene',
  );
}
