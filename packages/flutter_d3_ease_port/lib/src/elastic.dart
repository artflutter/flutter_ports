// Ported from d3-ease v3.0.1 src/elastic.js (BSD-3-Clause, Mike Bostock).
// DIVERGES(d3-ease): adapt-ease-callable-classes, D3 ADR 0031.

import 'dart:math' as math;

import 'package:flutter_d3_ease_port/d3_ease.dart';

/// elastic.js:3 `tau`.
const double _tau = 2 * math.pi;

/// elastic.js:8 `Math.max(1, a)`, the amplitude of a creation.
double _amplitude(num a) => math.max<double>(1, a.toDouble());

/// elastic.js:8 `Math.asin(1 / a) * (p /= tau)`: the phase of the amplitude
/// [a] and the scaled period [p].
// DIVERGES(d3-ease): platform-ease-math-last-bit, asin of dart:math.
double _phase(double a, double p) => math.asin(1 / a) * p;

/// The elastic easings [EaseElasticIn], [EaseElasticOut] and
/// [EaseElasticInOut], with the amplitude (1 by default, at least 1) and the
/// period (0.3 by default) of their creation.
///
/// ```dart
/// easeElasticOut(0.5);
/// easeElasticOut.amplitude(1.2).period(0.4)(0.5);
/// ```
///
/// Each object keeps `Math.max(1, a)`, `p / tau` and the phase `s` of its
/// creation, as the upstream closure does: a call computes no `asin`.
sealed class const EaseElastic() implements Ease {
  /// elastic.js:15 `elasticIn.amplitude`: an easing of the same kind with
  /// the amplitude [a] and the period of this easing.
  EaseElastic amplitude(num a);

  /// elastic.js:16 `elasticIn.period`: an easing of the same kind with the
  /// amplitude of this easing and the period [p].
  EaseElastic period(num p);
}

/// elastic.js:7 `elasticIn`: a sine wave whose amplitude grows as `2^10t`.
final class const EaseElasticIn._(
  final double _a,
  final double _p,
  final double _s,
) extends EaseElastic {
  factory _custom(num amplitude, num period) {
    final a = _amplitude(amplitude);
    final p = period.toDouble() / _tau;
    return EaseElasticIn._(a, p, _phase(a, p));
  }

  @override
  @pragma('vm:prefer-inline')
  @pragma('dart2js:prefer-inline')
  @pragma('wasm:prefer-inline')
  double call(double t) {
    // elastic.js:11 `a * tpmt(-(--t)) * Math.sin((s - t) / p)`.
    final v = t - 1;
    return _a * tpmt(-v) * math.sin((_s - v) / _p);
  }

  @override
  EaseElasticIn amplitude(num a) => EaseElasticIn._custom(a, _p * _tau);

  @override
  EaseElasticIn period(num p) => EaseElasticIn._custom(_a, p);
}

/// elastic.js:21 `elasticOut`: the reverse of [EaseElasticIn].
final class const EaseElasticOut._(
  final double _a,
  final double _p,
  final double _s,
) extends EaseElastic {
  factory _custom(num amplitude, num period) {
    final a = _amplitude(amplitude);
    final p = period.toDouble() / _tau;
    return EaseElasticOut._(a, p, _phase(a, p));
  }

  @override
  @pragma('vm:prefer-inline')
  @pragma('dart2js:prefer-inline')
  @pragma('wasm:prefer-inline')
  double call(double t) => 1 - _a * tpmt(t) * math.sin((t + _s) / _p);

  @override
  EaseElasticOut amplitude(num a) => EaseElasticOut._custom(a, _p * _tau);

  @override
  EaseElasticOut period(num p) => EaseElasticOut._custom(_a, p);
}

/// elastic.js:35 `elasticInOut`: [EaseElasticIn] on `[0, 0.5]`,
/// [EaseElasticOut] on `[0.5, 1]`.
final class const EaseElasticInOut._(
  final double _a,
  final double _p,
  final double _s,
) extends EaseElastic {
  factory _custom(num amplitude, num period) {
    final a = _amplitude(amplitude);
    final p = period.toDouble() / _tau;
    return EaseElasticInOut._(a, p, _phase(a, p));
  }

  @override
  @pragma('vm:prefer-inline')
  @pragma('dart2js:prefer-inline')
  @pragma('wasm:prefer-inline')
  double call(double t) {
    // elastic.js:39 `((t = t * 2 - 1) < 0 ? a * tpmt(-t) * Math.sin((s - t)
    // / p) : 2 - a * tpmt(t) * Math.sin((s + t) / p)) / 2`.
    final u = t * 2 - 1;
    return (u < 0
            ? _a * tpmt(-u) * math.sin((_s - u) / _p)
            : 2 - _a * tpmt(u) * math.sin((_s + u) / _p)) /
        2;
  }

  @override
  EaseElasticInOut amplitude(num a) => EaseElasticInOut._custom(a, _p * _tau);

  @override
  EaseElasticInOut period(num p) => EaseElasticInOut._custom(_a, p);
}

// The default amplitude 1 and period 0.3 (elastic.js:4-5): `a` is
// `Math.max(1, 1)`, `p` is the double `0.3 / tau` and `s` is the double
// `Math.asin(1 / 1) * p`. test/port/faster_forms_test.dart compares these
// constants with `amplitude(1).period(0.3)` at each value of a sweep.

/// elastic.js:7 `elasticIn` with the amplitude 1 and the period 0.3.
const EaseElasticIn elasticIn = EaseElasticIn._(1, 0.0477464829275686, 0.075);

/// elastic.js:21 `elasticOut` with the amplitude 1 and the period 0.3.
const EaseElasticOut elasticOut = EaseElasticOut._(
  1,
  0.0477464829275686,
  0.075,
);

/// elastic.js:35 `elasticInOut` with the amplitude 1 and the period 0.3.
const EaseElasticInOut elasticInOut = EaseElasticInOut._(
  1,
  0.0477464829275686,
  0.075,
);
