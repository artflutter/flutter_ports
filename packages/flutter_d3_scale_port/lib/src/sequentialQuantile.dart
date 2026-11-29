// Ported from d3-scale v4.0.2 src/sequentialQuantile.js (ISC, Mike Bostock).

part of 'index.dart';

/// sequentialQuantile.js:5 the scale of `scaleSequentialQuantile`: a map
/// from a sample domain of numbers to the output of an interpolator at the
/// quantile of the input in the sample.
// DIVERGES(d3-scale): adapt-scale-typed-api, typed class and interpolator.
final class ScaleSequentialQuantile<R>._(Interpolator<R> interpolator0) {
  /// Creates a sequential quantile scale of an empty sample with the
  /// interpolator `interpolator0`.
  this;

  Float64List _domain = Float64List(0);

  /// The interpolator of the scale (upstream `scale.interpolator()`).
  Interpolator<R> interpolator = interpolator0;

  /// sequentialQuantile.js:9 `scale(x)`: the output of the interpolator at
  /// the quantile of [x] in the sample, clamped to [0, 1].
  ///
  /// Upstream returns `undefined` for a NaN [x]; the typed scale gives NaN
  /// when `R` admits a double, else an [ArgumentError] (D3 ADR 0027 §4).
  R call(num x) {
    final v = x.toDouble();
    if (v.isNaN) return _unknownValue<R>(null, x);
    final n = _domain.length;
    return interpolator((_bisectRight(_domain, v, 1, n) - 1) / (n - 1));
  }

  /// The sorted sample of the scale, a new list (upstream `scale.domain()`).
  ///
  /// The setter drops the null and NaN values and sorts the others.
  List<double> get domain => List<double>.of(_domain);
  set domain(Iterable<num?> value) {
    final list = <double>[
      for (final d in value)
        if (d != null && !d.isNaN) d.toDouble(),
    ]..sort();
    _domain = Float64List.fromList(list);
  }

  /// The output of the interpolator at the quantile of each sample value
  /// (upstream `scale.range()`).
  List<R> get range {
    final n = _domain.length;
    return <R>[for (var i = 0; i < n; ++i) interpolator(i / (n - 1))];
  }

  /// The `n + 1` quantiles of the sample at `0, 1/n, ..., 1` (upstream
  /// `scale.quantiles(n)`); NaN for an empty sample.
  List<double> quantiles(int n) => <double>[
    for (var i = 0; i <= n; ++i)
      array.quantileSorted(_domain, i / n) ?? double.nan,
  ];

  /// An independent copy of the scale (upstream `scale.copy()`).
  ScaleSequentialQuantile<R> copy() =>
      ScaleSequentialQuantile<R>._(interpolator)..domain = _domain;
}

/// sequentialQuantile.js:5 the default export (`scaleSequentialQuantile` of
/// index.js): a sequential quantile scale of the sample [domain] (empty by
/// default) with the [interpolator].
///
/// ```dart
/// final s = scaleSequentialQuantile<double>((t) => t)
///   ..domain = [0, 1, 2, 3, 10];
/// s(1); // 0.25
/// ```
ScaleSequentialQuantile<R> scaleSequentialQuantile<R>(
  Interpolator<R> interpolator, {
  Iterable<num?>? domain,
}) {
  final scale = ScaleSequentialQuantile<R>._(interpolator);
  if (domain != null) scale.domain = domain;
  return scale;
}
