// Original code, not ported from d3-ease: the frozen first port (baseline).
// The literal first port of d3-ease 3.0.1, kept as it was before the faster
// forms of doc/performance.md: each parameterized easing is a closure that a
// `custom` function makes, as upstream, and each power is `math.pow`. The
// faster-form twin tests and the baseline benchmark use it. The package
// library never exports it.

import 'dart:math' as math;

/// The function type of the baseline easings.
typedef BaselineEaseFunction = double Function(double t);

/// A baseline easing with the exponent of its creation.
final class BaselinePoly(
  final BaselineEaseFunction _f,
  final BaselinePoly Function(num e) exponent,
) {
  /// The eased value at [t].
  double call(double t) => _f(t);
}

/// A baseline easing with the overshoot of its creation.
final class BaselineBack(
  final BaselineEaseFunction _f,
  final BaselineBack Function(num s) overshoot,
) {
  /// The eased value at [t].
  double call(double t) => _f(t);
}

/// A baseline easing with the amplitude and the period of its creation.
final class BaselineElastic(
  final BaselineEaseFunction _f,
  final BaselineElastic Function(num a) amplitude,
  final BaselineElastic Function(num p) period,
) {
  /// The eased value at [t].
  double call(double t) => _f(t);
}

/// linear.js.
double baselineLinear(double t) => t;

/// quad.js.
double baselineQuadIn(double t) => t * t;

/// quad.js.
double baselineQuadOut(double t) => t * (2 - t);

/// quad.js.
double baselineQuadInOut(double t) {
  final u = t * 2;
  if (u <= 1) return u * u / 2;
  final v = u - 1;
  return (v * (2 - v) + 1) / 2;
}

/// cubic.js.
double baselineCubicIn(double t) => t * t * t;

/// cubic.js.
double baselineCubicOut(double t) {
  final v = t - 1;
  return v * v * v + 1;
}

/// cubic.js.
double baselineCubicInOut(double t) {
  final u = t * 2;
  if (u <= 1) return u * u * u / 2;
  final v = u - 2;
  return (v * v * v + 2) / 2;
}

BaselinePoly _polyIn(num exponent) {
  final e = exponent.toDouble();
  double polyIn(double t) => math.pow(t, e).toDouble();
  return BaselinePoly(polyIn, _polyIn);
}

BaselinePoly _polyOut(num exponent) {
  final e = exponent.toDouble();
  double polyOut(double t) => 1 - math.pow(1 - t, e).toDouble();
  return BaselinePoly(polyOut, _polyOut);
}

BaselinePoly _polyInOut(num exponent) {
  final e = exponent.toDouble();
  double polyInOut(double t) {
    final u = t * 2;
    return (u <= 1
            ? math.pow(u, e).toDouble()
            : 2 - math.pow(2 - u, e).toDouble()) /
        2;
  }

  return BaselinePoly(polyInOut, _polyInOut);
}

/// poly.js.
final BaselinePoly baselinePolyIn = _polyIn(3);

/// poly.js.
final BaselinePoly baselinePolyOut = _polyOut(3);

/// poly.js.
final BaselinePoly baselinePolyInOut = _polyInOut(3);

const double _pi = math.pi;
const double _halfPi = _pi / 2;

/// sin.js.
double baselineSinIn(double t) => t == 1 ? 1 : 1 - math.cos(t * _halfPi);

/// sin.js.
double baselineSinOut(double t) => math.sin(t * _halfPi);

/// sin.js.
double baselineSinInOut(double t) => (1 - math.cos(_pi * t)) / 2;

/// math.js.
double baselineTpmt(double x) =>
    (math.pow(2, -10 * x).toDouble() - 0.0009765625) * 1.0009775171065494;

/// exp.js.
double baselineExpIn(double t) => baselineTpmt(1 - t);

/// exp.js.
double baselineExpOut(double t) => 1 - baselineTpmt(t);

/// exp.js.
double baselineExpInOut(double t) {
  final u = t * 2;
  return (u <= 1 ? baselineTpmt(1 - u) : 2 - baselineTpmt(u - 1)) / 2;
}

/// circle.js.
double baselineCircleIn(double t) => 1 - math.sqrt(1 - t * t);

/// circle.js.
double baselineCircleOut(double t) {
  final v = t - 1;
  return math.sqrt(1 - v * v);
}

