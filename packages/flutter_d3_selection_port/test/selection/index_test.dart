// Ported from d3-selection v3.0.0 test/selection/index-test.js (ISC, Mike Bostock).

import 'package:flutter_d3_selection_port/d3_selection.dart';
import 'package:test/test.dart';

import '../support/scene_harness.dart';

extension _CheckedExt<D> on D3Selection<D> {
  bool get checked => getProperty<bool>('checked') ?? false;
  D3Selection<D> setChecked(bool value) => property<bool>('checked', value);
}

void main() {
  test('selection() returns a selection of the document element', () {
    final doc = TestDocument.parse();
    expect(selection(doc.documentElement).node(), doc.documentElement);
  });

  test('selection.prototype can be extended', () {
    final doc = TestDocument.parse("<input type='checkbox'>");
    final s = select(doc.querySelector('[type=checkbox]'));
    expect(s.checked, isFalse);
    expect(s.setChecked(true), same(s));
    expect(s.checked, isTrue);
  });

  test('selection() returns an instanceof selection', () {
    expect(selection(), isA<D3Selection<Null>>());
  });
}
