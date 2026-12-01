// Ported from d3-ease v3.0.1 test/cubic-test.js (BSD-3-Clause, Mike Bostock).
// The upstream literals 0.0 and 1.0 stay as they are.
// ignore_for_file: prefer_int_literals

import 'package:flutter_d3_ease_port/d3_ease.dart';
import 'package:test/test.dart';

import 'asserts.dart';
import 'generic.dart';

const _tenths = [0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9];

void main() {
  test('easeCubic is an alias for easeCubicInOut', () {
    expect(easeCubic, same(easeCubicInOut));
  });

  test('easeCubicIn(t) returns the expected results', () {
    expect(easeCubicIn(0.0), 0.000);
    assertInDelta(easeCubicIn(0.1), 0.001);
    assertInDelta(easeCubicIn(0.2), 0.008);
    assertInDelta(easeCubicIn(0.3), 0.027);
    assertInDelta(easeCubicIn(0.4), 0.064);
    assertInDelta(easeCubicIn(0.5), 0.125);
    assertInDelta(easeCubicIn(0.6), 0.216);
    assertInDelta(easeCubicIn(0.7), 0.343);
    assertInDelta(easeCubicIn(0.8), 0.512);
    assertInDelta(easeCubicIn(0.9), 0.729);
    expect(easeCubicIn(1.0), 1.000);
  });

  test('easeCubicIn(t) coerces t to a number', () {
    // assert.strictEqual(easeCubicIn(".9"), easeCubicIn(0.9));
    // assert.strictEqual(easeCubicIn({valueOf: function() { return 0.9; }}),
    //   easeCubicIn(0.9));
  }, skip: 'diverges: adapt-ease-typed-api');

  test('easeCubicOut(t) returns the expected results', () {
    final cubicOut = out(easeCubicIn);
    expect(easeCubicOut(0.0), cubicOut(0.0));
    for (final t in _tenths) {
      assertInDelta(easeCubicOut(t), cubicOut(t));
    }
    expect(easeCubicOut(1.0), cubicOut(1.0));
  });

  test('easeCubicOut(t) coerces t to a number', () {
    // assert.strictEqual(easeCubicOut(".9"), easeCubicOut(0.9));
    // assert.strictEqual(easeCubicOut({valueOf: function() { return 0.9; }}),
    //   easeCubicOut(0.9));
  }, skip: 'diverges: adapt-ease-typed-api');

  test('easeCubicInOut(t) returns the expected results', () {
    final cubicInOut = inOut(easeCubicIn);
    expect(easeCubicInOut(0.0), cubicInOut(0.0));
    for (final t in _tenths) {
      assertInDelta(easeCubicInOut(t), cubicInOut(t));
    }
    expect(easeCubicInOut(1.0), cubicInOut(1.0));
  });

  test('easeCubicInOut(t) coerces t to a number', () {
    // assert.strictEqual(easeCubicInOut(".9"), easeCubicInOut(0.9));
    // assert.strictEqual(easeCubicInOut({valueOf: function() { return 0.9; }}),
    //   easeCubicInOut(0.9));
  }, skip: 'diverges: adapt-ease-typed-api');
}
