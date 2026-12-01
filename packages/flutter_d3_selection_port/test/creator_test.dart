// Ported from d3-selection v3.0.0 test/creator-test.js (ISC, Mike Bostock).

import 'package:flutter_d3_selection_port/d3_selection.dart';
import 'package:test/test.dart';

import 'support/scene_harness.dart';

({String namespace, String name}) _type(D3Node element) =>
    (namespace: element.namespaceUri, name: element.tagName);

void main() {
  test(
    'creator(name).call(element) returns a new element with the given name',
    () {
      final doc = TestDocument.parse("<body class='foo'>");
      expect(_type(creator('h1')(doc.body)), (
        namespace: 'http://www.w3.org/1999/xhtml',
        name: 'H1',
      ));
      expect(_type(creator('xhtml:h1')(doc.body)), (
        namespace: 'http://www.w3.org/1999/xhtml',
        name: 'H1',
      ));
      expect(_type(creator('svg')(doc.body)), (
        namespace: 'http://www.w3.org/2000/svg',
        name: 'svg',
      ));
      expect(_type(creator('g')(doc.body)), (
        namespace: 'http://www.w3.org/1999/xhtml',
        name: 'G',
      ));
    },
  );

  test('creator(name).call(element) can inherit the namespace from the given '
      'element', () {
    final doc = TestDocument.parse("<body class='foo'><svg></svg>");
    final svg = doc.querySelector('svg')!;
    expect(_type(creator('g')(doc.body)), (
      namespace: 'http://www.w3.org/1999/xhtml',
      name: 'G',
    ));
    expect(_type(creator('g')(svg)), (
      namespace: 'http://www.w3.org/2000/svg',
      name: 'g',
    ));
  });
}
