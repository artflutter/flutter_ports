// Ported from d3-ease v3.0.1 test/circle-test.js (BSD-3-Clause, Mike Bostock).
// The upstream literals 0.0 and 1.0 stay as they are.
// ignore_for_file: prefer_int_literals

import 'package:flutter_d3_ease_port/d3_ease.dart';
import 'package:test/test.dart';

import 'asserts.dart';
import 'generic.dart';

const _tenths = [0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9];

void main() {
  test('easeCircle is an alias for easeCircleInOut', () {
    expect(easeCircle, same(easeCircleInOut));
  });

  test('easeCircleIn(t) returns the expected results', () {
    expect(easeCircleIn(0.0), 0.000000);
    assertInDelta(easeCircleIn(0.1), 0.005013);
    assertInDelta(easeCircleIn(0.2), 0.020204);
    assertInDelta(easeCircleIn(0.3), 0.046061);
    assertInDelta(easeCircleIn(0.4), 0.083485);
    assertInDelta(easeCircleIn(0.5), 0.133975);
    assertInDelta(easeCircleIn(0.6), 0.200000);
    assertInDelta(easeCircleIn(0.7), 0.285857);
    assertInDelta(easeCircleIn(0.8), 0.400000);
    assertInDelta(easeCircleIn(0.9), 0.564110);
    expect(easeCircleIn(1.0), 1.000000);
  });

  test('easeCircleIn(t) coerces t to a number', () {
    // assert.strictEqual(easeCircleIn(".9"), easeCircleIn(0.9));
    // assert.strictEqual(easeCircleIn({valueOf: function() { return 0.9; }}),
    //   easeCircleIn(0.9));
  }, skip: 'diverges: adapt-ease-typed-api');

  test('easeCircleOut(t) returns the expected results', () {
    final circleOut = out(easeCircleIn);
    expect(easeCircleOut(0.0), circleOut(0.0));
    for (final t in _tenths) {
      assertInDelta(easeCircleOut(t), circleOut(t));
    }
    expect(easeCircleOut(1.0), circleOut(1.0));
  });

  test('easeCircleOut(t) coerces t to a number', () {
    // assert.strictEqual(easeCircleOut(".9"), easeCircleOut(0.9));
    // assert.strictEqual(easeCircleOut({valueOf: function() { return 0.9; }}),
    //   easeCircleOut(0.9));
  }, skip: 'diverges: adapt-ease-typed-api');

  test('easeCircleInOut(t) returns the expected results', () {
    final circleInOut = inOut(easeCircleIn);
    expect(easeCircleInOut(0.0), circleInOut(0.0));
    for (final t in _tenths) {
      assertInDelta(easeCircleInOut(t), circleInOut(t));
    }
    expect(easeCircleInOut(1.0), circleInOut(1.0));
  });

  test('easeCircleInOut(t) coerces t to a number', () {
    // assert.strictEqual(easeCircleInOut(".9"), easeCircleInOut(0.9));
    // assert.strictEqual(
    //   easeCircleInOut({valueOf: function() { return 0.9; }}),
    //   easeCircleInOut(0.9));
  }, skip: 'diverges: adapt-ease-typed-api');
}
