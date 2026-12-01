// Ported from d3-selection v3.0.0 test/selection/remove-test.js (ISC, Mike Bostock).

import 'package:flutter_d3_selection_port/d3_selection.dart';
import 'package:test/test.dart';

import '../support/scene_harness.dart';

void main() {
  test('selection.remove() removes selected elements from their parent', () {
    final doc = TestDocument.parse("<h1 id='one'></h1><h1 id='two'></h1>");
    final one = doc.querySelector('#one')!;
    final two = doc.querySelector('#two')!;
    final s = selectAll(<D3Node>[two, one]);
    expect(s.remove(), same(s));
    expect(one.parent, isNull);
    expect(two.parent, isNull);
  });

  test('selection.remove() skips elements that have already been detached', () {
    final doc = TestDocument.parse("<h1 id='one'></h1><h1 id='two'></h1>");
    final one = doc.querySelector('#one')!;
    final two = doc.querySelector('#two')!;
    final s = selectAll(<D3Node>[two, one]);
    one.parent!.removeChild(one);
    expect(s.remove(), same(s));
    expect(one.parent, isNull);
    expect(two.parent, isNull);
  });

  test('selection.remove() skips missing elements', () {
    final doc = TestDocument.parse("<h1 id='one'></h1><h1 id='two'></h1>");
    final one = doc.querySelector('#one')!;
    final two = doc.querySelector('#two')!;
    final s = selectAll(<D3Node?>[null, one]);
    expect(s.remove(), same(s));
    expect(one.parent, isNull);
    expect(two.parent, doc.body);
  });

  test('selectChildren().remove() removes all children', () {
    final doc = TestDocument.parse(
      '<div><span>0</span><span>1</span><span>2</span><span>3</span>'
      '<span>4</span><span>5</span><span>6</span><span>7</span>'
      '<span>8</span><span>9</span></div>',
    );
    final p = doc.querySelector('div')!;
    final s = select(p).selectChildren();
    expect(s.size(), 10);
    expect(s.remove(), same(s));
    expect(select(p).selectChildren().size(), 0);
  });
}
