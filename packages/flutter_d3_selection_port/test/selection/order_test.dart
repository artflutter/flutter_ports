// Ported from d3-selection v3.0.0 test/selection/order-test.js (ISC, Mike Bostock).

import 'package:flutter_d3_selection_port/d3_selection.dart';
import 'package:test/test.dart';

import '../support/scene_harness.dart';

void main() {
  test(
    'selection.order() moves selected elements so that they are before their '
    'next sibling',
    () {
      final doc = TestDocument.parse("<h1 id='one'></h1><h1 id='two'></h1>");
      final one = doc.querySelector('#one')!;
      final two = doc.querySelector('#two')!;
      final s = selectAll(<D3Node>[two, one]);
      expect(s.order(), same(s));
      expect(one.nextSibling, isNull);
      expect(two.nextSibling, one);
    },
  );

  test('selection.order() only orders within each group', () {
    final doc = TestDocument.parse(
      "<h1><span id='one'></span></h1><h1><span id='two'></span></h1>",
    );
    final one = doc.querySelector('#one')!;
    final two = doc.querySelector('#two')!;
    final s = select(doc.document).selectAll('h1').selectAll('span');
    expect(s.order(), same(s));
    expect(one.nextSibling, isNull);
    expect(two.nextSibling, isNull);
  });
}