/// circle.js.
double baselineCircleInOut(double t) {
  final u = t * 2;
  if (u <= 1) return (1 - math.sqrt(1 - u * u)) / 2;
  final v = u - 2;
  return (math.sqrt(1 - v * v) + 1) / 2;
}

const double _b1 = 4 / 11;
const double _b2 = 6 / 11;
const double _b3 = 8 / 11;
const double _b4 = 3 / 4;
const double _b5 = 9 / 11;
const double _b6 = 10 / 11;
const double _b7 = 15 / 16;
const double _b8 = 21 / 22;
const double _b9 = 63 / 64;
const double _b0 = 1 / _b1 / _b1;

/// bounce.js.
double baselineBounceIn(double t) => 1 - baselineBounceOut(1 - t);

/// bounce.js.
double baselineBounceOut(double t) {
  if (t < _b1) return _b0 * t * t;
  if (t < _b3) {
    final v = t - _b2;
    return _b0 * v * v + _b4;
  }
  if (t < _b6) {
    final v = t - _b5;
    return _b0 * v * v + _b7;
  }
  final v = t - _b8;
  return _b0 * v * v + _b9;
}

/// bounce.js.
double baselineBounceInOut(double t) {
  final u = t * 2;
  return (u <= 1
          ? 1 - baselineBounceOut(1 - u)
          : baselineBounceOut(u - 1) + 1) /
      2;
}

BaselineBack _backIn(num overshoot) {
  final s = overshoot.toDouble();
  double backIn(double t) => t * t * (s * (t - 1) + t);
  return BaselineBack(backIn, _backIn);
}

BaselineBack _backOut(num overshoot) {
  final s = overshoot.toDouble();
  double backOut(double t) {
    final v = t - 1;
    return v * v * ((v + 1) * s + v) + 1;
  }

  return BaselineBack(backOut, _backOut);
}

BaselineBack _backInOut(num overshoot) {
  final s = overshoot.toDouble();
  double backInOut(double t) {
    final u = t * 2;
    if (u < 1) return u * u * ((s + 1) * u - s) / 2;
    final v = u - 2;
    return (v * v * ((s + 1) * v + s) + 2) / 2;
  }

  return BaselineBack(backInOut, _backInOut);
}

/// back.js.
final BaselineBack baselineBackIn = _backIn(1.70158);

/// back.js.
final BaselineBack baselineBackOut = _backOut(1.70158);

/// back.js.
final BaselineBack baselineBackInOut = _backInOut(1.70158);

const double _tau = 2 * math.pi;

BaselineElastic _elasticIn(num amplitude, num period) {
  final a = math.max<double>(1, amplitude.toDouble());
  final p = period.toDouble() / _tau;
  final s = math.asin(1 / a) * p;
  double elasticIn(double t) {
    final v = t - 1;
    return a * baselineTpmt(-v) * math.sin((s - v) / p);
  }

  return BaselineElastic(
    elasticIn,
    (a) => _elasticIn(a, p * _tau),
    (p) => _elasticIn(a, p),
  );
}

BaselineElastic _elasticOut(num amplitude, num period) {
  final a = math.max<double>(1, amplitude.toDouble());
  final p = period.toDouble() / _tau;
  final s = math.asin(1 / a) * p;
  double elasticOut(double t) =>
      1 - a * baselineTpmt(t) * math.sin((t + s) / p);

  return BaselineElastic(
    elasticOut,
    (a) => _elasticOut(a, p * _tau),
    (p) => _elasticOut(a, p),
  );
}

BaselineElastic _elasticInOut(num amplitude, num period) {
  final a = math.max<double>(1, amplitude.toDouble());
  final p = period.toDouble() / _tau;
  final s = math.asin(1 / a) * p;
  double elasticInOut(double t) {
    final u = t * 2 - 1;
    return (u < 0
            ? a * baselineTpmt(-u) * math.sin((s - u) / p)
            : 2 - a * baselineTpmt(u) * math.sin((s + u) / p)) /
        2;
  }

  return BaselineElastic(
    elasticInOut,
    (a) => _elasticInOut(a, p * _tau),
    (p) => _elasticInOut(a, p),
  );
}

/// elastic.js.
final BaselineElastic baselineElasticIn = _elasticIn(1, 0.3);

/// elastic.js.
final BaselineElastic baselineElasticOut = _elasticOut(1, 0.3);

/// elastic.js.
final BaselineElastic baselineElasticInOut = _elasticInOut(1, 0.3);
