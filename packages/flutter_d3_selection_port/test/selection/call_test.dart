// Ported from d3-selection v3.0.0 test/selection/call-test.js (ISC, Mike Bostock).

import 'package:flutter_d3_selection_port/d3_selection.dart';
import 'package:test/test.dart';

import '../support/scene_harness.dart';

void main() {
  test('selection.call(function) calls the specified function, passing the '
      'selection', () {
    final doc = TestDocument.parse();
    D3Selection<Null>? result;
    final s = select(doc.document);
    expect(s.call((sel) => result = sel), same(s));
    expect(result, same(s));
  });

  test('selection.call(function, arguments…) calls the specified function, '
      'passing the additional arguments', () {
    final doc = TestDocument.parse();
    final result = <Object>[];
    const foo = 'foo';
    const bar = 'bar';
    final s = select(doc.document);
    expect(s.call((sel) => result.addAll(<Object>[sel, foo, bar])), same(s));
    expect(result, <Object>[s, foo, bar]);
  });
}
