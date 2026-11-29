// Ported from d3-scale v4.0.2 src/symlog.js (ISC, Mike Bostock).

part of 'index.dart';

/// symlog.js:16 `symlogish(transform)`: the constant of a symmetric log
/// scale, which sets the transforms `transformSymlog(c)` and
/// `transformSymexp(c)`.
// DIVERGES(d3-scale): adapt-scale-typed-api, mixin with a typed constant.
mixin _Symlogish {
  double _c = 1;

  /// Sets the transform and its inverse of the scale.
  void _applySymlogTransforms(_Transform transform, _Transform untransform);

  /// The constant of the symmetric log transform (upstream
  /// `scale.constant()`; 1 by default).
  double get constant => _c;
  set constant(num value) {
    _c = value.toDouble();
    _rescaleSymlog();
  }

  void _rescaleSymlog() => _applySymlogTransforms(
    _Transform(_kSymlog, _c),
    _Transform(_kSymexp, _c),
  );
}

/// symlog.js:26 the scale of `scaleSymlog`: a continuous scale with a
/// bi-symmetric log transform of its domain, linear near zero.
final class ScaleSymlog<R>._(super.range0, super.interpolate0)
    extends ContinuousScale<num, R>
    with _NumericDomain<R>, _Linearish, _Symlogish {
  /// Creates a symmetric log scale of constant 1 with the range `range0` and
  /// the interpolator factory `interpolate0`.
  this {
    _rescaleSymlog();
  }

  @override
  List<double> get _linearDomain => _domain;

  @override
  set _linearDomain(List<double> value) {
    _domain = value;
    _rescale();
  }

  @override
  void _applySymlogTransforms(_Transform transform, _Transform untransform) =>
      _setTransforms(transform, untransform);

  /// Extends the domain extent to round numbers of the tick step of [count],
  /// and returns this scale (upstream `scale.nice(count)`).
  ScaleSymlog<R> nice([num count = 10]) {
    _niceLinear(count);
    // Upstream returns the scale for chaining.
    // ignore: avoid_returning_this
    return this;
  }

  @override
  ScaleSymlog<R> copy() =>
      _copySymlog(this, ScaleSymlog<R>._(_range, _interpolate));
}

/// The symmetric log scale of a `double` range, with the inline fast forms.
final class _ScaleSymlogDouble() extends ScaleSymlog<double> with _FastNumber {
  this : super._(const <double>[0, 1], interp.interpolateNumber);

  @override
  _ScaleSymlogDouble copy() => _copySymlog(this, _ScaleSymlogDouble());
}

/// symlog.js:29 `copy(scale, symlog()).constant(scale.constant())`.
S _copySymlog<S extends ScaleSymlog<R>, R>(ScaleSymlog<R> source, S target) {
  target
    .._c = source._c
    .._transform = source._transform
    .._untransform = source._untransform;
  return _copyContinuous(source, target);
}

/// symlog.js:26 the default export (`scaleSymlog` of index.js): a symmetric
/// log scale of constant 1 from the [domain] numbers (`[0, 1]` by default)
/// to the [range] numbers (`[0, 1]` by default).
///
/// ```dart
/// final x = scaleSymlog(domain: [-100, 100], range: [-100, 100]);
/// x(-10); // -51.96...
/// ```
ScaleSymlog<double> scaleSymlog({
  Iterable<num>? domain,
  Iterable<num>? range,
}) => _initRange(
  _ScaleSymlogDouble(),
  domain,
  range,
  (s, d) => s.domain = d,
  (s, r) => s.range = _numbers(r),
);

/// A symmetric log scale of constant 1 from the [domain] numbers to the
/// [range] values of type `R`, with the interpolator factory [interpolate].
// DIVERGES(d3-scale): adapt-scale-typed-api, typed range of any type.
ScaleSymlog<R> scaleSymlogOf<R>({
  required Iterable<R> range,
  Iterable<num>? domain,
  InterpolatorFactory<R>? interpolate,
}) {
  final scale = ScaleSymlog<R>._(
    List<R>.of(range),
    interpolate ?? interp.interpolate<R>,
  );
  if (domain != null) scale.domain = domain;
  return scale;
}
