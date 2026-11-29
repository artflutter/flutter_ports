// Ported from d3-scale v4.0.2 src/band.js (ISC, Mike Bostock).

part of 'index.dart';

/// band.js:5 `band()`: the common engine of [ScaleBand] and [ScalePoint].
///
/// Upstream builds a band scale on an ordinal scale with the unknown value
/// `undefined`, and recomputes the list of band starts on each change. The
/// port keeps the domain index (a hash map) and the start and step of the
/// bands, so a lookup is O(1) arithmetic with no list of starts (row
/// adapt-scale-fast-forms).
// DIVERGES(d3-scale): adapt-scale-fast-forms, O(1) index and arithmetic.
abstract final class _BandBase<D>() {
  Map<D, int> _index = HashMap<D, int>();
  List<D> _domain = <D>[];
  double _r0 = 0;
  double _r1 = 1;
  double _step = 1;
  double _bandwidth = 1;
  bool _round = false;
  double _paddingInner = 0;
  double _paddingOuter = 0;
  double _align = 0.5;
  double _start = 0;
  int _nMinus1 = -1;
  bool _reverse = false;
  List<double> _values = const <double>[];

  /// band.js:20 `rescale()`.
  void _rescale() {
    final n = _domain.length;
    final reverse = _r1 < _r0;
    var start = reverse ? _r1 : _r0;
    final stop = reverse ? _r0 : _r1;
    var step =
        (stop - start) /
        math.max<double>(1, n - _paddingInner + _paddingOuter * 2);
    if (_round) step = step.floorToDouble();
    start += (stop - start - step * (n - _paddingInner)) * _align;
    var bandwidth = step * (1 - _paddingInner);
    if (_round) {
      start = _jsRound(start);
      bandwidth = _jsRound(bandwidth);
    }
    _step = step;
    _bandwidth = bandwidth;
    _start = start;
    _nMinus1 = n - 1;
    _reverse = reverse;
    if (_baseline) {
      final values = <double>[for (var i = 0; i < n; ++i) start + step * i];
      _values = reverse ? values.reversed.toList() : values;
    }
  }

  /// The start of the band of [x], or `null` when [x] is not in the domain
  /// (upstream `scale(x)`; the domain does not grow).
  @pragma('vm:prefer-inline')
  @pragma('dart2js:prefer-inline')
  @pragma('wasm:prefer-inline')
  double? call(D x) {
    final i = _index[x];
    if (i == null) return null;
    if (_baseline) return _values[i % _values.length];
    return _reverse ? _start + _step * (_nMinus1 - i) : _start + _step * i;
  }

  /// The domain of the scale, a new list in the order of first appearance
  /// (upstream `scale.domain()`).
  ///
  /// The setter keeps the first of each repeated value, then recomputes the
  /// bands.
  List<D> get domain => List<D>.of(_domain);
  set domain(Iterable<D> value) {
    _domain = <D>[];
    _index = HashMap<D, int>();
    for (final v in value) {
      if (_index.containsKey(v)) continue;
      _index[v] = _domain.length;
      _domain.add(v);
    }
    _rescale();
  }

  /// The range of the scale, `[r0, r1]` (upstream `scale.range()`).
  ///
  /// The setter takes the first two numbers of the given values; a missing
  /// one is NaN.
  List<double> get range => <double>[_r0, _r1];
  set range(Iterable<num> value) {
    final it = value.iterator;
    _r0 = it.moveNext() ? it.current.toDouble() : double.nan;
    _r1 = it.moveNext() ? it.current.toDouble() : double.nan;
    _rescale();
  }

  /// The width of each band (upstream `scale.bandwidth()`).
  double get bandwidth => _bandwidth;

  /// The distance between the starts of adjacent bands (upstream
  /// `scale.step()`).
  double get step => _step;

  /// Whether the step and the band starts and widths are whole numbers
  /// (upstream `scale.round()`; `false` by default).
  bool get round => _round;
  set round(bool value) {
    _round = value;
    _rescale();
  }

  /// How the outer padding spreads: 0 puts it after the bands, 1 before
  /// them, 0.5 on both sides (upstream `scale.align()`; clamped to [0, 1]).
  double get align => _align;
  set align(num value) {
    _align = math.max<double>(0, math.min<double>(1, value.toDouble()));
    _rescale();
  }

  void _setRangeRound(Iterable<num> value) {
    final it = value.iterator;
    _r0 = it.moveNext() ? it.current.toDouble() : double.nan;
    _r1 = it.moveNext() ? it.current.toDouble() : double.nan;
    _round = true;
    _rescale();
  }

