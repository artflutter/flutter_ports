// Ported from d3-scale v4.0.2 src/linear.js (ISC, Mike Bostock).

part of 'index.dart';

/// linear.js:5 `linearish(scale)`: the ticks, the tick format and the nicing
/// of a scale with a linear domain (the continuous linear, pow, symlog,
/// radial and identity scales, the quantize scale, and the sequential and
/// diverging scales).
///
/// Upstream adds the methods to a scale closure; the port is a mixin over
/// the number domain of the scale.
// DIVERGES(d3-scale): adapt-scale-typed-api, mixin with typed num count.
mixin _Linearish {
  /// The domain numbers of the scale (not a copy).
  List<double> get _linearDomain;

  /// Sets the domain numbers of the scale and rescales it.
  set _linearDomain(List<double> value);

  /// Approximately [count] representative values of the domain extent, a
  /// list of round numbers (upstream `scale.ticks(count)`; 10 by default).
  ///
  /// The count is a `num`, as upstream: `double.infinity` gives no ticks.
  List<double> ticks([num count = 10]) {
    final d = _linearDomain;
    return array.ticks(_at(d, 0), _at(d, d.length - 1), count);
  }

  /// A number format for the [ticks] of [count], with the d3-format
  /// [specifier] (upstream `scale.tickFormat(count, specifier)`).
  ///
  /// With no precision in [specifier], the format takes the precision of the
  /// tick step; with no [specifier], it is `",f"`.
  String Function(num) tickFormat([num count = 10, String? specifier]) {
    final d = _linearDomain;
    return _tickFormat(_at(d, 0), _at(d, d.length - 1), count, specifier);
  }

  /// linear.js:18 `scale.nice(count)`: extends the domain extent to round
  /// numbers of the tick step of [count].
  void _niceLinear(num count) {
    final d = List<double>.of(_linearDomain);
    var i0 = 0;
    var i1 = d.length - 1;
    var start = _at(d, i0);
    var stop = _at(d, i1);
    double? prestep;
    var maxIter = 10;

    if (stop < start) {
      final step = start;
      start = stop;
      stop = step;
      final i = i0;
      i0 = i1;
      i1 = i;
    }

    while (maxIter-- > 0) {
      final step = array.tickIncrement(start, stop, count);
      if (step == prestep) {
        d[i0] = start;
        d[i1] = stop;
        _linearDomain = d;
        return;
      } else if (step > 0) {
        start = (start / step).floorToDouble() * step;
        stop = (stop / step).ceilToDouble() * step;
      } else if (step < 0) {
        start = (start * step).ceilToDouble() / step;
        stop = (stop * step).floorToDouble() / step;
      } else {
        break;
      }
      prestep = step;
    }
  }
}

/// linear.js:59 the scale of `scaleLinear`: a continuous scale with a linear
/// map from a domain of numbers to a range of `R` values.
///
/// [scaleLinear] gives a scale of a `double` range, with inline fast forms;
/// [scaleLinearOf] gives a scale of any range type, with an interpolator
/// factory of that type (D3 ADR 0027 §3).
final class ScaleLinear<R>._(super.range0, super.interpolate0)
    extends ContinuousScale<num, R>
    with _NumericDomain<R>, _Linearish {
  /// Creates a linear scale with the range `range0` and the interpolator
  /// factory `interpolate0`.
  this;

  @override
  List<double> get _linearDomain => _domain;

  @override
  set _linearDomain(List<double> value) {
    _domain = value;
    _rescale();
  }

  /// Extends the domain extent to round numbers of the tick step of [count],
  /// and returns this scale (upstream `scale.nice(count)`).
  ScaleLinear<R> nice([num count = 10]) {
    _niceLinear(count);
    // Upstream returns the scale for chaining.
    // ignore: avoid_returning_this
    return this;
  }

  @override
  ScaleLinear<R> copy() =>
      _copyContinuous(this, ScaleLinear<R>._(_range, _interpolate));
}

/// The linear scale of a `double` range, with the inline fast forms.
final class _ScaleLinearDouble() extends ScaleLinear<double> with _FastNumber {
  this : super._(const <double>[0, 1], interp.interpolateNumber);

  @override
  _ScaleLinearDouble copy() => _copyContinuous(this, _ScaleLinearDouble());
}

/// linear.js:59 the default export (`scaleLinear` of index.js): a linear
/// scale from the [domain] numbers (`[0, 1]` by default) to the [range]
/// numbers (`[0, 1]` by default), with `interpolateNumber`.
///
/// ```dart
/// final x = scaleLinear(domain: [10, 130], range: [0, 960]);
/// x(20); // 80.0
/// x.invert(80); // 20.0
/// ```
ScaleLinear<double> scaleLinear({
  Iterable<num>? domain,
  Iterable<num>? range,
}) => _initRange(
  _ScaleLinearDouble(),
  domain,
  range,
  (s, d) => s.domain = d,
  (s, r) => s.range = _numbers(r),
);

/// A linear scale from the [domain] numbers (`[0, 1]` by default) to the
/// [range] values of type `R`, with the interpolator factory [interpolate]
/// (the generic `interpolate` of d3-interpolate by default).
///
/// ```dart
/// final color = scaleLinearOf<Color>(
///   domain: [-1, 0, 1],
///   range: [color('red')!, color('white')!, color('green')!],
/// );
/// color(0.5); // rgb(128, 192, 128)
/// ```
// DIVERGES(d3-scale): adapt-scale-typed-api, typed range of any type.
ScaleLinear<R> scaleLinearOf<R>({
  required Iterable<R> range,
  Iterable<num>? domain,
  InterpolatorFactory<R>? interpolate,
}) {
  final scale = ScaleLinear<R>._(
    List<R>.of(range),
    interpolate ?? interp.interpolate<R>,
  );
  if (domain != null) scale.domain = domain;
  return scale;
}
