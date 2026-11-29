// Ported from d3-scale v4.0.2 src/sequential.js (ISC, Mike Bostock).

part of 'index.dart';

/// sequential.js:8 `transformer()` with `linearish` (`scaleSequential`): a
/// map from a continuous domain of two numbers to the output of an
/// interpolator of the parameter in [0, 1].
///
/// The subclasses [ScaleSequentialLog], [ScaleSequentialPow] and
/// [ScaleSequentialSymlog] transform the domain. The interpolator is typed,
/// `R Function(double t)`, so the scale takes the interpolators of
/// d3-interpolate and d3-scale-chromatic (`interpolateViridis`) as they are.
///
/// ```dart
/// final color = scaleSequential(interpolateViridis)..domain = [0, 100];
/// color(50); // the Rgb at the middle of viridis
/// ```
// DIVERGES(d3-scale): adapt-scale-typed-api, typed class and interpolator.
final class ScaleSequential<R>._(Interpolator<R> interpolator0)
    with _Linearish {
  /// Creates a sequential scale of the domain `[0, 1]` with the
  /// interpolator `interpolator0`.
  this;

  double _x0 = 0;
  double _x1 = 1;
  double _t0 = 0;
  double _t1 = 1;
  double _k10 = 1;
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

  /// sequential.js:19 `scale(x)`: the output of the interpolator at the
  /// parameter of [x] in the domain (0.5 for a degenerate domain).
  ///
  /// A NaN [x] gives the [unknown] value (D3 ADR 0027 §4). The parameter is
  /// a multiplication by the reciprocal of the domain width, with no
  /// allocation (row adapt-scale-fast-forms).
  @pragma('vm:prefer-inline')
  @pragma('dart2js:prefer-inline')
  @pragma('wasm:prefer-inline')
  R call(num x) {
    final v = x.toDouble();
    if (v.isNaN) return _unknownValue<R>(unknown, x);
    final k10 = _k10;
    if (k10 == 0) return interpolator(0.5);
    final tv = _baseline
        ? _transformFn(v)
        : _transform._kind == _kIdentity
        ? v
        : _transform.apply(v);
    final t = (tv - _t0) * k10;
    return interpolator(clamp ? (t < 0 ? 0.0 : (t > 1 ? 1.0 : t)) : t);
  }

  /// The domain of the scale, `[x0, x1]` (upstream `scale.domain()`).
  ///
  /// The setter takes the first two numbers of the given values; a missing
  /// one is NaN.
  List<double> get domain => <double>[_x0, _x1];
  set domain(Iterable<num> value) {
    final it = value.iterator;
    _x0 = it.moveNext() ? it.current.toDouble() : double.nan;
    _x1 = it.moveNext() ? it.current.toDouble() : double.nan;
    _retransform();
  }

  /// The output of the interpolator at 0 and 1 (upstream `scale.range()`).
  ///
  /// The setter takes the first two values and sets the interpolator to the
  /// generic `interpolate` of d3-interpolate between them (upstream
  /// `scale.range(range)`).
  List<R> get range => <R>[interpolator(0), interpolator(1)];
  set range(Iterable<R> value) {
    final r = List<R>.of(value);
    interpolator = interp.interpolate<R>(r[0], r[1]);
  }

  /// sequential.js:49 the function that `transformer()` returns.
  void _applyTransform(_Transform transform) {
    _transform = transform;
    _transformFn = transform.apply;
    _retransform();
  }

  void _retransform() {
    _t0 = _transform.apply(_x0);
    _t1 = _transform.apply(_x1);
    _k10 = _t0 == _t1 ? 0 : 1 / (_t1 - _t0);
  }

  @override
  List<double> get _linearDomain => domain;

  @override
  set _linearDomain(List<double> value) => domain = value;

  /// Extends the domain extent to round numbers of the tick step of [count],
  /// and returns this scale (upstream `scale.nice(count)`).
  ScaleSequential<R> nice([num count = 10]) {
    _niceLinear(count);
    // Upstream returns the scale for chaining.
    // ignore: avoid_returning_this
    return this;
  }

  /// An independent copy of the scale (upstream `scale.copy()`).
  ScaleSequential<R> copy() =>
      _copySequential(this, ScaleSequential<R>._(interpolator));
}

/// sequential.js:55 `copy(source, target)`.
S _copySequential<S extends ScaleSequential<R>, R>(
  ScaleSequential<R> source,
  S target,
) {
  target
    ..domain = source.domain
    ..interpolator = source.interpolator
    ..clamp = source.clamp
    ..unknown = source.unknown;
  return target;
}

