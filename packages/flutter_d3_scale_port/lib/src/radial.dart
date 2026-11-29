// Ported from d3-scale v4.0.2 src/radial.js (ISC, Mike Bostock).

part of 'index.dart';

/// radial.js:6 `square(x)`.
double _square(double x) => _sign(x) * x * x;

/// radial.js:10 `unsquare(x)`.
double _unsquare(double x) => _sign(x) * math.sqrt(x.abs());

/// radial.js:14 the scale of `scaleRadial`: a linear map from the domain to
/// the square of the range, so the area of a circle of the radius `y` is
/// linear in the domain value.
// DIVERGES(d3-scale): adapt-scale-typed-api, typed class of numbers.
final class ScaleRadial._() with _Linearish {
  /// Creates a radial scale of the domain and range `[0, 1]`.
  this;

  final _ScaleLinearDouble _squared = _ScaleLinearDouble();
  List<double> _range = <double>[0, 1];

  /// Whether the scale rounds its outputs (upstream `scale.round()`).
  bool round = false;

  /// The value of the scale for a NaN input, or `null` (NaN) by default
  /// (upstream `scale.unknown()`).
  double? unknown;

  /// radial.js:20 `scale(x)`: the range value of [x], rounded when [round]
  /// is set; NaN gives the [unknown] value (NaN when `null`).
  double call(num x) {
    final y = _unsquare(_squared(x));
    return y.isNaN ? unknown ?? double.nan : (round ? _jsRound(y) : y);
  }

  /// radial.js:25 `scale.invert(y)`: the domain value of the range value
  /// [y].
  double invert(num y) => _squared.invert(_square(y.toDouble()));

  /// The domain of the scale, a new list (upstream `scale.domain()`).
  List<double> get domain => _squared.domain;
  set domain(Iterable<num> value) => _squared.domain = value;

  /// The range of the scale, a new list (upstream `scale.range()`).
  List<double> get range => List<double>.of(_range);
  set range(Iterable<num> value) {
    _range = _numbers(value);
    _squared.range = <double>[for (final r in _range) _square(r)];
  }

  /// Sets the range to [range] and [round] to `true`, and returns this scale
  /// (upstream `scale.rangeRound(range)`).
  ScaleRadial rangeRound(Iterable<num> range) {
    this.range = range;
    round = true;
    // Upstream returns the scale for chaining.
    // ignore: avoid_returning_this
    return this;
  }

  /// Whether the scale clamps its inputs to the domain (upstream
  /// `scale.clamp()`).
  bool get clamp => _squared.clamp;
  set clamp(bool value) => _squared.clamp = value;

  @override
  List<double> get _linearDomain => _squared._domain;

  @override
  set _linearDomain(List<double> value) => _squared.domain = value;

  /// Extends the domain extent to round numbers of the tick step of [count],
  /// and returns this scale (upstream `scale.nice(count)`).
  ScaleRadial nice([num count = 10]) {
    _niceLinear(count);
    // Upstream returns the scale for chaining.
    // ignore: avoid_returning_this
    return this;
  }

  /// An independent copy of the scale (upstream `scale.copy()`).
  ScaleRadial copy() => ScaleRadial._()
    ..domain = _squared._domain
    ..range = _range
    ..round = round
    ..clamp = _squared.clamp
    ..unknown = unknown;
}

/// radial.js:14 the default export (`scaleRadial` of index.js): a radial
/// scale from the [domain] numbers (`[0, 1]` by default) to the [range]
/// numbers (`[0, 1]` by default).
///
/// ```dart
/// final r = scaleRadial(domain: [0, 100], range: [0, 10]);
/// r(25); // 5.0
/// ```
ScaleRadial scaleRadial({Iterable<num>? domain, Iterable<num>? range}) =>
    _initRange(
      ScaleRadial._(),
      domain,
      range,
      (s, d) => s.domain = d,
      (s, r) => s.range = r,
    );