  void _copyBandTo(_BandBase<D> target) {
    target
      .._domain = List<D>.of(_domain)
      .._index = HashMap<D, int>.of(_index)
      .._r0 = _r0
      .._r1 = _r1
      .._round = _round
      .._paddingInner = _paddingInner
      .._paddingOuter = _paddingOuter
      .._align = _align
      .._rescale();
  }
}

/// band.js:5 the scale of `scaleBand`: a map from a discrete domain of `D`
/// values to the uniform bands of a continuous range of numbers.
///
/// ```dart
/// final x = scaleBand<String>(domain: ['a', 'b', 'c'], range: [0, 120])
///   ..padding = 0.1;
/// x('b'); // the start of the band of "b"
/// x.bandwidth; // the width of each band
/// ```
final class ScaleBand<D>._() extends _BandBase<D> {
  /// Creates a band scale of an empty domain and the range `[0, 1]`.
  this;

  /// Sets the range to [range] and [round] to `true`, and returns this scale
  /// (upstream `scale.rangeRound(range)`).
  ScaleBand<D> rangeRound(Iterable<num> range) {
    _setRangeRound(range);
    // Upstream returns the scale for chaining.
    // ignore: avoid_returning_this
    return this;
  }

  /// The inner padding (upstream `scale.padding()`).
  ///
  /// The setter sets the outer padding to the value and the inner padding to
  /// the value clamped to at most 1 (upstream `scale.padding(p)`).
  double get padding => _paddingInner;
  set padding(num value) {
    _paddingOuter = value.toDouble();
    _paddingInner = math.min<double>(1, _paddingOuter);
    _rescale();
  }

  /// The fraction of the step between adjacent bands (upstream
  /// `scale.paddingInner()`; clamped to at most 1).
  double get paddingInner => _paddingInner;
  set paddingInner(num value) {
    _paddingInner = math.min<double>(1, value.toDouble());
    _rescale();
  }

  /// The space before the first band and after the last band, in steps
  /// (upstream `scale.paddingOuter()`).
  double get paddingOuter => _paddingOuter;
  set paddingOuter(num value) {
    _paddingOuter = value.toDouble();
    _rescale();
  }

  /// An independent copy of the scale (upstream `scale.copy()`).
  ScaleBand<D> copy() {
    final target = ScaleBand<D>._();
    _copyBandTo(target);
    return target;
  }
}

/// band.js:85 `pointish(scale)` (`scalePoint`): a band scale of bandwidth
/// zero, which maps a discrete domain to points evenly spaced in the range.
///
/// It has no inner padding; its [padding] is the outer padding.
final class ScalePoint<D>._() extends _BandBase<D> {
  /// Creates a point scale of an empty domain and the range `[0, 1]`.
  this {
    _paddingInner = 1;
    _rescale();
  }

  /// Sets the range to [range] and [round] to `true`, and returns this scale
  /// (upstream `scale.rangeRound(range)`).
  ScalePoint<D> rangeRound(Iterable<num> range) {
    _setRangeRound(range);
    // Upstream returns the scale for chaining.
    // ignore: avoid_returning_this
    return this;
  }

  /// The outer padding, in steps (upstream `point.padding()`, the
  /// `paddingOuter` of the band scale).
  double get padding => _paddingOuter;
  set padding(num value) {
    _paddingOuter = value.toDouble();
    _rescale();
  }

  /// An independent copy of the scale (upstream `scale.copy()`).
  ScalePoint<D> copy() {
    final target = ScalePoint<D>._();
    _copyBandTo(target);
    return target;
  }
}

/// band.js:5 the default export (`scaleBand` of index.js): a band scale of
/// the [domain] (empty by default) and the [range] (`[0, 1]` by default).
ScaleBand<D> scaleBand<D>({Iterable<D>? domain, Iterable<num>? range}) =>
    _initRange(
      ScaleBand<D>._(),
      domain,
      range,
      (s, d) => s.domain = d,
      (s, r) => s.range = r,
    );

/// band.js:99 `point` (`scalePoint` of index.js): a point scale of the
/// [domain] (empty by default) and the [range] (`[0, 1]` by default).
///
/// ```dart
/// final x = scalePoint<String>(domain: ['a', 'b', 'c'], range: [0, 100]);
/// x('b'); // 50.0
/// ```
ScalePoint<D> scalePoint<D>({Iterable<D>? domain, Iterable<num>? range}) =>
    _initRange(
      ScalePoint<D>._(),
      domain,
      range,
      (s, d) => s.domain = d,
      (s, r) => s.range = r,
    );
