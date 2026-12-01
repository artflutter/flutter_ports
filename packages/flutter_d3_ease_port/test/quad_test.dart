// Ported from d3-ease v3.0.1 test/quad-test.js (BSD-3-Clause, Mike Bostock).
// The upstream literals 0.0 and 1.0 stay as they are.
// ignore_for_file: prefer_int_literals

import 'package:flutter_d3_ease_port/d3_ease.dart';
import 'package:test/test.dart';

import 'asserts.dart';
import 'generic.dart';

const _tenths = [0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9];

void main() {
  test('easeQuad is an alias for easeQuadInOut', () {
    expect(easeQuad, same(easeQuadInOut));
  });

  test('easeQuadIn(t) returns the expected results', () {
    expect(easeQuadIn(0.0), 0.00);
    assertInDelta(easeQuadIn(0.1), 0.01);
    assertInDelta(easeQuadIn(0.2), 0.04);
    assertInDelta(easeQuadIn(0.3), 0.09);
    assertInDelta(easeQuadIn(0.4), 0.16);
    assertInDelta(easeQuadIn(0.5), 0.25);
    assertInDelta(easeQuadIn(0.6), 0.36);
    assertInDelta(easeQuadIn(0.7), 0.49);
    assertInDelta(easeQuadIn(0.8), 0.64);
    assertInDelta(easeQuadIn(0.9), 0.81);
    expect(easeQuadIn(1.0), 1.00);
  });

  test('easeQuadIn(t) coerces t to a number', () {
    // assert.strictEqual(easeQuadIn(".9"), easeQuadIn(0.9));
    // assert.strictEqual(easeQuadIn({valueOf: function() { return 0.9; }}),
    //   easeQuadIn(0.9));
  }, skip: 'diverges: adapt-ease-typed-api');

  test('easeQuadOut(t) returns the expected results', () {
    final quadOut = out(easeQuadIn);
    assertInDelta(easeQuadOut(0.0), quadOut(0.0));
    for (final t in _tenths) {
      assertInDelta(easeQuadOut(t), quadOut(t));
    }
    assertInDelta(easeQuadOut(1.0), quadOut(1.0));
  });

  test('easeQuadOut(t) coerces t to a number', () {
    // assert.strictEqual(easeQuadOut(".9"), easeQuadOut(0.9));
    // assert.strictEqual(easeQuadOut({valueOf: function() { return 0.9; }}),
    //   easeQuadOut(0.9));
  }, skip: 'diverges: adapt-ease-typed-api');

  test('easeQuadInOut(t) returns the expected results', () {
    final quadInOut = inOut(easeQuadIn);
    assertInDelta(easeQuadInOut(0.0), quadInOut(0.0));
    for (final t in _tenths) {
      assertInDelta(easeQuadInOut(t), quadInOut(t));
    }
    assertInDelta(easeQuadInOut(1.0), quadInOut(1.0));
  });

  test('easeQuadInOut(t) coerces t to a number', () {
    // assert.strictEqual(easeQuadInOut(".9"), easeQuadInOut(0.9));
    // assert.strictEqual(easeQuadInOut({valueOf: function() { return 0.9; }}),
    //   easeQuadInOut(0.9));
  }, skip: 'diverges: adapt-ease-typed-api');
}
