// Ported from d3-ease v3.0.1 test/back-test.js (BSD-3-Clause, Mike Bostock).
// The upstream literals 0.0 and 1.0 stay as they are.
// ignore_for_file: prefer_int_literals

import 'package:flutter_d3_ease_port/d3_ease.dart';
import 'package:test/test.dart';

import 'asserts.dart';
import 'generic.dart';

const _tenths = [0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9];

void main() {
  test('easeBack is an alias for easeBackInOut', () {
    expect(easeBack, same(easeBackInOut));
  });

  test('easeBackIn(t) returns the expected results', () {
    expect(easeBackIn(0.0).abs(), 0.000000);
    assertInDelta(easeBackIn(0.1), -0.014314);
    assertInDelta(easeBackIn(0.2), -0.046451);
    assertInDelta(easeBackIn(0.3), -0.080200);
    assertInDelta(easeBackIn(0.4), -0.099352);
    assertInDelta(easeBackIn(0.5), -0.087698);
    assertInDelta(easeBackIn(0.6), -0.029028);
    assertInDelta(easeBackIn(0.7), 0.092868);
    assertInDelta(easeBackIn(0.8), 0.294198);
    assertInDelta(easeBackIn(0.9), 0.591172);
    expect(easeBackIn(1.0), 1.000000);
  });

  test('easeBackIn(t) coerces t to a number', () {
    // assert.strictEqual(easeBackIn(".9"), easeBackIn(0.9));
    // assert.strictEqual(easeBackIn({valueOf: function() { return 0.9; }}),
    //   easeBackIn(0.9));
  }, skip: 'diverges: adapt-ease-typed-api');

  test('easeBackOut(t) returns the expected results', () {
    final backOut = out(easeBackIn.call);
    expect(easeBackOut(0.0), backOut(0.0));
    for (final t in _tenths) {
      assertInDelta(easeBackOut(t), backOut(t));
    }
    expect(easeBackOut(1.0), backOut(1.0));
  });

  test('easeBackOut(t) coerces t to a number', () {
    // assert.strictEqual(easeBackOut(".9"), easeBackOut(0.9));
    // assert.strictEqual(easeBackOut({valueOf: function() { return 0.9; }}),
    //   easeBackOut(0.9));
  }, skip: 'diverges: adapt-ease-typed-api');

  test('easeBackInOut(t) returns the expected results', () {
    final backInOut = inOut(easeBackIn.call);
    expect(easeBackInOut(0.0), backInOut(0.0));
    for (final t in _tenths) {
      assertInDelta(easeBackInOut(t), backInOut(t));
    }
    expect(easeBackInOut(1.0), backInOut(1.0));
  });

  test('easeBackInOut(t) coerces t to a number', () {
    // assert.strictEqual(easeBackInOut(".9"), easeBackInOut(0.9));
    // assert.strictEqual(easeBackInOut({valueOf: function() { return 0.9; }}),
    //   easeBackInOut(0.9));
  }, skip: 'diverges: adapt-ease-typed-api');
}
