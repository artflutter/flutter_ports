// Ported from d3-selection v3.0.0 test/selection/selectChildren-test.js (ISC, Mike Bostock).
// ignore_for_file: file_names, missing_whitespace_between_adjacent_strings

import 'package:flutter_d3_selection_port/d3_selection.dart';
import 'package:test/test.dart';

import '../asserts.dart';
import '../support/scene_harness.dart';

void main() {
  test('select.selectChild(…) selects the first (matching) child', () {
    final doc = TestDocument.parse(
      '<h1><span>hello</span>, <span>world<span>!</span></span></h1>',
    );
    final s = select(doc.document).select('h1');
    expect(s.selectChildBy((_, _, _) => true), isA<D3Selection<Null>>());
    assertSameSelection(s.selectChildBy((_, _, _) => true), s.select('*'));
    expect(s.selectChild(), isA<D3Selection<Null>>());
    expect(s.selectChild('*'), isA<D3Selection<Null>>());
    assertSameSelection(s.selectChild('*'), s.select('*'));
    assertSameSelection(s.selectChild(), s.select('*'));
    assertSameSelection(s.selectChild('div'), s.select('div'));
    expect(s.selectChild('span').getText(), 'hello');
  });

  test('selectAll.selectChild(…) selects the first (matching) child', () {
    final doc = TestDocument.parse(
      '<div><span>hello</span>, <span>world<span>!</span></span></div>'
      '<div><span>hello2</span>, <span>world2<span>!2</span></span></div>',
    );
    final s = select(doc.document).selectAll('div');
    expect(s.selectChildBy((_, _, _) => true), isA<D3Selection<Null>>());
    assertSameSelection(s.selectChildBy((_, _, _) => true), s.select('*'));
    expect(s.selectChild(), isA<D3Selection<Null>>());
    expect(s.selectChild('*'), isA<D3Selection<Null>>());
    assertSameSelection(s.selectChild('*'), s.select('*'));
    assertSameSelection(s.selectChild(), s.select('*'));
    assertSameSelection(s.selectChild('div'), s.select('div'));
    expect(s.selectChild('span').getText(), 'hello');
  });

  test('select.selectChildren(…) selects the matching children', () {
    final doc = TestDocument.parse(
      '<h1><span>hello</span>, <span>world<span>!</span></span></h1>',
    );
    final s = select(doc.document).select('h1');
    expect(s.selectChildren('*'), isA<D3Selection<Null>>());
    expect(s.selectChildren('*').getText(), 'hello');
    expect(s.selectChildren().size(), 2);
    expect(s.selectChildren('*').size(), 2);
    assertSameSelection(s.selectChildren(), s.selectChildren('*'));
    expect(s.selectChildren('span').size(), 2);
    expect(s.selectChildren('div').size(), 0);
  });

  test('selectAll.selectChildren(…) selects the matching children', () {
    final doc = TestDocument.parse(
      '<div><span>hello</span>, <span>world<span>!</span></span></div>'
      '<div><span>hello2</span>, <span>world2<span>!2</span></span></div>',
    );
    final s = select(doc.document).selectAll('div');
    expect(s.selectChildren('*'), isA<D3Selection<Null>>());
    expect(s.selectChildren('*').getText(), 'hello');
    expect(s.selectChildren().size(), 4);
    expect(s.selectChildren('*').size(), 4);
    assertSameSelection(s.selectChildren(), s.selectChildren('*'));
    expect(s.selectChildren('span').size(), 4);
    expect(s.selectChildren('div').size(), 0);
  });
}
