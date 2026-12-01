// Ported from d3-selection v3.0.0 test/create-test.js (ISC, Mike Bostock).

import 'package:flutter_d3_selection_port/d3_selection.dart';
import 'package:test/test.dart';

void main() {
  test('create(name) returns a new HTML element with the given name', () {
    final h1 = create('h1');
    expect(h1.groups[0][0]!.namespaceUri, 'http://www.w3.org/1999/xhtml');
    expect(h1.groups[0][0]!.tagName, 'H1');
    expect(h1.parents, <D3Node?>[null]);
  });

  test('create(name) returns a new SVG element with the given name', () {
    final svg = create('svg');
    expect(svg.groups[0][0]!.namespaceUri, 'http://www.w3.org/2000/svg');
    expect(svg.groups[0][0]!.tagName, 'svg');
    expect(svg.parents, <D3Node?>[null]);
  });
}
