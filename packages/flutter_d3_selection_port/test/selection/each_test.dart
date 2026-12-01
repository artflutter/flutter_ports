// Ported from d3-selection v3.0.0 test/selection/each-test.js (ISC, Mike Bostock).

import 'package:flutter_d3_selection_port/d3_selection.dart';
import 'package:test/test.dart';

import '../support/scene_harness.dart';

void main() {
  test(
    'selection.each(function) calls the specified function for each selected '
    'element in order',
    () {
      final doc = TestDocument.parse("<h1 id='one'></h1><h1 id='two'></h1>");
      final result = <(D3Node, String, int, List<D3Node?>)>[];
      final one = doc.querySelector('#one')!;
      final two = doc.querySelector('#two')!;
      final s = selectAll(<D3Node>[one, two])
          .datumBy<String>((_, _, i, _) => 'node-$i');
      expect(
        s.each((node, d, i, nodes) => result.add((node, d, i, nodes))),
        same(s),
      );
      expectCallbackRecords(result, <(D3Node?, String, int, List<D3Node?>)>[
        (one, 'node-0', 0, <D3Node?>[one, two]),
        (two, 'node-1', 1, <D3Node?>[one, two]),
      ]);
    },
  );

  test('selection.each(function) skips missing elements', () {
    final doc = TestDocument.parse("<h1 id='one'></h1><h1 id='two'></h1>");
    final result = <(D3Node, String, int, List<D3Node?>)>[];
    final one = doc.querySelector('#one')!;
    final two = doc.querySelector('#two')!;
    final s = selectAll(<D3Node?>[null, one, null, two])
        .datumBy<String>((_, _, i, _) => 'node-$i');
    expect(
      s.each((node, d, i, nodes) => result.add((node, d, i, nodes))),
      same(s),
    );
    expectCallbackRecords(result, <(D3Node?, String, int, List<D3Node?>)>[
      (one, 'node-1', 1, <D3Node?>[null, one, null, two]),
      (two, 'node-3', 3, <D3Node?>[null, one, null, two]),
    ]);
  });
}
