// Ported from d3-selection v3.0.0 test/matcher-test.js (ISC, Mike Bostock).

import 'package:flutter_d3_selection_port/d3_selection.dart';
import 'package:test/test.dart';

import 'support/scene_harness.dart';

void main() {
  test(
    'matcher(selector).call(element) returns true if the element matches the '
    'selector',
    () {
      final doc = TestDocument.parse("<body class='foo'>");
      expect(matcher('body')(doc.body), isTrue);
      expect(matcher('.foo')(doc.body), isTrue);
      expect(matcher('body.foo')(doc.body), isTrue);
      expect(matcher('h1')(doc.body), isFalse);
      expect(matcher('body.bar')(doc.body), isFalse);
    },
  );
}
