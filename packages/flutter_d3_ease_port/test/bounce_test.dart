// Ported from d3-ease v3.0.1 test/bounce-test.js (BSD-3-Clause, Mike Bostock).
// The upstream literals 0.0 and 1.0 stay as they are.
// ignore_for_file: prefer_int_literals

import 'package:flutter_d3_ease_port/d3_ease.dart';
import 'package:test/test.dart';

import 'asserts.dart';
import 'generic.dart';

const _tenths = [0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9];

void main() {
  test('easeBounce is an alias for easeBounceOut', () {
    expect(easeBounce, same(easeBounceOut));
  });

  test('easeBounceIn(t) returns the expected results', () {
    expect(easeBounceIn(0.0), 0.000000);
    assertInDelta(easeBounceIn(0.1), 0.011875);
    assertInDelta(easeBounceIn(0.2), 0.060000);
    assertInDelta(easeBounceIn(0.3), 0.069375);
    assertInDelta(easeBounceIn(0.4), 0.227500);
    assertInDelta(easeBounceIn(0.5), 0.234375);
    assertInDelta(easeBounceIn(0.6), 0.090000);
    assertInDelta(easeBounceIn(0.7), 0.319375);
    assertInDelta(easeBounceIn(0.8), 0.697500);
    assertInDelta(easeBounceIn(0.9), 0.924375);
    expect(easeBounceIn(1.0), 1.000000);
  });

  test('easeBounceIn(t) coerces t to a number', () {
    // assert.strictEqual(easeBounceIn(".9"), easeBounceIn(0.9));
    // assert.strictEqual(easeBounceIn({valueOf: function() { return 0.9; }}),
    //   easeBounceIn(0.9));
  }, skip: 'diverges: adapt-ease-typed-api');

  test('easeBounceOut(t) returns the expected results', () {
    final bounceOut = out(easeBounceIn);
    expect(easeBounceOut(0.0), bounceOut(0.0));
    for (final t in _tenths) {
      assertInDelta(easeBounceOut(t), bounceOut(t));
    }
    expect(easeBounceOut(1.0), bounceOut(1.0));
  });

  test('easeBounceOut(t) coerces t to a number', () {
    // assert.strictEqual(easeBounceOut(".9"), easeBounceOut(0.9));
    // assert.strictEqual(easeBounceOut({valueOf: function() { return 0.9; }}),
    //   easeBounceOut(0.9));
  }, skip: 'diverges: adapt-ease-typed-api');

  test('easeBounceInOut(t) returns the expected results', () {
    final bounceInOut = inOut(easeBounceIn);
    expect(easeBounceInOut(0.0), bounceInOut(0.0));
    for (final t in _tenths) {
      assertInDelta(easeBounceInOut(t), bounceInOut(t));
    }
    expect(easeBounceInOut(1.0), bounceInOut(1.0));
  });

  test('easeBounceInOut(t) coerces t to a number', () {
    // assert.strictEqual(easeBounceInOut(".9"), easeBounceInOut(0.9));
    // assert.strictEqual(
    //   easeBounceInOut({valueOf: function() { return 0.9; }}),
    //   easeBounceInOut(0.9));
  }, skip: 'diverges: adapt-ease-typed-api');
}
