// Ported from d3-scale v4.0.2 src/quantize.js (ISC, Mike Bostock).

part of 'index.dart';

/// quantize.js:5 the scale of `scaleQuantize`: a map from a continuous
/// domain of two numbers to a discrete range, cut into uniform segments.
///
/// [scaleQuantize] gives a scale of a `double` range (`[0, 1]` by default);
/// [scaleQuantizeOf] gives a scale of any range type. The lookup is a binary
/// search of the thresholds in a `Float64List` (row adapt-scale-fast-forms).
// DIVERGES(d3-scale): adapt-scale-typed-api, typed class and range.
final class ScaleQuantize<R>._(List<R> range0) with _Linearish {
  /// Creates a quantize scale of the domain `[0, 1]` and the range
  /// `range0`.
  this {
    _rescale();
  }

  double _x0 = 0;
  double _x1 = 1;
  List<R> _range = List<R>.of(range0);
  int _n = range0.length - 1;
  Float64List _thresholds = Float64List(0);

  /// The value of the scale for a NaN input, or `null` when the scale has no
  /// unknown value (upstream `scale.unknown()`).
  // DIVERGES(d3-scale): js-semantics-quantize-unknown-getter, returns value.
  R? unknown;

  /// quantize.js:13 `scale(x)`: the range value of the segment of [x];
  /// values outside the domain take the first or the last segment. A NaN
  /// [x] gives the [unknown] value (D3 ADR 0027 §4).
  R call(num x) {
    final v = x.toDouble();
    if (v.isNaN) return _unknownValue<R>(unknown, x);
    final hi = _n < 0 ? 0 : _n;
    final i = _baseline
        ? array.bisect<double>(_thresholds, v, 0, hi)
        : _bisectRight(_thresholds, v, 0, hi);
    return i < _range.length ? _range[i] : _unknownValue<R>(unknown, x);
  }

  /// quantize.js:17 `rescale()`.
  void _rescale() {
    final n = _n < 0 ? 0 : _n;
    final t = Float64List(n);
    for (var i = 0; i < n; ++i) {
      t[i] = ((i + 1) * _x1 - (i - _n) * _x0) / (_n + 1);
    }
    _thresholds = t;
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
    _rescale();
  }

  /// The range of the scale, a new list (upstream `scale.range()`); its
  /// length is the number of segments.
  List<R> get range => List<R>.of(_range);
  set range(Iterable<R> value) {
    _range = List<R>.of(value);
    _n = _range.length - 1;
    _rescale();
  }

  /// quantize.js:32 `scale.invertExtent(y)`: the extent `(x0, x1)` of the
  /// domain values that map to the range value [y]; `(NaN, NaN)` when [y] is
  /// not in the range (the first match for a repeated value).
  (double, double) invertExtent(R y) {
    final i = _range.indexOf(y);
    if (i < 0) return (double.nan, double.nan);
    if (i < 1) return (_x0, _at(_thresholds, 0));
    if (i >= _n) return (_at(_thresholds, _n - 1), _x1);
    return (_thresholds[i - 1], _thresholds[i]);
  }

  /// The inner thresholds of the domain, a new list (upstream
  /// `scale.thresholds()`).
  List<double> thresholds() => List<double>.of(_thresholds);

  @override
  List<double> get _linearDomain => domain;

  @override
  set _linearDomain(List<double> value) => domain = value;

  /// Extends the domain extent to round numbers of the tick step of [count],
  /// and returns this scale (upstream `scale.nice(count)`).
  ScaleQuantize<R> nice([num count = 10]) {
    _niceLinear(count);
    // Upstream returns the scale for chaining.
    // ignore: avoid_returning_this
    return this;
  }

  /// An independent copy of the scale (upstream `scale.copy()`).
  ScaleQuantize<R> copy() => ScaleQuantize<R>._(_range)
    ..domain = <double>[_x0, _x1]
    ..unknown = unknown;
}

/// quantize.js:5 the default export (`scaleQuantize` of index.js): a
/// quantize scale from the [domain] (`[0, 1]` by default) to the [range]
/// numbers (`[0, 1]` by default).
ScaleQuantize<double> scaleQuantize({
  Iterable<num>? domain,
  Iterable<num>? range,
}) => _initRange(
  ScaleQuantize<double>._(const <double>[0, 1]),
  domain,
  range,
  (s, d) => s.domain = d,
  (s, r) => s.range = _numbers(r),
);

/// A quantize scale from the [domain] (`[0, 1]` by default) to the [range]
/// values of type `R`.
///
/// ```dart
/// final q = scaleQuantizeOf<String>(domain: [0, 1], range: ['a', 'b', 'c']);
/// q(0.5); // "b"
/// q.invertExtent('c'); // (0.666..., 1.0)
/// ```
// DIVERGES(d3-scale): adapt-scale-typed-api, typed range of any type.
ScaleQuantize<R> scaleQuantizeOf<R>({
  required Iterable<R> range,
  Iterable<num>? domain,
}) {
  final scale = ScaleQuantize<R>._(List<R>.of(range));
  if (domain != null) scale.domain = domain;
  return scale;
}