/// sequential.js:73 `sequentialLog` with `loggish`: a sequential scale with a
/// logarithmic transform of its domain (`[1, 10]` by default).
final class ScaleSequentialLog<R>._(super.interpolator0)
    extends ScaleSequential<R>
    with _Loggish {
  /// Creates a sequential log scale of the domain `[1, 10]` with the
  /// interpolator `interpolator0`.
  this : super._() {
    domain = const <double>[1, 10];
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
  ScaleSequentialLog<R> nice([num count = 10]) {
    _niceLog();
    return this;
  }

  @override
  ScaleSequentialLog<R> copy() {
    final target = ScaleSequentialLog<R>._(interpolator).._base = _base;
    return _copySequential(this, target);
  }
}

/// sequential.js:93 `sequentialPow` with `powish`: a sequential scale with an
/// exponential transform of its domain.
final class ScaleSequentialPow<R>._(super.interpolator0)
    extends ScaleSequential<R>
    with _Powish {
  /// Creates a sequential power scale of exponent 1 with the interpolator
  /// `interpolator0`.
  this : super._();

  @override
  void _applyPowTransforms(_Transform transform, _Transform untransform) =>
      _applyTransform(transform);

  @override
  ScaleSequentialPow<R> nice([num count = 10]) {
    _niceLinear(count);
    return this;
  }

  @override
  ScaleSequentialPow<R> copy() {
    final target = ScaleSequentialPow<R>._(interpolator)
      .._exponent = _exponent
      .._transform = _transform;
    return _copySequential(this, target);
  }
}

/// sequential.js:83 `sequentialSymlog` with `symlogish`: a sequential scale
/// with a bi-symmetric log transform of its domain.
final class ScaleSequentialSymlog<R>._(super.interpolator0)
    extends ScaleSequential<R>
    with _Symlogish {
  /// Creates a sequential symmetric log scale of constant 1 with the
  /// interpolator `interpolator0`.
  this : super._() {
    _rescaleSymlog();
  }

  @override
  void _applySymlogTransforms(_Transform transform, _Transform untransform) =>
      _applyTransform(transform);

  @override
  ScaleSequentialSymlog<R> nice([num count = 10]) {
    _niceLinear(count);
    return this;
  }

  @override
  ScaleSequentialSymlog<R> copy() {
    final target = ScaleSequentialSymlog<R>._(interpolator)
      .._c = _c
      .._transform = _transform;
    return _copySequential(this, target);
  }
}

/// sequential.js:34 `range(interpolateRound)` (`scale.rangeRound(range)`) of
/// the sequential scales of a `double` output: sets the interpolator to
/// `interpolateRound` between the first two values of [range].
// DIVERGES(d3-scale): adapt-scale-typed-api, extension of double outputs.
extension SequentialRangeRound<S extends ScaleSequential<double>> on S {
  /// Sets the interpolator to `interpolateRound` between the first two
  /// values of [range], and returns this scale (upstream
  /// `scale.rangeRound(range)`).
  S rangeRound(Iterable<num> range) {
    final r = _numbers(range);
    interpolator = interp.interpolateRound(r[0], r[1]);
    return this;
  }
}

/// sequential.js:63 the default export (`scaleSequential` of index.js): a
/// sequential scale of the [domain] (`[0, 1]` by default) with the
/// [interpolator].
///
/// Upstream defaults to the identity interpolator; the typed factory takes
/// the interpolator, so the identity of numbers is `(t) => t`.
ScaleSequential<R> scaleSequential<R>(
  Interpolator<R> interpolator, {
  Iterable<num>? domain,
}) => _initInterpolator(
  ScaleSequential<R>._(interpolator),
  domain,
  (s, d) => s.domain = d,
);

/// sequential.js:73 `sequentialLog` (`scaleSequentialLog` of index.js): a
/// sequential log scale of base 10 of the [domain] (`[1, 10]` by default)
/// with the [interpolator].
ScaleSequentialLog<R> scaleSequentialLog<R>(
  Interpolator<R> interpolator, {
  Iterable<num>? domain,
}) => _initInterpolator(
  ScaleSequentialLog<R>._(interpolator),
  domain,
  (s, d) => s.domain = d,
);

/// sequential.js:83 `sequentialSymlog` (`scaleSequentialSymlog` of
/// index.js): a sequential symmetric log scale of constant 1 of the [domain]
/// (`[0, 1]` by default) with the [interpolator].
ScaleSequentialSymlog<R> scaleSequentialSymlog<R>(
  Interpolator<R> interpolator, {
  Iterable<num>? domain,
}) => _initInterpolator(
  ScaleSequentialSymlog<R>._(interpolator),
  domain,
  (s, d) => s.domain = d,
);

/// sequential.js:93 `sequentialPow` (`scaleSequentialPow` of index.js): a
/// sequential power scale of exponent 1 of the [domain] (`[0, 1]` by
/// default) with the [interpolator].
ScaleSequentialPow<R> scaleSequentialPow<R>(
  Interpolator<R> interpolator, {
  Iterable<num>? domain,
}) => _initInterpolator(
  ScaleSequentialPow<R>._(interpolator),
  domain,
  (s, d) => s.domain = d,
);

/// sequential.js:103 `sequentialSqrt` (`scaleSequentialSqrt` of index.js):
/// a sequential power scale of exponent 0.5 of the [domain] with the
/// [interpolator].
ScaleSequentialPow<R> scaleSequentialSqrt<R>(
  Interpolator<R> interpolator, {
  Iterable<num>? domain,
}) => scaleSequentialPow<R>(interpolator, domain: domain)..exponent = 0.5;
