// Ported from d3-scale v4.0.2 src/pow.js (ISC, Mike Bostock).

part of 'index.dart';

/// pow.js:20 `powish(transform)`: the exponent of a power scale, which sets
/// the transform `transformPow(exponent)` and its inverse
/// `transformPow(1 / exponent)` (the identity for 1, `transformSqrt` and
/// `transformSquare` for 0.5).
// DIVERGES(d3-scale): adapt-scale-typed-api, mixin with a typed exponent.
mixin _Powish {
  double _exponent = 1;

  /// Sets the transform and its inverse of the scale.
  void _applyPowTransforms(_Transform transform, _Transform untransform);

  /// The exponent of the scale (upstream `scale.exponent()`; 1 by default).
  double get exponent => _exponent;
  set exponent(num value) {
    _exponent = value.toDouble();
    _rescalePow();
  }

  /// pow.js:24 `rescale()`.
  void _rescalePow() {
    final e = _exponent;
    if (e == 1) {
      _applyPowTransforms(_Transform.identity, _Transform.identity);
    } else if (e == 0.5) {
      _applyPowTransforms(_Transform.sqrt, _Transform.square);
    } else if (e == 2) {
      // DIVERGES(d3-scale): adapt-scale-fast-forms, square/sqrt for exponent 2.
      _applyPowTransforms(_Transform.square, _Transform.sqrt);
    } else {
      _applyPowTransforms(_Transform(_kPow, e), _Transform(_kPow, 1 / e));
    }
  }
}

/// pow.js:37 the scale of `scalePow`: a continuous scale with an exponential
/// transform of its domain, `y = m * x ** k + b`.
final class ScalePow<R>._(super.range0, super.interpolate0)
    extends ContinuousScale<num, R>
    with _NumericDomain<R>, _Linearish, _Powish {
  /// Creates a power scale with the range `range0` and the interpolator
  /// factory `interpolate0`.
  this;

  @override
  List<double> get _linearDomain => _domain;

  @override
  set _linearDomain(List<double> value) {
    _domain = value;
    _rescale();
  }

  @override
  void _applyPowTransforms(_Transform transform, _Transform untransform) =>
      _setTransforms(transform, untransform);

  /// Extends the domain extent to round numbers of the tick step of [count],
  /// and returns this scale (upstream `scale.nice(count)`).
  ScalePow<R> nice([num count = 10]) {
    _niceLinear(count);
    // Upstream returns the scale for chaining.
    // ignore: avoid_returning_this
    return this;
  }

  @override
  ScalePow<R> copy() => _copyPow(this, ScalePow<R>._(_range, _interpolate));
}

/// The power scale of a `double` range, with the inline fast forms.
final class _ScalePowDouble() extends ScalePow<double> with _FastNumber {
  this : super._(const <double>[0, 1], interp.interpolateNumber);

  @override
  _ScalePowDouble copy() => _copyPow(this, _ScalePowDouble());
}

/// pow.js:40 `copy(scale, pow()).exponent(scale.exponent())`.
S _copyPow<S extends ScalePow<R>, R>(ScalePow<R> source, S target) {
  target
    .._exponent = source._exponent
    .._transform = source._transform
    .._untransform = source._untransform;
  return _copyContinuous(source, target);
}

/// pow.js:37 the default export (`scalePow` of index.js): a power scale of
/// exponent 1 from the [domain] numbers (`[0, 1]` by default) to the [range]
/// numbers (`[0, 1]` by default).
///
/// ```dart
/// final y = scalePow(domain: [0, 10], range: [0, 100])..exponent = 2;
/// y(5); // 25.0
/// ```
ScalePow<double> scalePow({Iterable<num>? domain, Iterable<num>? range}) =>
    _initRange(
      _ScalePowDouble(),
      domain,
      range,
      (s, d) => s.domain = d,
      (s, r) => s.range = _numbers(r),
    );

/// A power scale of exponent 1 from the [domain] numbers to the [range]
/// values of type `R`, with the interpolator factory [interpolate].
// DIVERGES(d3-scale): adapt-scale-typed-api, typed range of any type.
ScalePow<R> scalePowOf<R>({
  required Iterable<R> range,
  Iterable<num>? domain,
  InterpolatorFactory<R>? interpolate,
}) {
  final scale = ScalePow<R>._(
    List<R>.of(range),
    interpolate ?? interp.interpolate<R>,
  );
  if (domain != null) scale.domain = domain;
  return scale;
}

/// pow.js:48 `sqrt` (`scaleSqrt` of index.js): a power scale of exponent 0.5
/// from the [domain] numbers to the [range] numbers.
///
/// ```dart
/// final r = scaleSqrt(domain: [0, 100], range: [0, 10]);
/// r(25); // 5.0
/// ```
ScalePow<double> scaleSqrt({Iterable<num>? domain, Iterable<num>? range}) =>
    scalePow(domain: domain, range: range)..exponent = 0.5;

/// A power scale of exponent 0.5 from the [domain] numbers to the [range]
/// values of type `R`, with the interpolator factory [interpolate].
// DIVERGES(d3-scale): adapt-scale-typed-api, typed range of any type.
ScalePow<R> scaleSqrtOf<R>({
  required Iterable<R> range,
  Iterable<num>? domain,
  InterpolatorFactory<R>? interpolate,
}) =>
    scalePowOf<R>(range: range, domain: domain, interpolate: interpolate)
      ..exponent = 0.5;
