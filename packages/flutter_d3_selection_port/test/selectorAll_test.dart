// Ported from d3-selection v3.0.0 test/selectorAll-test.js (ISC, Mike Bostock).
// ignore_for_file: file_names

import 'package:flutter_d3_selection_port/d3_selection.dart';
import 'package:test/test.dart';

import 'support/scene_harness.dart';

void main() {
  test(
    'selectorAll(selector).call(element) returns all elements that match the '
    'selector',
    () {
      final doc = TestDocument.parse("<body class='foo'><div class='foo'>");
      final body = doc.body;
      final div = doc.querySelector('div')!;
      expect(selectorAll('body')(doc.documentElement), <D3Node>[body]);
      expect(selectorAll('.foo')(doc.documentElement), <D3Node>[body, div]);
      expect(selectorAll('div.foo')(doc.documentElement), <D3Node>[div]);
      expect(selectorAll('div')(doc.documentElement), <D3Node>[div]);
      expect(selectorAll('div,body')(doc.documentElement), <D3Node>[body, div]);
      expect(selectorAll('h1')(doc.documentElement), isEmpty);
      expect(selectorAll('body.bar')(doc.documentElement), isEmpty);
    },
  );

  test('selectorAll(null).call(element) always returns the empty array', () {
    final doc = TestDocument.parse(
      "<body class='foo'><undefined></undefined><null></null>",
    );
    expect(selectorAll(null)(doc.documentElement), isEmpty);
  });

  test(
    'selectorAll(null).call(element) returns a new empty array each time',
    () {
      final root = D3Node('div');
      final one = selectorAll(null)(root);
      final two = selectorAll(null)(root);
      expect(identical(one, two), isFalse);
      one.add(D3Node('span'));
      expect(selectorAll(null)(root), isEmpty);
    },
  );
}
