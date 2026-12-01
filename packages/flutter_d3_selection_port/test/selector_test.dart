// Ported from d3-selection v3.0.0 test/selector-test.js (ISC, Mike Bostock).

import 'package:flutter_d3_selection_port/d3_selection.dart';
import 'package:test/test.dart';

import 'support/scene_harness.dart';

void main() {
  test(
    'selector(selector).call(element) returns the first element that matches '
    'the selector',
    () {
      final doc = TestDocument.parse("<body class='foo'>");
      expect(selector('body')(doc.documentElement), doc.body);
      expect(selector('.foo')(doc.documentElement), doc.body);
      expect(selector('body.foo')(doc.documentElement), doc.body);
      expect(selector('h1')(doc.documentElement), isNull);
      expect(selector('body.bar')(doc.documentElement), isNull);
    },
  );

  test('selector(null).call(element) always returns undefined', () {
    final doc = TestDocument.parse(
      "<body class='foo'><undefined></undefined><null></null>",
    );
    expect(selector(null)(doc.documentElement), isNull);
  });
}
