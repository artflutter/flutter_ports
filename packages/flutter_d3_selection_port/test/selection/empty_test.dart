// Ported from d3-selection v3.0.0 test/selection/empty-test.js (ISC, Mike Bostock).

import 'package:flutter_d3_selection_port/d3_selection.dart';
import 'package:test/test.dart';

import '../support/scene_harness.dart';

void main() {
  test('selection.empty() return false if the selection is not empty', () {
    final doc = TestDocument.parse("<h1 id='one'></h1><h1 id='two'></h1>");
    expect(select(doc.document).empty(), isFalse);
  });

  test('selection.empty() return true if the selection is empty', () {
    expect(select(null).empty(), isTrue);
    expect(selectAll(<D3Node>[]).empty(), isTrue);
    expect(selectAll(<D3Node?>[null]).empty(), isTrue);
  });
}
