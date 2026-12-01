// Ported from d3-ease v3.0.1 test/poly-test.js (BSD-3-Clause, Mike Bostock).
// The upstream literals 0.0 and 1.0 stay as they are.
// ignore_for_file: prefer_int_literals

import 'package:flutter_d3_ease_port/d3_ease.dart';
import 'package:test/test.dart';

import 'asserts.dart';
import 'generic.dart';

const _tenths = [0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9];

void main() {
  test('easePoly is an alias for easePolyInOut', () {
    expect(easePoly, same(easePolyInOut));
  });

  test('easePolyIn(t) returns the expected results', () {
    expect(easePolyIn(0.0), 0.000);
    assertInDelta(easePolyIn(0.1), 0.001);
    assertInDelta(easePolyIn(0.2), 0.008);
    assertInDelta(easePolyIn(0.3), 0.027);
    assertInDelta(easePolyIn(0.4), 0.064);
    assertInDelta(easePolyIn(0.5), 0.125);
    assertInDelta(easePolyIn(0.6), 0.216);
    assertInDelta(easePolyIn(0.7), 0.343);
    assertInDelta(easePolyIn(0.8), 0.512);
    assertInDelta(easePolyIn(0.9), 0.729);
    expect(easePolyIn(1.0), 1.000);
  });

  test('easePolyIn(t) coerces t to a number', () {
    // assert.strictEqual(easePolyIn(".9"), easePolyIn(0.9));
    // assert.strictEqual(easePolyIn({valueOf: function() { return 0.9; }}),
    //   easePolyIn(0.9));
  }, skip: 'diverges: adapt-ease-typed-api');

  test('easePolyIn(t) is the same as polyIn.exponent(3)(t)', () {
    expect(easePolyIn(0.1), easePolyIn.exponent(3)(0.1));
    expect(easePolyIn(0.2), easePolyIn.exponent(3)(0.2));
    expect(easePolyIn(0.3), easePolyIn.exponent(3)(0.3));
  });

  test('easePolyIn.exponent(e)(t) coerces t and e to numbers', () {
    // assert.strictEqual(easePolyIn.exponent("1.3")(".9"),
    //   easePolyIn.exponent(1.3)(0.9));
    // assert.strictEqual(
    //   easePolyIn.exponent({valueOf: function() { return 1.3; }})(
    //     {valueOf: function() { return 0.9; }}),
    //   easePolyIn.exponent(1.3)(0.9));
  }, skip: 'diverges: adapt-ease-typed-api');

  test('easePolyIn.exponent(2.5)(t) returns the expected results', () {
    expect(easePolyIn.exponent(2.5)(0.0), 0.000000);
    assertInDelta(easePolyIn.exponent(2.5)(0.1), 0.003162);
    assertInDelta(easePolyIn.exponent(2.5)(0.2), 0.017889);
    assertInDelta(easePolyIn.exponent(2.5)(0.3), 0.049295);
    assertInDelta(easePolyIn.exponent(2.5)(0.4), 0.101193);
    assertInDelta(easePolyIn.exponent(2.5)(0.5), 0.176777);
    assertInDelta(easePolyIn.exponent(2.5)(0.6), 0.278855);
    assertInDelta(easePolyIn.exponent(2.5)(0.7), 0.409963);
    assertInDelta(easePolyIn.exponent(2.5)(0.8), 0.572433);
    assertInDelta(easePolyIn.exponent(2.5)(0.9), 0.768433);
    expect(easePolyIn.exponent(2.5)(1.0), 1.000000);
  });

  test('easePolyOut.exponent(e)(t) coerces t and e to numbers', () {
    // assert.strictEqual(easePolyOut.exponent("1.3")(".9"),
    //   easePolyOut.exponent(1.3)(0.9));
    // assert.strictEqual(
    //   easePolyOut.exponent({valueOf: function() { return 1.3; }})(
    //     {valueOf: function() { return 0.9; }}),
    //   easePolyOut.exponent(1.3)(0.9));
  }, skip: 'diverges: adapt-ease-typed-api');

  test('easePolyOut(t) is the same as polyOut.exponent(3)(t)', () {
    expect(easePolyOut(0.1), easePolyOut.exponent(3)(0.1));
    expect(easePolyOut(0.2), easePolyOut.exponent(3)(0.2));
    expect(easePolyOut(0.3), easePolyOut.exponent(3)(0.3));
  });

  test('easePolyOut(t, null) is the same as polyOut.exponent(3)(t)', () {
    // assert.strictEqual(easePolyOut(0.1, null),
    //   easePolyOut.exponent(3)(0.1));
    // assert.strictEqual(easePolyOut(0.2, null),
    //   easePolyOut.exponent(3)(0.2));
    // assert.strictEqual(easePolyOut(0.3, null),
    //   easePolyOut.exponent(3)(0.3));
  }, skip: 'diverges: adapt-ease-typed-api');

  test('easePolyOut(t, undefined) is the same as polyOut.exponent(3)(t)', () {
    // assert.strictEqual(easePolyOut(0.1, undefined),
    //   easePolyOut.exponent(3)(0.1));
    // assert.strictEqual(easePolyOut(0.2, undefined),
    //   easePolyOut.exponent(3)(0.2));
    // assert.strictEqual(easePolyOut(0.3, undefined),
    //   easePolyOut.exponent(3)(0.3));
  }, skip: 'diverges: adapt-ease-typed-api');

  test('easePolyOut.exponent(2.5)(t) returns the expected results', () {
    final polyOut = out(easePolyIn.exponent(2.5).call);
    expect(easePolyOut.exponent(2.5)(0.0), polyOut(0.0));
    for (final t in _tenths) {
      assertInDelta(easePolyOut.exponent(2.5)(t), polyOut(t));
    }
    expect(easePolyOut.exponent(2.5)(1.0), polyOut(1.0));
  });

  test('easePolyInOut.exponent(e)(t) coerces t and e to numbers', () {
    // assert.strictEqual(easePolyInOut.exponent("1.3")(".9"),
    //   easePolyInOut.exponent(1.3)(0.9));
    // assert.strictEqual(
    //   easePolyInOut.exponent({valueOf: function() { return 1.3; }})(
    //     {valueOf: function() { return 0.9; }}),
    //   easePolyInOut.exponent(1.3)(0.9));
  }, skip: 'diverges: adapt-ease-typed-api');

  test('easePolyInOut(t) is the same as polyInOut.exponent(3)(t)', () {
    expect(easePolyInOut(0.1), easePolyInOut.exponent(3)(0.1));
    expect(easePolyInOut(0.2), easePolyInOut.exponent(3)(0.2));
    expect(easePolyInOut(0.3), easePolyInOut.exponent(3)(0.3));
  });

  test('easePolyInOut.exponent(2.5)(t) returns the expected results', () {
    final polyInOut = inOut(easePolyIn.exponent(2.5).call);
    assertInDelta(easePolyInOut.exponent(2.5)(0.0), polyInOut(0.0));
    for (final t in _tenths) {
      assertInDelta(easePolyInOut.exponent(2.5)(t), polyInOut(t));
    }
    assertInDelta(easePolyInOut.exponent(2.5)(1.0), polyInOut(1.0));
  });
}
