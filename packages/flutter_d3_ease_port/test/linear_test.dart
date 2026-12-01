// Ported from d3-ease v3.0.1 test/linear-test.js (BSD-3-Clause, Mike Bostock).
// The upstream literals 0.0 and 1.0 stay as they are.
// ignore_for_file: prefer_int_literals

import 'package:flutter_d3_ease_port/d3_ease.dart';
import 'package:test/test.dart';

import 'asserts.dart';

void main() {
  test('easeLinear(t) returns the expected results', () {
    expect(easeLinear(0.0), 0.0);
    assertInDelta(easeLinear(0.1), 0.1);
    assertInDelta(easeLinear(0.2), 0.2);
    assertInDelta(easeLinear(0.3), 0.3);
    assertInDelta(easeLinear(0.4), 0.4);
    assertInDelta(easeLinear(0.5), 0.5);
    assertInDelta(easeLinear(0.6), 0.6);
    assertInDelta(easeLinear(0.7), 0.7);
    assertInDelta(easeLinear(0.8), 0.8);
    assertInDelta(easeLinear(0.9), 0.9);
    expect(easeLinear(1.0), 1.0);
  });

  test('easeLinear(t) coerces t to a number', () {
    // assert.strictEqual(easeLinear(".9"), easeLinear(0.9));
    // assert.strictEqual(easeLinear({valueOf: function() { return 0.9; }}),
    //   easeLinear(0.9));
  }, skip: 'diverges: adapt-ease-typed-api');
}
