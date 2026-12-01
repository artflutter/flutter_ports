// Original code, not ported from d3-ease: the faster-form twin tests.
// Each faster form of doc/performance.md against the frozen first port
// (baseline_ease.dart): the same values, bit for bit, except the
// multiplication path of a whole exponent, which stays within a few units in
// the last place of `math.pow` (row adapt-ease-fast-forms).

import 'dart:math' as math;

import 'package:flutter_d3_ease_port/d3_ease.dart';
import 'package:test/test.dart';

import 'baseline_ease.dart';

/// A dense sweep of [0, 1], values outside it and the special values.
final List<double> _ts = [
  for (var i = 0; i <= 4096; i++) i / 4096,
  0.1,
  0.3,
  0.7,
  0.9,
  -0.5,
  1.5,
  -3,
  3,
  double.parse('-0'),
  double.nan,
  double.infinity,
  double.negativeInfinity,
];

void _expectSame(
  EaseFunction actual,
  BaselineEaseFunction baseline,
  String name,
) {
  for (final t in _ts) {
    final a = actual(t);
    final b = baseline(t);
    if (b.isNaN) {
      expect(a.isNaN, isTrue, reason: '$name($t)');
    } else {
      expect(a, b, reason: '$name($t)');
    }
  }
}

void _expectClose(
  EaseFunction actual,
  BaselineEaseFunction baseline,
  String name,
) {
  for (final t in _ts) {
    final a = actual(t);
    final b = baseline(t);
    if (b.isNaN) {
      expect(a.isNaN, isTrue, reason: '$name($t)');
    } else if (b.isInfinite || a == b) {
      expect(a, b, reason: '$name($t)');
    } else {
      // A few units in the last place of the larger of 1 and |b|.
      final bound = 4e-15 * math.max(1, b.abs());
      expect((a - b).abs(), lessThanOrEqualTo(bound), reason: '$name($t)');
    }
  }
}

