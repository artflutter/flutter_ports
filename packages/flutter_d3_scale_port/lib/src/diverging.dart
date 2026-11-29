// Ported from d3-scale v4.0.2 src/diverging.js (ISC, Mike Bostock).

part of 'index.dart';

/// diverging.js:10 `transformer()` with `linearish` (`scaleDiverging`): a
/// map from a continuous domain of three numbers (the extremes and the
/// midpoint) to the output of an interpolator of the parameter in [0, 1],
/// where the midpoint maps to 0.5.
///
/// The subclasses [ScaleDivergingLog], [ScaleDivergingPow] and
/// [ScaleDivergingSymlog] transform the domain. The interpolator is typed,
/// `R Function(double t)`, so the scale takes `interpolateRdBu` of
/// d3-scale-chromatic as it is.
///
/// ```dart
/// final color = scaleDiverging(interpolateRdBu)..domain = [-1, 0, 1];
/// color(0); // the Rgb at the middle of RdBu
/// ```
// DIVERGES(d3-scale): adapt-scale-typed-api, typed class and interpolator.
final class ScaleDiverging<R>._(Interpolator<R> interpolator0) with _Linearish {
  /// Creates a diverging scale of the domain `[0, 0.5, 1]` with the
  /// interpolator `interpolator0`.
  this;

  double _x0 = 0;
  double _x1 = 0.5;
  double _x2 = 1;
  double _s = 1;
  double _t0 = 0;
  double _t1 = 0.5;
  double _t2 = 1;
  double _k10 = 1;
  double _k21 = 1;
  _Transform _transform = _Transform.identity;
  double Function(double) _transformFn = _Transform.identity.apply;

  /// The interpolator of the scale (upstream `scale.interpolator()`).
  Interpolator<R> interpolator = interpolator0;

  /// Whether the scale clamps the parameter to [0, 1] (upstream
  /// `scale.clamp()`; `false` by default).
  bool clamp = false;

  /// The value of the scale for a NaN input, or `null` when the scale has no
  /// unknown value (upstream `scale.unknown()`).
  R? unknown;

  /// diverging.js:25 `scale(x)`: the output of the interpolator at the
  /// parameter of [x] in the domain, where the midpoint is 0.5.
  ///
  /// A NaN [x] gives the [unknown] value (D3 ADR 0027 §4). The parameter is
  /// a multiplication by the reciprocal half-widths, with no allocation (row
  /// adapt-scale-fast-forms).
  @pragma('vm:prefer-inline')
  @pragma('dart2js:prefer-inline')
  @pragma('wasm:prefer-inline')
  R call(num x) {
    final v = x.toDouble();
    if (v.isNaN) return _unknownValue<R>(unknown, x);
    final tv = _baseline
        ? _transformFn(v)
        : _transform._kind == _kIdentity
        ? v
        : _transform.apply(v);
    final t = 0.5 + (tv - _t1) * (_s * tv < _s * _t1 ? _k10 : _k21);
    return interpolator(clamp ? (t < 0 ? 0.0 : (t > 1 ? 1.0 : t)) : t);
  }

  /// The domain of the scale, `[x0, x1, x2]` (upstream `scale.domain()`).
  ///
  /// The setter takes the first three numbers of the given values; a
  /// missing one is NaN.
  List<double> get domain => <double>[_x0, _x1, _x2];
  set domain(Iterable<num> value) {
    final it = value.iterator;
    _x0 = it.moveNext() ? it.current.toDouble() : double.nan;
    _x1 = it.moveNext() ? it.current.toDouble() : double.nan;
    _x2 = it.moveNext() ? it.current.toDouble() : double.nan;
    _retransform();
  }

  /// The output of the interpolator at 0, 0.5 and 1 (upstream
  /// `scale.range()`).
  ///
  /// The setter takes the first three values and sets the interpolator to
  /// the piecewise generic `interpolate` of d3-interpolate through them
  /// (upstream `scale.range(range)`).
  List<R> get range => <R>[interpolator(0), interpolator(0.5), interpolator(1)];
  set range(Iterable<R> value) {
    final r = List<R>.of(value);
    interpolator = interp.piecewise<R>(<R>[r[0], r[1], r[2]]);
  }

