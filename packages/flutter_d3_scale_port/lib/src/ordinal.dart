// Ported from d3-scale v4.0.2 src/ordinal.js (ISC, Mike Bostock).

part of 'index.dart';

/// The unknown behavior of an ordinal scale: [scaleImplicit] (the domain
/// grows with each new input) or an [OrdinalUnknownValue] (the value of an
/// input outside the domain).
///
/// Upstream stores either the symbol `scaleImplicit` or any value in one
/// property; the sealed type keeps both typed (D3 ADR 0027 §5).
// DIVERGES(d3-scale): adapt-scale-typed-api, sealed typed unknown.
sealed class const OrdinalUnknown<R>() {
  /// Creates an unknown behavior.
  this;
}

/// ordinal.js:4 `implicit` (`scaleImplicit` of index.js): the type of the
/// sentinel [scaleImplicit].
final class const ScaleImplicit._() extends OrdinalUnknown<Never> {
  /// Creates the sentinel.
  this;

  @override
  String toString() => 'Symbol(implicit)';
}

/// ordinal.js:4 `implicit` (`scaleImplicit` of index.js): the unknown
/// behavior of an ordinal scale that adds each new input to its domain (the
/// default of [scaleOrdinal]).
const ScaleImplicit scaleImplicit = ScaleImplicit._();

/// The unknown behavior of an ordinal scale that maps each input outside the
/// domain to [value] (upstream `ordinal.unknown(value)`).
final class const OrdinalUnknownValue<R>(
  /// The value of an input outside the domain.
  final R? value,
) extends OrdinalUnknown<R> {
  /// Creates the unknown behavior of the value [value].
  this;

  @override
  String toString() => 'OrdinalUnknownValue($value)';
}

/// ordinal.js:6 the scale of `scaleOrdinal`: a map from a discrete domain of
/// `D` values to a discrete range of `R` values, by index, which repeats the
/// range when the domain is longer.
///
/// The index is a hash map keyed by the domain values (their `==` and
/// `hashCode`, as the `InternMap` of upstream keys them by their primitive
/// value), so a lookup takes O(1).
// DIVERGES(d3-scale): adapt-scale-typed-api, typed class, HashMap index.
final class ScaleOrdinal<D, R>._() {
  /// Creates an ordinal scale of an empty domain and an empty range, with
  /// the unknown behavior [scaleImplicit].
  this;

  Map<D, int> _index = HashMap<D, int>();
  List<D> _domain = <D>[];
  List<R> _range = <R>[];

  /// The unknown behavior of the scale (upstream `scale.unknown()`):
  /// [scaleImplicit] by default.
  OrdinalUnknown<R> unknown = scaleImplicit;

  /// ordinal.js:12 `scale(d)`: the range value of the index of [d] in the
  /// domain, or `null` for an empty range.
  ///
  /// A [d] outside the domain gives the unknown value; with [scaleImplicit],
  /// [d] joins the domain first.
  R? call(D d) {
    var i = _index[d];
    if (i == null) {
      switch (unknown) {
        case OrdinalUnknownValue<R>(:final value):
          return value;
        case ScaleImplicit():
          i = _domain.length;
          _domain.add(d);
          _index[d] = i;
      }
    }
    final n = _range.length;
    return n == 0 ? null : _range[i % n];
  }

  /// The domain of the scale, a new list in the order of first appearance
  /// (upstream `scale.domain()`).
  ///
  /// The setter keeps the first of each repeated value.
  List<D> get domain => List<D>.of(_domain);
  set domain(Iterable<D> value) {
    _domain = <D>[];
    _index = HashMap<D, int>();
    for (final v in value) {
      if (_index.containsKey(v)) continue;
      _index[v] = _domain.length;
      _domain.add(v);
    }
  }

  /// The range of the scale, a new list (upstream `scale.range()`).
  List<R> get range => List<R>.of(_range);
  set range(Iterable<R> value) => _range = List<R>.of(value);

  /// An independent copy of the scale (upstream `scale.copy()`).
  ScaleOrdinal<D, R> copy() => ScaleOrdinal<D, R>._()
    ..domain = _domain
    ..range = _range
    ..unknown = unknown;
}

/// ordinal.js:6 the default export (`scaleOrdinal` of index.js): an ordinal
/// scale of the [domain] and the [range] (both empty by default), with the
/// unknown behavior [scaleImplicit].
///
/// ```dart
/// final color = scaleOrdinal<String, String>(range: ['red', 'green']);
/// color('a'); // "red"
/// color('b'); // "green"
/// color('c'); // "red"
/// ```
ScaleOrdinal<D, R> scaleOrdinal<D, R>({
  Iterable<D>? domain,
  Iterable<R>? range,
}) => _initRange(
  ScaleOrdinal<D, R>._(),
  domain,
  range,
  (s, d) => s.domain = d,
  (s, r) => s.range = r,
);