void main() {
  test('the plain easings equal the baseline bit for bit', () {
    _expectSame(easeLinear, baselineLinear, 'linear');
    _expectSame(easeQuadIn, baselineQuadIn, 'quadIn');
    _expectSame(easeQuadOut, baselineQuadOut, 'quadOut');
    _expectSame(easeQuadInOut, baselineQuadInOut, 'quadInOut');
    _expectSame(easeCubicIn, baselineCubicIn, 'cubicIn');
    _expectSame(easeCubicOut, baselineCubicOut, 'cubicOut');
    _expectSame(easeCubicInOut, baselineCubicInOut, 'cubicInOut');
    _expectSame(easeSinIn, baselineSinIn, 'sinIn');
    _expectSame(easeSinOut, baselineSinOut, 'sinOut');
    _expectSame(easeSinInOut, baselineSinInOut, 'sinInOut');
    _expectSame(easeExpIn, baselineExpIn, 'expIn');
    _expectSame(easeExpOut, baselineExpOut, 'expOut');
    _expectSame(easeExpInOut, baselineExpInOut, 'expInOut');
    _expectSame(easeCircleIn, baselineCircleIn, 'circleIn');
    _expectSame(easeCircleOut, baselineCircleOut, 'circleOut');
    _expectSame(easeCircleInOut, baselineCircleInOut, 'circleInOut');
    _expectSame(easeBounceIn, baselineBounceIn, 'bounceIn');
    _expectSame(easeBounceOut, baselineBounceOut, 'bounceOut');
    _expectSame(easeBounceInOut, baselineBounceInOut, 'bounceInOut');
  });

  test('the default exponent 3 multiplies within a few ulps of pow', () {
    _expectClose(easePolyIn.call, baselinePolyIn.call, 'polyIn');
    _expectClose(easePolyOut.call, baselinePolyOut.call, 'polyOut');
    _expectClose(easePolyInOut.call, baselinePolyInOut.call, 'polyInOut');
  });

  test('each whole exponent from 0 to 32 stays within a few ulps of pow', () {
    for (var e = 0; e <= 32; e++) {
      _expectClose(
        easePolyIn.exponent(e).call,
        baselinePolyIn.exponent(e).call,
        'polyIn.exponent($e)',
      );
      _expectClose(
        easePolyOut.exponent(e).call,
        baselinePolyOut.exponent(e).call,
        'polyOut.exponent($e)',
      );
      _expectClose(
        easePolyInOut.exponent(e).call,
        baselinePolyInOut.exponent(e).call,
        'polyInOut.exponent($e)',
      );
    }
  });

  test('the exponents 0 and 1 equal pow bit for bit', () {
    for (final e in const [0, 1]) {
      _expectSame(
        easePolyIn.exponent(e).call,
        baselinePolyIn.exponent(e).call,
        'polyIn.exponent($e)',
      );
      _expectSame(
        easePolyInOut.exponent(e).call,
        baselinePolyInOut.exponent(e).call,
        'polyInOut.exponent($e)',
      );
    }
  });

  test('other exponents take math.pow and equal the baseline bit for bit', () {
    for (final e in [
      -2,
      -1,
      0.5,
      2.5,
      3.000001,
      33,
      64,
      double.nan,
      double.infinity,
    ]) {
      _expectSame(
        easePolyIn.exponent(e).call,
        baselinePolyIn.exponent(e).call,
        'polyIn.exponent($e)',
      );
      _expectSame(
        easePolyOut.exponent(e).call,
        baselinePolyOut.exponent(e).call,
        'polyOut.exponent($e)',
      );
      _expectSame(
        easePolyInOut.exponent(e).call,
        baselinePolyInOut.exponent(e).call,
        'polyInOut.exponent($e)',
      );
    }
  });

  test('the precomputed s + 1 of backInOut equals the upstream sum', () {
    _expectSame(easeBackIn.call, baselineBackIn.call, 'backIn');
    _expectSame(easeBackOut.call, baselineBackOut.call, 'backOut');
    _expectSame(easeBackInOut.call, baselineBackInOut.call, 'backInOut');
    _expectSame(
      easeBackInOut.call,
      easeBackInOut.overshoot(1.70158).call,
      'backInOut.overshoot(1.70158)',
    );
    for (final s in const [-1.5, 0, 0.1, 1, 2.5, 10]) {
      _expectSame(
        easeBackIn.overshoot(s).call,
        baselineBackIn.overshoot(s).call,
        'backIn.overshoot($s)',
      );
      _expectSame(
        easeBackOut.overshoot(s).call,
        baselineBackOut.overshoot(s).call,
        'backOut.overshoot($s)',
      );
      _expectSame(
        easeBackInOut.overshoot(s).call,
        baselineBackInOut.overshoot(s).call,
        'backInOut.overshoot($s)',
      );
    }
  });

  test('the const elastic defaults equal amplitude(1).period(0.3)', () {
    _expectSame(
      easeElasticIn.call,
      easeElasticIn.amplitude(1).period(0.3).call,
      'elasticIn',
    );
    _expectSame(
      easeElasticOut.call,
      easeElasticOut.amplitude(1).period(0.3).call,
      'elasticOut',
    );
    _expectSame(
      easeElasticInOut.call,
      easeElasticInOut.amplitude(1).period(0.3).call,
      'elasticInOut',
    );
    _expectSame(easeElasticIn.call, baselineElasticIn.call, 'elasticIn');
    _expectSame(easeElasticOut.call, baselineElasticOut.call, 'elasticOut');
    _expectSame(
      easeElasticInOut.call,
      baselineElasticInOut.call,
      'elasticInOut',
    );
  });

  test('the elastic fields equal the upstream closure values', () {
    for (final (a, p) in const [
      (1.0, 0.3),
      (1.3, 0.3),
      (1.5, 1.0),
      (0.5, 0.45),
      (2.0, 0.2),
      (-1.0, 0.7),
    ]) {
      _expectSame(
        easeElasticIn.amplitude(a).period(p).call,
        baselineElasticIn.amplitude(a).period(p).call,
        'elasticIn($a, $p)',
      );
      _expectSame(
        easeElasticOut.period(p).amplitude(a).call,
        baselineElasticOut.period(p).amplitude(a).call,
        'elasticOut($p, $a)',
      );
      _expectSame(
        easeElasticInOut.amplitude(a).period(p).call,
        baselineElasticInOut.amplitude(a).period(p).call,
        'elasticInOut($a, $p)',
      );
    }
  });
}
