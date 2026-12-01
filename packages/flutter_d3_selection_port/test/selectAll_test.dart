// Ported from d3-selection v3.0.0 test/selectAll-test.js (ISC, Mike Bostock).
// ignore_for_file: file_names

import 'package:flutter_d3_selection_port/d3_selection.dart';
import 'package:test/test.dart';

import 'asserts.dart';
import 'support/scene_harness.dart';

void main() {
  test('selectAll(…) returns an instanceof selection', () {
    final doc = TestDocument.parse('<h1>hello</h1>');
    expect(selectAll(<D3Node>[doc.document]), isA<D3Selection<Null>>());
  });

  test('selectAll(…) accepts an iterable', () {
    final doc = TestDocument.parse('<h1>hello</h1>');
    expect(selectAll(<D3Node>{doc.document}).nodes(), <D3Node>[doc.document]);
  });

  test(
    'selectAll(string) selects all elements that match the selector string, in '
    'order',
    () {
      final doc = TestDocument.parse(
        "<h1 id='one'>foo</h1><h1 id='two'>bar</h1>",
      );
      assertSelection(
        selectAllFrom(doc.documentElement, 'h1'),
        groups: <List<D3Node?>>[doc.querySelectorAll('h1')],
        parents: <D3Node?>[doc.documentElement],
      );
    },
  );

  test('selectAll(nodeList) selects a NodeList of elements', () {
    final doc = TestDocument.parse('<h1>hello</h1><h2>world</h2>');
    assertSelection(
      selectAll(doc.querySelectorAll('h1,h2')),
      groups: <List<D3Node?>>[doc.querySelectorAll('h1,h2')],
    );
  });

  test('selectAll(array) selects an array of elements', () {
    final doc = TestDocument.parse('<h1>hello</h1><h2>world</h2>');
    final h1 = doc.querySelector('h1')!;
    final h2 = doc.querySelector('h2')!;
    assertSelection(
      selectAll(<D3Node>[h1, h2]),
      groups: <List<D3Node?>>[
        <D3Node?>[h1, h2],
      ],
    );
  });

  test('selectAll(array) can select an empty array', () {
    assertSelection(
      selectAll(<D3Node>[]),
      groups: <List<D3Node?>>[<D3Node?>[]],
    );
  });

  test('selectAll(null) selects an empty array', () {
    assertSelection(selectAll(), groups: <List<D3Node?>>[<D3Node?>[]]);
  });

  test('selectAll(null) selects a new empty array each time', () {
    final one = selectAll().groups[0];
    final two = selectAll().groups[0];
    expect(identical(one, two), isFalse);
    one.add(D3Node('div'));
    expect(selectAll().groups[0], isEmpty);
  });

  test('selectAll(array) can select an array that contains null', () {
    final doc = TestDocument.parse('<h1>hello</h1><h2>world</h2>');
    final h1 = doc.querySelector('h1')!;
    assertSelection(
      selectAll(<D3Node?>[null, h1, null]),
      groups: <List<D3Node?>>[
        <D3Node?>[null, h1, null],
      ],
    );
  });

  test(
    'selectAll(array) can select an array that contains arbitrary objects',
    () {},
    skip: 'diverges: adapt-selection-native-scene',
  );
}
