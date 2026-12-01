// Ported from d3-selection v3.0.0 test/selection/nodes-test.js (ISC, Mike Bostock).

import 'package:flutter_d3_selection_port/d3_selection.dart';
import 'package:test/test.dart';

import '../support/scene_harness.dart';

void main() {
  test('selection.nodes() returns an array containing all selected nodes', () {
    final doc = TestDocument.parse("<h1 id='one'></h1><h1 id='two'></h1>");
    final one = doc.querySelector('#one')!;
    final two = doc.querySelector('#two')!;
    expect(selectAll(<D3Node>[one, two]).nodes(), <D3Node>[one, two]);
  });

  test(
    'selection.nodes() merges nodes from all groups into a single array',
    () {
      final doc = TestDocument.parse("<h1 id='one'></h1><h1 id='two'></h1>");
      final one = doc.querySelector('#one')!;
      final two = doc.querySelector('#two')!;
      expect(
        selectAll(<D3Node>[one, two])
            .selectAllBy((node, _, _, _) => <D3Node>[node])
            .nodes(),
        <D3Node>[one, two],
      );
    },
  );

  test('selection.nodes() skips missing elements', () {
    final doc = TestDocument.parse("<h1 id='one'></h1><h1 id='two'></h1>");
    final one = doc.querySelector('#one')!;
    final two = doc.querySelector('#two')!;
    expect(selectAll(<D3Node?>[null, one, null, two]).nodes(), <D3Node>[
      one,
      two,
    ]);
  });
}
