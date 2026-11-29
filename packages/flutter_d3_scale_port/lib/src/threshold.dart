// Ported from d3-scale v4.0.2 src/threshold.js (ISC, Mike Bostock).

part of 'index.dart';

/// threshold.js:4 the scale of `scaleThreshold`: a map from an ordered
/// domain of `D` thresholds to a discrete range of `R` values, where `n`
/// thresholds cut the domain into `n + 1` segments.
///
/// [scaleThreshold] gives a scale of number thresholds and a `double` range
/// (`[0.5]` and `[0, 1]` by default); [scaleThresholdOf] gives a scale of
/// any comparable domain type and any range type. A domain of numbers takes
/// a binary search in a `Float64List` (row adapt-scale-fast-forms).
// DIVERGES(d3-scale): adapt-scale-typed-api, typed comparable domain.
final class ScaleThreshold<D extends Comparable<Object>, R>._(
  List<D> domain0,
  List<R> range0,
) {
  /// Creates a threshold scale of the thresholds `domain0` and the range
  /// `range0`.
  this {
    _update();
  }

  List<D> _domain = List<D>.of(domain0);
  List<R> _range = List<R>.of(range0);
  int _n = 0;
  Float64List? _numbers;

  /// The value of the scale for a NaN input, or `null` when the scale has no
  /// unknown value (upstream `scale.unknown()`).
  R? unknown;

  void _update() {
    _n = math.min(_domain.length, _range.length - 1);
    final Object domain = _domain;
    if (domain is List<num>) {
      _numbers = Float64List.fromList(<double>[
        for (final d in domain) d.toDouble(),
      ]);
    } else {
      _numbers = null;
    }
  }

  /// threshold.js:10 `scale(x)`: the range value of the segment of [x]. A
  /// NaN [x] (not orderable) gives the [unknown] value (D3 ADR 0027 §4).
  R call(D x) {
    if (x is num && x.isNaN) return _unknownValue<R>(unknown, x);
    final hi = _n < 0 ? 0 : _n;
    final numbers = _numbers;
    final int i;
    if (_baseline) {
      i = array.bisect<D>(_domain, x, 0, hi);
    } else if (numbers != null && x is num) {
      i = _bisectRight(numbers, x.toDouble(), 0, hi);
    } else {
      var lo = 0;
      var h = hi;
      while (lo < h) {
        final mid = (lo + h) >>> 1;
        if (_domain[mid].compareTo(x) <= 0) {
          lo = mid + 1;
        } else {
          h = mid;
        }
      }
      i = lo;
    }
    return i < _range.length ? _range[i] : _unknownValue<R>(unknown, x);
  }

  /// The thresholds of the scale, a new list (upstream `scale.domain()`).
  List<D> get domain => List<D>.of(_domain);
  set domain(Iterable<D> value) {
    _domain = List<D>.of(value);
    _update();
  }

  /// The range of the scale, a new list (upstream `scale.range()`).
  List<R> get range => List<R>.of(_range);
  set range(Iterable<R> value) {
    _range = List<R>.of(value);
    _update();
  }

  /// threshold.js:22 `scale.invertExtent(y)`: the thresholds `(x0, x1)` of
  /// the segment of the range value [y], with `null` for an open end (and
  /// `(null, null)` when [y] is not in the range).
  (D?, D?) invertExtent(R y) {
    final i = _range.indexOf(y);
    D? at(int k) => k >= 0 && k < _domain.length ? _domain[k] : null;
    return (at(i - 1), at(i));
  }

  /// An independent copy of the scale (upstream `scale.copy()`).
  ScaleThreshold<D, R> copy() =>
      ScaleThreshold<D, R>._(_domain, _range)..unknown = unknown;
}

/// threshold.js:4 the default export (`scaleThreshold` of index.js): a
/// threshold scale of the number thresholds [domain] (`[0.5]` by default)
/// and the [range] numbers (`[0, 1]` by default).
ScaleThreshold<num, double> scaleThreshold({
  Iterable<num>? domain,
  Iterable<num>? range,
}) => _initRange(
  ScaleThreshold<num, double>._(const <num>[0.5], const <double>[0, 1]),
  domain,
  range,
  (s, d) => s.domain = d,
  (s, r) => s.range = _numbers(r),
);

/// A threshold scale of the [domain] thresholds of type `D` and the [range]
/// values of type `R`.
///
/// ```dart
/// final t = scaleThresholdOf<num, String>(
///   domain: [0, 1],
///   range: ['red', 'white', 'green'],
/// );
/// t(-1); // "red"
/// t(0.5); // "white"
/// ```
// DIVERGES(d3-scale): adapt-scale-typed-api, typed domain and range.
ScaleThreshold<D, R> scaleThresholdOf<D extends Comparable<Object>, R>({
  required Iterable<D> domain,
  required Iterable<R> range,
}) => ScaleThreshold<D, R>._(List<D>.of(domain), List<R>.of(range));