  /// diverging.js:56 the function that `transformer()` returns.
  void _applyTransform(_Transform transform) {
    _transform = transform;
    _transformFn = transform.apply;
    _retransform();
  }

  void _retransform() {
    _t0 = _transform.apply(_x0);
    _t1 = _transform.apply(_x1);
    _t2 = _transform.apply(_x2);
    _k10 = _t0 == _t1 ? 0 : 0.5 / (_t1 - _t0);
    _k21 = _t1 == _t2 ? 0 : 0.5 / (_t2 - _t1);
    _s = _t1 < _t0 ? -1 : 1;
  }

  @override
  List<double> get _linearDomain => domain;

  @override
  set _linearDomain(List<double> value) => domain = value;

  /// Extends the domain extent to round numbers of the tick step of [count],
  /// and returns this scale (upstream `scale.nice(count)`).
  ScaleDiverging<R> nice([num count = 10]) {
    _niceLinear(count);
    // Upstream returns the scale for chaining.
    // ignore: avoid_returning_this
    return this;
  }

  /// An independent copy of the scale (upstream `scale.copy()`).
  ScaleDiverging<R> copy() =>
      _copyDiverging(this, ScaleDiverging<R>._(interpolator));
}

/// sequential.js:55 `copy(source, target)` of a diverging scale.
S _copyDiverging<S extends ScaleDiverging<R>, R>(
  ScaleDiverging<R> source,
  S target,
) {
  target
    ..domain = source.domain
    ..interpolator = source.interpolator
    ..clamp = source.clamp
    ..unknown = source.unknown;
  return target;
}

/// diverging.js:72 `divergingLog` with `loggish`: a diverging scale with a
/// logarithmic transform of its domain (`[0.1, 1, 10]` by default).
final class ScaleDivergingLog<R>._(super.interpolator0)
    extends ScaleDiverging<R>
    with _Loggish {
  /// Creates a diverging log scale of the domain `[0.1, 1, 10]` with the
  /// interpolator `interpolator0`.
  this : super._() {
    domain = const <double>[0.1, 1, 10];
  }

  @override
  set domain(Iterable<num> value) {
    super.domain = value;
    _rescaleLog();
  }

  @override
  List<double> get _logDomain => domain;

  @override
  set _logDomain(List<double> value) => domain = value;

  @override
  void _applyLogTransforms(_Transform transform, _Transform untransform) =>
      _applyTransform(transform);

  /// Extends the domain extent to powers of the base, and returns this scale
  /// (upstream `scale.nice()`; [count] is ignored, as upstream ignores it).
  @override
  ScaleDivergingLog<R> nice([num count = 10]) {
    _niceLog();
    return this;
  }

  @override
  ScaleDivergingLog<R> copy() {
    final target = ScaleDivergingLog<R>._(interpolator).._base = _base;
    return _copyDiverging(this, target);
  }
}

/// diverging.js:92 `divergingPow` with `powish`: a diverging scale with an
/// exponential transform of its domain.
final class ScaleDivergingPow<R>._(super.interpolator0)
    extends ScaleDiverging<R>
    with _Powish {
  /// Creates a diverging power scale of exponent 1 with the interpolator
  /// `interpolator0`.
  this : super._();

  @override
  void _applyPowTransforms(_Transform transform, _Transform untransform) =>
      _applyTransform(transform);

  @override
  ScaleDivergingPow<R> nice([num count = 10]) {
    _niceLinear(count);
    return this;
  }

  @override
  ScaleDivergingPow<R> copy() {
    final target = ScaleDivergingPow<R>._(interpolator)
      .._exponent = _exponent
      .._transform = _transform;
    return _copyDiverging(this, target);
  }
}

