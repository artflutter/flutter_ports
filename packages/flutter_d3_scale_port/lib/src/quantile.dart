// Ported from d3-scale v4.0.2 src/quantile.js (ISC, Mike Bostock).

part of 'index.dart';

/// quantile.js:4 the scale of `scaleQuantile`: a map from a sample domain of
/// numbers to a discrete range, cut at the quantiles of the sample.
// DIVERGES(d3-scale): adapt-scale-typed-api, typed class and range.
final class ScaleQuantile<R>._() {
  /// Creates a quantile scale of an empty domain and an empty range.
  this;

  List<double> _domain = <double>[];
  List<R> _range = <R>[];
  Float64List _thresholds = Float64List(0);

  /// The value of the scale for a NaN input, or `null` when the scale has no
  /// unknown value (upstream `scale.unknown()`).
  R? unknown;

  /// quantile.js:10 `rescale()`.
  void _rescale() {
    final n = math.max(1, _range.length);
    final t = Float64List(n - 1);
    for (var i = 1; i < n; ++i) {
      t[i - 1] = array.quantileSorted(_domain, i / n) ?? double.nan;
    }
    _thresholds = t;
  }

  /// quantile.js:17 `scale(x)`: the range value of the quantile of [x]. A
  /// NaN [x] gives the [unknown] value (D3 ADR 0027 §4).
  R call(num x) {
    final v = x.toDouble();
    if (v.isNaN) return _unknownValue<R>(unknown, x);
    final i = _baseline
        ? array.bisect<double>(_thresholds, v)
        : _bisectRight(_thresholds, v, 0, _thresholds.length);
    return i < _range.length ? _range[i] : _unknownValue<R>(unknown, x);
  }

  /// quantile.js:21 `scale.invertExtent(y)`: the extent `(x0, x1)` of the
  /// domain values that map to the range value [y]; `(NaN, NaN)` when [y] is
  /// not in the range (the first match for a repeated value).
  (double, double) invertExtent(R y) {
    final i = _range.indexOf(y);
    if (i < 0) return (double.nan, double.nan);
    final last = _at(_domain, _domain.length - 1);
    return (
      i > 0 ? _thresholds[i - 1] : _at(_domain, 0),
      i < _thresholds.length ? _thresholds[i] : last,
    );
  }

  /// The sorted sample of the scale, a new list (upstream `scale.domain()`).
  ///
  /// The setter drops the null and NaN values and sorts the others.
  List<double> get domain => List<double>.of(_domain);
  set domain(Iterable<num?> value) {
    _domain = <double>[
      for (final d in value)
        if (d != null && !d.isNaN) d.toDouble(),
    ]..sort();
    _rescale();
  }

  /// The range of the scale, a new list (upstream `scale.range()`); its
  /// length is the number of quantiles.
  List<R> get range => List<R>.of(_range);
  set range(Iterable<R> value) {
    _range = List<R>.of(value);
    _rescale();
  }

  /// The quantile thresholds, a new list (upstream `scale.quantiles()`).
  List<double> quantiles() => List<double>.of(_thresholds);

  /// An independent copy of the scale (upstream `scale.copy()`).
  ScaleQuantile<R> copy() => ScaleQuantile<R>._()
    ..domain = _domain
    ..range = _range
    ..unknown = unknown;
}

/// quantile.js:4 the default export (`scaleQuantile` of index.js): a
/// quantile scale of the sample [domain] and the [range] (both empty by
/// default).
///
/// ```dart
/// final q = scaleQuantile<String>(
///   domain: [3, 6, 7, 8, 8, 10, 13, 15, 16, 20],
///   range: ['low', 'mid', 'high'],
/// );
/// q(9); // "mid"
/// ```
ScaleQuantile<R> scaleQuantile<R>({
  Iterable<num?>? domain,
  Iterable<R>? range,
}) => _initRange(
  ScaleQuantile<R>._(),
  domain,
  range,
  (s, d) => s.domain = d,
  (s, r) => s.range = r,
);
