// Ported from d3-scale v4.0.2 src/log.js (ISC, Mike Bostock).

part of 'index.dart';

/// log.js:36 `loggish(transform)`: the base, the ticks, the tick format and
/// the nicing of a log scale (the continuous, sequential and diverging log
/// scales).
///
/// Upstream keeps the closures `logs` and `pows` of the base, reflected for
/// a negative domain; the port computes them from the base and the sign of
/// the domain, with `Math.log10` and `Math.log2` exact for the powers of the
/// base (Dart has neither).
// DIVERGES(d3-scale): adapt-scale-typed-api, mixin with typed base and count.
mixin _Loggish {
  double _base = 10;
  double _lnBase = math.ln10;
  bool _reflected = false;

  /// The domain numbers of the scale (not a copy).
  List<double> get _logDomain;

  /// Sets the domain numbers of the scale and rescales it.
  set _logDomain(List<double> value);

  /// Sets the transform and its inverse of the scale.
  void _applyLogTransforms(_Transform transform, _Transform untransform);

  /// The base of the logarithm (upstream `scale.base()`; 10 by default).
  double get base => _base;
  set base(num value) {
    _base = value.toDouble();
    _rescaleLog();
  }

  /// log.js:43 `rescale()`: reflects the logarithm for a negative domain.
  void _rescaleLog() {
    _lnBase = math.log(_base);
    final d = _logDomain;
    if (d.isNotEmpty && d[0] < 0) {
      _reflected = true;
      _applyLogTransforms(_Transform.logn, _Transform.expn);
    } else {
      _reflected = false;
      _applyLogTransforms(_Transform.log, _Transform.exp);
    }
  }

  /// log.js:25 `logp(base)`.
  double _logsRaw(double x) {
    final b = _base;
    if (b == math.e) return math.log(x);
    if (b == 10) return _log10(x);
    if (b == 2) return _log2(x);
    return math.log(x) / _lnBase;
  }

  /// log.js:19 `powp(base)`.
  double _powsRaw(double x) {
    final b = _base;
    if (b == 10) return _pow10(x);
    if (b == math.e) return math.exp(x);
    return _jsPow(b, x);
  }

  /// `logs`, reflected (log.js:32 `reflect`) for a negative domain.
  double _logs(double x) => _reflected ? -_logsRaw(-x) : _logsRaw(x);

  /// `pows`, reflected for a negative domain.
  double _pows(double x) => _reflected ? -_powsRaw(-x) : _powsRaw(x);

  /// Approximately [count] representative values of the domain extent
  /// (upstream `scale.ticks(count)`; 10 by default): the powers of the base
  /// and their integer multiples for an integer base and a narrow domain,
  /// else powers of the base.
  List<double> ticks([num count = 10]) {
    final d = _logDomain;
    var u = _at(d, 0);
    var v = _at(d, d.length - 1);
    final r = v < u;

    if (r) {
      final t = u;
      u = v;
      v = t;
    }

    var i = _logs(u);
    var j = _logs(v);
    final n = count.toDouble();
    var z = <double>[];
    final baseFraction = _base % 1;

    if ((baseFraction == 0 || baseFraction.isNaN) && j - i < n) {
      i = i.floorToDouble();
      j = j.ceilToDouble();
      if (u > 0) {
        for (; i <= j; ++i) {
          for (var k = 1.0; k < _base; ++k) {
            final t = i < 0 ? k / _pows(-i) : k * _pows(i);
            if (t < u) continue;
            if (t > v) break;
            z.add(t);
          }
        }
      } else {
        for (; i <= j; ++i) {
          for (var k = _base - 1; k >= 1; --k) {
            final t = i > 0 ? k / _pows(-i) : k * _pows(i);
            if (t < u) continue;
            if (t > v) break;
            z.add(t);
          }
        }
      }
      if (z.length * 2 < n) z = List<double>.of(array.ticks(u, v, n));
    } else {
      z = <double>[
        for (final t in array.ticks(i, j, math.min(j - i, n))) _pows(t),
      ];
    }
    return r ? z.reversed.toList() : z;
  }

  /// A number format for the [ticks] of [count], with the d3-format
  /// [specifier] (upstream `scale.tickFormat(count, specifier)`).
  ///
  /// With no [specifier], the format is `"s"` for base 10, else `","`; an
  /// integer base trims the insignificant zeros of a specifier with no
  /// precision. A finite [count] gives the empty string for the ticks past
  /// about `count` labels per power of the base; `double.infinity` labels
  /// each tick.
  String Function(num) tickFormat([num count = 10, String? specifier]) {
    final spec = specifier ?? (_base == 10 ? 's' : ',');
    final baseFraction = _base % 1;
    final fmt.NumberFormat format;
    if (baseFraction == 0 || baseFraction.isNaN) {
      final parsed = fmt.formatSpecifier(spec);
      if (parsed.precision == null) parsed.trim = true;
      format = fmt.formatFromSpecifier(parsed);
    } else {
      format = fmt.format(spec);
    }
    if (count == double.infinity) return format.call;
    // log.js:93 counts the default ticks, as upstream does.
    final k = math.max<double>(1, _base * count / ticks().length);
    return (d) {
      final x = d.toDouble();
      var i = x / _pows(_jsRound(_logs(x)));
      if (i * _base < _base - 0.5) i *= _base;
      return i <= k ? format(x) : '';
    };
  }

  /// log.js:101 `scale.nice()`: extends the domain extent to powers of the
  /// base.
  void _niceLog() {
    _logDomain = _nice<double>(
      _logDomain,
      (x) => _pows(_logs(x).floorToDouble()),
      (x) => _pows(_logs(x).ceilToDouble()),
      (a, b) => a < b,
    );
  }
}

