// Ported from d3-selection v3.0.0 test/selection/size-test.js (ISC, Mike Bostock).

import 'package:flutter_d3_selection_port/d3_selection.dart';
import 'package:test/test.dart';

import '../support/scene_harness.dart';

void main() {
  test('selection.size() returns the number of selected elements', () {
    final doc = TestDocument.parse("<h1 id='one'></h1><h1 id='two'></h1>");
    final one = doc.querySelector('#one')!;
    final two = doc.querySelector('#two')!;
    expect(selectAll(<D3Node>[]).size(), 0);
    expect(selectAll(<D3Node>[one]).size(), 1);
    expect(selectAll(<D3Node>[one, two]).size(), 2);
  });

  test('selection.size() skips missing elements', () {
    final doc = TestDocument.parse("<h1 id='one'></h1><h1 id='two'></h1>");
    final one = doc.querySelector('#one')!;
    final two = doc.querySelector('#two')!;
    expect(selectAll(<D3Node?>[null, one, null, two]).size(), 2);
  });
}
