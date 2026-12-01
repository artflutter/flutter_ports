// Ported from d3-ease v3.0.1 test/exp-test.js (BSD-3-Clause, Mike Bostock).
// The upstream literals 0.0 and 1.0 stay as they are.
// ignore_for_file: prefer_int_literals

import 'package:flutter_d3_ease_port/d3_ease.dart';
import 'package:test/test.dart';

import 'asserts.dart';
import 'generic.dart';

const _tenths = [0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9];

void main() {
  test('easeExp is an alias for easeExpInOut', () {
    expect(easeExp, same(easeExpInOut));
  });

  test('easeExpIn(t) returns the expected results', () {
    expect(easeExpIn(0.0), 0.000000);
    assertInDelta(easeExpIn(0.1), 0.000978);
    assertInDelta(easeExpIn(0.2), 0.002933);
    assertInDelta(easeExpIn(0.3), 0.006843);
    assertInDelta(easeExpIn(0.4), 0.014663);
    assertInDelta(easeExpIn(0.5), 0.030303);
    assertInDelta(easeExpIn(0.6), 0.061584);
    assertInDelta(easeExpIn(0.7), 0.124145);
    assertInDelta(easeExpIn(0.8), 0.249267);
    assertInDelta(easeExpIn(0.9), 0.499511);
    expect(easeExpIn(1.0), 1.000000);
  });

  test('easeExpIn(t) coerces t to a number', () {
    // assert.strictEqual(easeExpIn(".9"), easeExpIn(0.9));
    // assert.strictEqual(easeExpIn({valueOf: function() { return 0.9; }}),
    //   easeExpIn(0.9));
  }, skip: 'diverges: adapt-ease-typed-api');

  test('easeExpOut(t) returns the expected results', () {
    final expOut = out(easeExpIn);
    assertInDelta(easeExpOut(0.0), expOut(0.0));
    for (final t in _tenths) {
      assertInDelta(easeExpOut(t), expOut(t));
    }
    assertInDelta(easeExpOut(1.0), expOut(1.0));
  });

  test('easeExpOut(t) coerces t to a number', () {
    // assert.strictEqual(easeExpOut(".9"), easeExpOut(0.9));
    // assert.strictEqual(easeExpOut({valueOf: function() { return 0.9; }}),
    //   easeExpOut(0.9));
  }, skip: 'diverges: adapt-ease-typed-api');

  test('easeExpInOut(t) returns the expected results', () {
    final expInOut = inOut(easeExpIn);
    expect(easeExpInOut(0.0), expInOut(0.0));
    for (final t in _tenths) {
      assertInDelta(easeExpInOut(t), expInOut(t));
    }
    expect(easeExpInOut(1.0), expInOut(1.0));
  });

  test('easeExpInOut(t) coerces t to a number', () {
    // assert.strictEqual(easeExpInOut(".9"), easeExpInOut(0.9));
    // assert.strictEqual(easeExpInOut({valueOf: function() { return 0.9; }}),
    //   easeExpInOut(0.9));
  }, skip: 'diverges: adapt-ease-typed-api');
}
