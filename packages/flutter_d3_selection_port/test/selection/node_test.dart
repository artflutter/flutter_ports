// Ported from d3-selection v3.0.0 test/selection/node-test.js (ISC, Mike Bostock).

import 'package:flutter_d3_selection_port/d3_selection.dart';
import 'package:test/test.dart';

import '../support/scene_harness.dart';

void main() {
  test('selection.node() returns the first element in a selection', () {
    final doc = TestDocument.parse("<h1 id='one'></h1><h1 id='two'></h1>");
    final one = doc.querySelector('#one')!;
    final two = doc.querySelector('#two')!;
    expect(selectAll(<D3Node>[one, two]).node(), one);
  });

  test('selection.node() skips missing elements', () {
    final doc = TestDocument.parse("<h1 id='one'></h1><h1 id='two'></h1>");
    final one = doc.querySelector('#one')!;
    final two = doc.querySelector('#two')!;
    expect(selectAll(<D3Node?>[null, one, null, two]).node(), one);
  });

  test('selection.node() skips empty groups', () {
    final doc = TestDocument.parse("<h1 id='one'></h1><h1 id='two'></h1>");
    final one = doc.querySelector('#one')!;
    final two = doc.querySelector('#two')!;
    expect(
      selectAll(<D3Node>[one, two])
          .selectAllBy((node, _, i, _) => i != 0 ? <D3Node>[node] : <D3Node>[])
          .node(),
      two,
    );
  });

  test('selection.node() returns null for an empty selection', () {
    expect(select(null).node(), isNull);
    expect(selectAll(<D3Node>[]).node(), isNull);
    expect(selectAll(<D3Node?>[null, null]).node(), isNull);
  });
}
