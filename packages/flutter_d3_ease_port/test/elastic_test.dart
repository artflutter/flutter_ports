// Ported from d3-ease v3.0.1 test/elastic-test.js (BSD-3-Clause, Mike Bostock).
// The upstream literals 0.0 and 1.0 stay as they are.
// ignore_for_file: prefer_int_literals

import 'package:flutter_d3_ease_port/d3_ease.dart';
import 'package:test/test.dart';

import 'asserts.dart';
import 'generic.dart';

const _tenths = [0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9];

void main() {
  test('easeElastic is an alias for easeElasticOut', () {
    expect(easeElastic, same(easeElasticOut));
  });

  test('easeElasticIn(t) returns the expected results', () {
    expect(easeElasticIn(0.0).abs(), 0.000000);
    assertInDelta(easeElasticIn(0.1), 0.000978);
    assertInDelta(easeElasticIn(0.2), -0.001466);
    assertInDelta(easeElasticIn(0.3), -0.003421);
    assertInDelta(easeElasticIn(0.4), 0.014663);
    assertInDelta(easeElasticIn(0.5), -0.015152);
    assertInDelta(easeElasticIn(0.6), -0.030792);
    assertInDelta(easeElasticIn(0.7), 0.124145);
    assertInDelta(easeElasticIn(0.8), -0.124633);
    assertInDelta(easeElasticIn(0.9), -0.249756);
    expect(easeElasticIn(1.0), 1.000000);
  });

  test('easeElasticIn(t) coerces t to a number', () {
    // assert.strictEqual(easeElasticIn(".9"), easeElasticIn(0.9));
    // assert.strictEqual(easeElasticIn({valueOf: function() { return 0.9; }}),
    //   easeElasticIn(0.9));
  }, skip: 'diverges: adapt-ease-typed-api');

  test(
    'easeElasticIn(t) is the same as elasticIn.amplitude(1).period(0.3)(t)',
    () {
      expect(easeElasticIn(0.1), easeElasticIn.amplitude(1).period(0.3)(0.1));
      expect(easeElasticIn(0.2), easeElasticIn.amplitude(1).period(0.3)(0.2));
      expect(easeElasticIn(0.3), easeElasticIn.amplitude(1).period(0.3)(0.3));
    },
  );

  test(
    'easeElasticIn.amplitude(a)(t) is the same as elasticIn(t) if a <= 1',
    () {
      expect(easeElasticIn.amplitude(-1.0)(0.1), easeElasticIn(0.1));
      expect(easeElasticIn.amplitude(0.4)(0.2), easeElasticIn(0.2));
      expect(easeElasticIn.amplitude(0.8)(0.3), easeElasticIn(0.3));
    },
  );

  test(
    'easeElasticIn.amplitude(a).period(p)(t) coerces t, a and p to numbers',
    () {
      // assert.strictEqual(
      //   easeElasticIn.amplitude("1.3").period("0.2")(".9"),
      //   easeElasticIn.amplitude(1.3).period(0.2)(.9));
      // assert.strictEqual(
      //   easeElasticIn.amplitude({valueOf: function() { return 1.3; }})
      //     .period({valueOf: function() { return 0.2; }})(
      //       {valueOf: function() { return .9; }}),
      //   easeElasticIn.amplitude(1.3).period(0.2)(.9));
    },
    skip: 'diverges: adapt-ease-typed-api',
  );

  test('easeElasticIn.amplitude(1.3)(t) returns the expected results', () {
    expect(easeElasticIn.amplitude(1.3)(0.0), 0.000000);
    assertInDelta(easeElasticIn.amplitude(1.3)(0.1), 0.000978);
    assertInDelta(easeElasticIn.amplitude(1.3)(0.2), -0.003576);
    assertInDelta(easeElasticIn.amplitude(1.3)(0.3), 0.001501);
    assertInDelta(easeElasticIn.amplitude(1.3)(0.4), 0.014663);
    assertInDelta(easeElasticIn.amplitude(1.3)(0.5), -0.036951);
    assertInDelta(easeElasticIn.amplitude(1.3)(0.6), 0.013510);
    assertInDelta(easeElasticIn.amplitude(1.3)(0.7), 0.124145);
    assertInDelta(easeElasticIn.amplitude(1.3)(0.8), -0.303950);
    assertInDelta(easeElasticIn.amplitude(1.3)(0.9), 0.109580);
    expect(easeElasticIn.amplitude(1.3)(1.0), 1.000000);
  });

  test(
    'easeElasticIn.amplitude(1.5).period(1)(t) returns the expected results',
    () {
      final ease = easeElasticIn.amplitude(1.5).period(1);
      expect(ease(0.0), 0.000000);
      assertInDelta(ease(0.1), 0.000148);
      assertInDelta(ease(0.2), -0.002212);
      assertInDelta(ease(0.3), -0.009390);
      assertInDelta(ease(0.4), -0.021498);
      assertInDelta(ease(0.5), -0.030303);
      assertInDelta(ease(0.6), -0.009352);
      assertInDelta(ease(0.7), 0.093642);
      assertInDelta(ease(0.8), 0.342077);
      assertInDelta(ease(0.9), 0.732374);
      expect(ease(1.0), 1.000000);
    },
  );

  test('easeElasticOut(t) returns the expected results', () {
    final elasticOut = out(easeElasticIn.call);
    expect(easeElasticOut(0.0), elasticOut(0.0));
    for (final t in _tenths) {
      assertInDelta(easeElasticOut(t), elasticOut(t));
    }
    expect(easeElasticOut(1.0), elasticOut(1.0));
  });

  test(
    'easeElasticOut.amplitude(a).period(p)(t) coerces t, a and p to numbers',
    () {
      // assert.strictEqual(
      //   easeElasticOut.amplitude("1.3").period("0.2")(".9"),
      //   easeElasticOut.amplitude(1.3).period(0.2)(.9));
      // assert.strictEqual(
      //   easeElasticOut.amplitude({valueOf: function() { return 1.3; }})
      //     .period({valueOf: function() { return 0.2; }})(
      //       {valueOf: function() { return .9; }}),
      //   easeElasticOut.amplitude(1.3).period(0.2)(.9));
    },
    skip: 'diverges: adapt-ease-typed-api',
  );

  test('easeElasticInOut(t) returns the expected results', () {
    final elasticInOut = inOut(easeElasticIn.call);
    expect(easeElasticInOut(0.0), elasticInOut(0.0));
    for (final t in _tenths) {
      assertInDelta(easeElasticInOut(t), elasticInOut(t));
    }
    expect(easeElasticInOut(1.0), elasticInOut(1.0));
  });

  test(
    'easeElasticInOut.amplitude(a).period(p)(t) coerces t, a and p to numbers',
    () {
      // assert.strictEqual(
      //   easeElasticInOut.amplitude("1.3").period("0.2")(".9"),
      //   easeElasticInOut.amplitude(1.3).period(0.2)(.9));
      // assert.strictEqual(
      //   easeElasticInOut.amplitude({valueOf: function() { return 1.3; }})
      //     .period({valueOf: function() { return 0.2; }})(
      //       {valueOf: function() { return .9; }}),
      //   easeElasticInOut.amplitude(1.3).period(0.2)(.9));
    },
    skip: 'diverges: adapt-ease-typed-api',
  );
}