/// log.js:111 the scale of `scaleLog`: a continuous scale with a logarithmic
/// transform of its domain, `y = m * log(x) + b`.
///
/// The domain must be strictly positive or strictly negative.
final class ScaleLog<R>._(super.range0, super.interpolate0)
    extends ContinuousScale<num, R>
    with _NumericDomain<R>, _Loggish {
  /// Creates a log scale of the domain `[1, 10]`, with the range `range0`
  /// and the interpolator factory `interpolate0`.
  this {
    _domain = <double>[1, 10];
    _rescaleLog();
  }

  @override
  set domain(Iterable<num> value) {
    super.domain = value;
    _rescaleLog();
  }

  @override
  List<double> get _logDomain => _domain;

  @override
  set _logDomain(List<double> value) => domain = value;

  @override
  void _applyLogTransforms(_Transform transform, _Transform untransform) =>
      _setTransforms(transform, untransform);

  /// Extends the domain extent to powers of the base, and returns this scale
  /// (upstream `scale.nice()`; [count] is ignored, as upstream ignores it).
  ScaleLog<R> nice([num count = 10]) {
    _niceLog();
    // Upstream returns the scale for chaining.
    // ignore: avoid_returning_this
    return this;
  }

  @override
  ScaleLog<R> copy() => _copyLog(this, ScaleLog<R>._(_range, _interpolate));
}

/// The log scale of a `double` range, with the inline fast forms.
final class _ScaleLogDouble() extends ScaleLog<double> with _FastNumber {
  this : super._(const <double>[0, 1], interp.interpolateNumber);

  @override
  _ScaleLogDouble copy() => _copyLog(this, _ScaleLogDouble());
}

/// log.js:113 `copy(scale, log()).base(scale.base())`.
S _copyLog<S extends ScaleLog<R>, R>(ScaleLog<R> source, S target) {
  target._base = source._base;
  _copyContinuous(source, target)._rescaleLog();
  return target;
}

/// log.js:111 the default export (`scaleLog` of index.js): a log scale of
/// base 10 from the [domain] numbers (`[1, 10]` by default) to the [range]
/// numbers (`[0, 1]` by default).
///
/// ```dart
/// final x = scaleLog(domain: [1, 1000], range: [0, 3]);
/// x(100); // 2.0
/// ```
ScaleLog<double> scaleLog({Iterable<num>? domain, Iterable<num>? range}) =>
    _initRange(
      _ScaleLogDouble(),
      domain,
      range,
      (s, d) => s.domain = d,
      (s, r) => s.range = _numbers(r),
    );

/// A log scale of base 10 from the [domain] numbers (`[1, 10]` by default)
/// to the [range] values of type `R`, with the interpolator factory
/// [interpolate].
// DIVERGES(d3-scale): adapt-scale-typed-api, typed range of any type.
ScaleLog<R> scaleLogOf<R>({
  required Iterable<R> range,
  Iterable<num>? domain,
  InterpolatorFactory<R>? interpolate,
}) {
  final scale = ScaleLog<R>._(
    List<R>.of(range),
    interpolate ?? interp.interpolate<R>,
  );
  if (domain != null) scale.domain = domain;
  return scale;
}