/// diverging.js:82 `divergingSymlog` with `symlogish`: a diverging scale
/// with a bi-symmetric log transform of its domain.
final class ScaleDivergingSymlog<R>._(super.interpolator0)
    extends ScaleDiverging<R>
    with _Symlogish {
  /// Creates a diverging symmetric log scale of constant 1 with the
  /// interpolator `interpolator0`.
  this : super._() {
    _rescaleSymlog();
  }

  @override
  void _applySymlogTransforms(_Transform transform, _Transform untransform) =>
      _applyTransform(transform);

  @override
  ScaleDivergingSymlog<R> nice([num count = 10]) {
    _niceLinear(count);
    return this;
  }

  @override
  ScaleDivergingSymlog<R> copy() {
    final target = ScaleDivergingSymlog<R>._(interpolator)
      .._c = _c
      .._transform = _transform;
    return _copyDiverging(this, target);
  }
}

/// diverging.js:46 `range(interpolateRound)` (`scale.rangeRound(range)`) of
/// the diverging scales of a `double` output.
// DIVERGES(d3-scale): adapt-scale-typed-api, extension of double outputs.
extension DivergingRangeRound<S extends ScaleDiverging<double>> on S {
  /// Sets the interpolator to the piecewise `interpolateRound` through the
  /// first three values of [range], and returns this scale (upstream
  /// `scale.rangeRound(range)`).
  S rangeRound(Iterable<num> range) {
    final r = _numbers(range);
    interpolator = interp.piecewise<double>(<double>[
      r[0],
      r[1],
      r[2],
    ], interpolate: interp.interpolateRound);
    return this;
  }
}

/// diverging.js:62 the default export (`scaleDiverging` of index.js): a
/// diverging scale of the [domain] (`[0, 0.5, 1]` by default) with the
/// [interpolator].
///
/// Upstream defaults to the identity interpolator; the typed factory takes
/// the interpolator, so the identity of numbers is `(t) => t`.
ScaleDiverging<R> scaleDiverging<R>(
  Interpolator<R> interpolator, {
  Iterable<num>? domain,
}) => _initInterpolator(
  ScaleDiverging<R>._(interpolator),
  domain,
  (s, d) => s.domain = d,
);

/// diverging.js:72 `divergingLog` (`scaleDivergingLog` of index.js): a
/// diverging log scale of base 10 of the [domain] (`[0.1, 1, 10]` by
/// default) with the [interpolator].
ScaleDivergingLog<R> scaleDivergingLog<R>(
  Interpolator<R> interpolator, {
  Iterable<num>? domain,
}) => _initInterpolator(
  ScaleDivergingLog<R>._(interpolator),
  domain,
  (s, d) => s.domain = d,
);

/// diverging.js:82 `divergingSymlog` (`scaleDivergingSymlog` of index.js):
/// a diverging symmetric log scale of constant 1 of the [domain] with the
/// [interpolator].
ScaleDivergingSymlog<R> scaleDivergingSymlog<R>(
  Interpolator<R> interpolator, {
  Iterable<num>? domain,
}) => _initInterpolator(
  ScaleDivergingSymlog<R>._(interpolator),
  domain,
  (s, d) => s.domain = d,
);

/// diverging.js:92 `divergingPow` (`scaleDivergingPow` of index.js): a
/// diverging power scale of exponent 1 of the [domain] with the
/// [interpolator].
ScaleDivergingPow<R> scaleDivergingPow<R>(
  Interpolator<R> interpolator, {
  Iterable<num>? domain,
}) => _initInterpolator(
  ScaleDivergingPow<R>._(interpolator),
  domain,
  (s, d) => s.domain = d,
);

/// diverging.js:102 `divergingSqrt` (`scaleDivergingSqrt` of index.js): a
/// diverging power scale of exponent 0.5 of the [domain] with the
/// [interpolator].
ScaleDivergingPow<R> scaleDivergingSqrt<R>(
  Interpolator<R> interpolator, {
  Iterable<num>? domain,
}) => scaleDivergingPow<R>(interpolator, domain: domain)..exponent = 0.5;
