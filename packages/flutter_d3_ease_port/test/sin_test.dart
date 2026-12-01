// Ported from d3-ease v3.0.1 test/sin-test.js (BSD-3-Clause, Mike Bostock).
// The upstream literals 0.0 and 1.0 stay as they are.
// ignore_for_file: prefer_int_literals

import 'package:flutter_d3_ease_port/d3_ease.dart';
import 'package:test/test.dart';

import 'asserts.dart';
import 'generic.dart';

const _tenths = [0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9];

void main() {
  test('easeSin is an alias for easeSinInOut', () {
    expect(easeSin, same(easeSinInOut));
  });

  test('easeSinIn(t) returns the expected results', () {
    expect(easeSinIn(0.0), 0.000000);
    assertInDelta(easeSinIn(0.1), 0.012312);
    assertInDelta(easeSinIn(0.2), 0.048943);
    assertInDelta(easeSinIn(0.3), 0.108993);
    assertInDelta(easeSinIn(0.4), 0.190983);
    assertInDelta(easeSinIn(0.5), 0.292893);
    assertInDelta(easeSinIn(0.6), 0.412215);
    assertInDelta(easeSinIn(0.7), 0.546010);
    assertInDelta(easeSinIn(0.8), 0.690983);
    assertInDelta(easeSinIn(0.9), 0.843566);
    expect(easeSinIn(1.0), 1.000000);
  });

  test('easeSinIn(t) coerces t to a number', () {
    // assert.strictEqual(easeSinIn(".9"), easeSinIn(0.9));
    // assert.strictEqual(easeSinIn({valueOf: function() { return 0.9; }}),
    //   easeSinIn(0.9));
  }, skip: 'diverges: adapt-ease-typed-api');

  test('easeSinOut(t) returns the expected results', () {
    final sinOut = out(easeSinIn);
    assertInDelta(easeSinOut(0.0), sinOut(0.0));
    for (final t in _tenths) {
      assertInDelta(easeSinOut(t), sinOut(t));
    }
    assertInDelta(easeSinOut(1.0), sinOut(1.0));
  });

  test('easeSinOut(t) coerces t to a number', () {
    // assert.strictEqual(easeSinOut(".9"), easeSinOut(0.9));
    // assert.strictEqual(easeSinOut({valueOf: function() { return 0.9; }}),
    //   easeSinOut(0.9));
  }, skip: 'diverges: adapt-ease-typed-api');

  test('easeSinInOut(t) returns the expected results', () {
    final sinInOut = inOut(easeSinIn);
    assertInDelta(easeSinInOut(0.0), sinInOut(0.0));
    for (final t in _tenths) {
      assertInDelta(easeSinInOut(t), sinInOut(t));
    }
    assertInDelta(easeSinInOut(1.0), sinInOut(1.0));
  });

  test('easeSinInOut(t) coerces t to a number', () {
    // assert.strictEqual(easeSinInOut(".9"), easeSinInOut(0.9));
    // assert.strictEqual(easeSinInOut({valueOf: function() { return 0.9; }}),
    //   easeSinInOut(0.9));
  }, skip: 'diverges: adapt-ease-typed-api');
}
