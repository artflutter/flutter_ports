// Ported from d3-scale v4.0.2 src/identity.js (ISC, Mike Bostock).

part of 'index.dart';

/// identity.js:4 the scale of `scaleIdentity`: a linear scale whose domain
/// and range are the same, so it maps each number to itself.
// DIVERGES(d3-scale): adapt-scale-typed-api, typed class of numbers.
final class ScaleIdentity._(Iterable<num>? domain0) with _Linearish {
  /// Creates an identity scale of the domain and range `domain0` (`[0, 1]`
  /// when `null`).
  this;

  List<double> _domain = domain0 == null ? <double>[0, 1] : _numbers(domain0);

  /// The value of the scale for a NaN input, or `null` (NaN) by default
  /// (upstream `scale.unknown()`).
  double? unknown;

  /// identity.js:7 `scale(x)`: [x] as a double, or the [unknown] value (NaN
  /// when `null`) for a NaN [x].
  double call(num x) {
    final v = x.toDouble();
    return v.isNaN ? unknown ?? double.nan : v;
  }

  /// identity.js:11 `scale.invert(y)`: the same function as [call].
  double invert(num y) => call(y);

  /// The domain of the scale, a new list (upstream `scale.domain()`); the
  /// same list as [range].
  List<double> get domain => List<double>.of(_domain);
  set domain(Iterable<num> value) => _domain = _numbers(value);

  /// The range of the scale, a new list: the [domain] (upstream
  /// `scale.range()`).
  List<double> get range => List<double>.of(_domain);
  set range(Iterable<num> value) => _domain = _numbers(value);

  @override
  List<double> get _linearDomain => _domain;

  @override
  set _linearDomain(List<double> value) => _domain = value;

  /// Extends the domain extent to round numbers of the tick step of [count],
  /// and returns this scale (upstream `scale.nice(count)`).
  ScaleIdentity nice([num count = 10]) {
    _niceLinear(count);
    // Upstream returns the scale for chaining.
    // ignore: avoid_returning_this
    return this;
  }

  /// An independent copy of the scale (upstream `scale.copy()`).
  ScaleIdentity copy() => ScaleIdentity._(_domain)..unknown = unknown;
}

/// identity.js:4 the default export (`scaleIdentity` of index.js): an
/// identity scale of the [domain] numbers (`[0, 1]` by default), which is
/// also its range.
///
/// ```dart
/// final x = scaleIdentity([0, 960]);
/// x(42); // 42.0
/// ```
ScaleIdentity scaleIdentity([Iterable<num>? domain]) => ScaleIdentity._(domain);
