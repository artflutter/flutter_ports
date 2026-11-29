// Ported from d3-scale v4.0.2 src/continuous.js (ISC, Mike Bostock).

part of 'index.dart';

/// An interpolator: the value of a range at the parameter [t], where `0`
/// gives the start of the range and `1` its end.
typedef Interpolator<R> = R Function(double t);

/// An interpolator factory: the interpolator from the range value [a] to the
/// range value [b] (the `interpolate` of a continuous scale).
typedef InterpolatorFactory<R> = Interpolator<R> Function(R a, R b);

const int _kIdentity = 0;
const int _kLog = 1;
const int _kExp = 2;
const int _kLogn = 3;
const int _kExpn = 4;
const int _kSqrt = 5;
const int _kSquare = 6;
const int _kPow = 7;
const int _kSymlog = 8;
const int _kSymexp = 9;

/// A transform of a continuous, sequential or diverging scale: the
/// functions `identity` (continuous.js:7), `transformLog`, `transformExp`,
/// `transformLogn`, `transformExpn` (log.js:4-18), `transformSqrt`,
/// `transformSquare`, `transformPow(exponent)` (pow.js:4-18) and
/// `transformSymlog(c)`, `transformSymexp(c)` (symlog.js:4-14).
///
/// Upstream passes closures; the port passes a constant of a closed set, so
/// the hot paths switch on its kind with no closure call.
// DIVERGES(d3-scale): adapt-scale-fast-forms, transform kinds, not closures.
// The kinds pow and symlog carry a parameter, so the class is not an enum.
// ignore: use_enums
final class const _Transform(final int _kind, [final double _p = 0]) {
  static const _Transform identity = _Transform(_kIdentity);
  static const _Transform log = _Transform(_kLog);
  static const _Transform exp = _Transform(_kExp);
  static const _Transform logn = _Transform(_kLogn);
  static const _Transform expn = _Transform(_kExpn);
  static const _Transform sqrt = _Transform(_kSqrt);
  static const _Transform square = _Transform(_kSquare);

  @pragma('vm:prefer-inline')
  @pragma('dart2js:prefer-inline')
  @pragma('wasm:prefer-inline')
  double apply(double x) {
    switch (_kind) {
      case _kIdentity:
        return x;
      case _kLog:
        return math.log(x);
      case _kExp:
        return math.exp(x);
      case _kLogn:
        return -math.log(-x);
      case _kExpn:
        return -math.exp(-x);
      case _kSqrt:
        return x < 0 ? -math.sqrt(-x) : math.sqrt(x);
      case _kSquare:
        return x < 0 ? -x * x : x * x;
      case _kPow:
        return x < 0 ? -_jsPow(-x, _p) : _jsPow(x, _p);
      case _kSymlog:
        final y = _p == 1 ? x.abs() : (x / _p).abs();
        final r = _log1pNonNeg(y);
        return x < 0 ? -r : (x > 0 ? r : x);
      case _kSymexp:
        final r = _expm1(x.abs()) * _p;
        return x < 0 ? -r : (x > 0 ? r : x);
    }
    return x;
  }
}

/// continuous.js:13 `normalize(a, b)`: the function from a domain value `x`
/// in [a, b] to its parameter in [0, 1]; a degenerate domain gives 0.5 (or
/// NaN for a NaN extent).
double Function(double) _normalize(double a, double b) {
  final d = b - a;
  return d != 0 && !d.isNaN
      ? (x) => (x - a) / d
      : _constant(d.isNaN ? double.nan : 0.5);
}

/// continuous.js:26 `bimap(domain, range, interpolate)`: the map of a domain
/// and a range of two values each.
Interpolator<R> _bimap<R>(
  List<double> domain,
  List<R> range,
  InterpolatorFactory<R> interpolate,
) {
  final d0 = _at(domain, 0);
  final d1 = _at(domain, 1);
  final double Function(double) n;
  final Interpolator<R> i;
  if (d1 < d0) {
    n = _normalize(d1, d0);
    i = interpolate(range[1], range[0]);
  } else {
    n = _normalize(d0, d1);
    i = interpolate(range[0], range[1]);
  }
  return (x) => i(n(x));
}

/// continuous.js:33 `polymap(domain, range, interpolate)`: the piecewise map
/// of a domain and a range of more than two values each.
Interpolator<R> _polymap<R>(
  List<double> domain,
  List<R> range,
  InterpolatorFactory<R> interpolate,
) {
  final j = math.min(domain.length, range.length) - 1;
  var d = domain;
  var r = range;
  // Reverse descending domains.
  if (d[j] < d[0]) {
    d = d.reversed.toList();
    r = r.reversed.toList();
  }
  final df = Float64List.fromList(d);
  final ds = List<double Function(double)>.generate(
    j,
    (i) => _normalize(df[i], df[i + 1]),
  );
  final rs = List<Interpolator<R>>.generate(
    j,
    (i) => interpolate(r[i], r[i + 1]),
  );
  return (x) {
    final i = _bisectRight(df, x, 1, j) - 1;
    return rs[i](ds[i](x));
  };
}

/// [_bimap] of numbers with `interpolateNumber` (the input of `invert`).
double Function(double) _bimapNumber(List<double> domain, List<double> range) {
  final d0 = _at(domain, 0);
  final d1 = _at(domain, 1);
  final r0 = _at(range, 0);
  final r1 = _at(range, 1);
  final double Function(double) n;
  final double Function(double) i;
  if (d1 < d0) {
    n = _normalize(d1, d0);
    i = interp.interpolateNumber(r1, r0);
  } else {
    n = _normalize(d0, d1);
    i = interp.interpolateNumber(r0, r1);
  }
  return (x) => i(n(x));
}

/// [_polymap] of numbers with `interpolateNumber` (the input of `invert`).
double Function(double) _polymapNumber(
  List<double> domain,
  List<double> range,
) => _polymap<double>(domain, range, interp.interpolateNumber);

/// The number of a range value for `invert` (`+value` upstream): a number,
/// the time of a date, else NaN.
double _rangeNumber<R>(R value) {
  if (value is num) return value.toDouble();
  if (value is DateTime) return value.millisecondsSinceEpoch.toDouble();
  return double.nan;
}

/// continuous.js:72 `transformer()`: a continuous scale, the map from a
/// continuous domain of `D` values to a continuous range of `R` values.
///
/// The common base of [ScaleLinear], [ScalePow], [ScaleLog], [ScaleSymlog]
/// (domain values of type `num`) and [ScaleTime] (domain values of type
/// `DateTime`). The domain is stored as numbers (the time of each date).
/// Upstream builds the scale as a closure with function properties; the port
/// is a class with typed getters and setters (D3 ADR 0027 §2).
// DIVERGES(d3-scale): adapt-scale-typed-api, typed class, getters/setters.
abstract final class ContinuousScale<D, R>(
  List<R> range0,
  InterpolatorFactory<R> interpolate0,
) {
  /// Creates the engine of a continuous scale with the range `range0` and
  /// the interpolator factory `interpolate0` (the domain is `[0, 1]`).
  this;

  List<double> _domain = <double>[0, 1];
  List<R> _range = List<R>.of(range0);
  InterpolatorFactory<R> _interpolate = interpolate0;
  bool _clamp = false;

  /// The value of the scale for a NaN input, or `null` when the scale has no
  /// unknown value (upstream `unknown()`, `undefined` by default).
  ///
  /// With no unknown value, a NaN input gives NaN when `R` admits a double,
  /// else an [ArgumentError] (D3 ADR 0027 §4).
  R? unknown;
  _Transform _transform = _Transform.identity;
  _Transform _untransform = _Transform.identity;
  double _clampLo = 0;
  double _clampHi = 1;
  Interpolator<R>? _output;
  double Function(double)? _input;

  // The fast forms of numeric double-range scales (row adapt-scale-fast-forms):
  // -1 = dirty (lazily computed on first call/invert), 0 = generic fallback,
  // 1 = 2-point unclamped identity affine `m * x + b`,
  // 2 = 2-point unclamped identity shifted affine `r0 + (x - d0) * slope`,
  // 3 = 2-point clamped/transformed/rounded/exact division,
  // 4 = polylinear flat Float64List binary search.
  int _fastMode = -1;
  bool _fastRounded = false;
  bool _fastPlain = true;
  double _fd0 = 0;
  double _fdd = 1;
  double _fr0 = 0;
  double _fr1 = 1;
  double _fSlope = 1;
  double _fIntercept = 0;
  // Polylinear flat tables for _fastMode == 4.
  Float64List _polyD = Float64List(0);
  Float64List _polyR = Float64List(0);
  Float64List _polyDd = Float64List(0);
  int _polyJ = 0;
  // Fast invert modes: -1 dirty, 0 generic, 1 affine, 2 shifted affine,
  // 3 general 2-point.
  int _fastInvMode = -1;
  bool _fastInvPlain = true;
  double _fi0 = 0;
  double _fii = 1;
  double _fe0 = 0;
  double _fe1 = 1;
  double _fInvSlope = 1;
  double _fInvIntercept = 0;

  bool get _isDoubleRange => false;

  /// The domain of the scale, a new list (upstream `domain()`).
  ///
  /// The setter copies the given values (upstream `domain(values)`).
  List<D> get domain;
  set domain(Iterable<D> value);

  /// The range of the scale, a new list (upstream `range()`).
  ///
  /// The setter copies the given values and keeps the interpolator factory
  /// (upstream `range(values)`).
  List<R> get range => List<R>.of(_range);
  set range(Iterable<R> value) {
    _range = List<R>.of(value);
    _rescale();
  }

  /// Whether the scale clamps its inputs to the domain and the inputs of
  /// `invert` to the range (upstream `clamp()`; `false` by default).
  bool get clamp => _clamp;
  set clamp(bool value) {
    _clamp = value;
    _rescale();
  }

  /// The interpolator factory of the range (upstream `interpolate()`).
  InterpolatorFactory<R> get interpolate => _interpolate;
  set interpolate(InterpolatorFactory<R> value) {
    _interpolate = value;
    _rescale();
  }

  /// The range value of the domain value [x] (upstream `scale(x)`).
  R call(D x);

  /// The domain value of the range value [y] (upstream `scale.invert(y)`).
  ///
  /// The range values convert to numbers (a number, or the time of a date);
  /// a range of other values gives NaN.
  D invert(num y);

  /// An independent copy of the scale (upstream `scale.copy()`).
  ContinuousScale<D, R> copy();

  /// continuous.js:84 `rescale()`.
  void _rescale() {
    final n = math.min(_domain.length, _range.length);
    if (_clamp) {
      var a = n > 0 ? _domain[0] : double.nan;
      var b = n > 0 ? _domain[n - 1] : double.nan;
      if (a > b) {
        final t = a;
        a = b;
        b = t;
      }
      _clampLo = a;
      _clampHi = b;
    }
    _output = null;
    _input = null;
    _fastMode = -1;
    _fastInvMode = -1;
  }

  /// continuous.js:124 the function that `transformer()` returns: sets the
  /// transform and its inverse, then rescales.
  void _setTransforms(_Transform t, _Transform u) {
    _transform = t;
    _untransform = u;
    _rescale();
  }

  /// continuous.js:19 `clamper(a, b)` applied to [x].
  @pragma('vm:prefer-inline')
  double _clampValue(double x) => math.max(_clampLo, math.min(_clampHi, x));

  /// continuous.js:92 `scale(x)` for the number [x].
  R _apply(double x) {
    if (x.isNaN) return _unknownValue<R>(unknown, x);
    final out = _output ??= _piecewiseOutput();
    return out(_transform.apply(_clamp ? _clampValue(x) : x));
  }

  /// continuous.js:96 `scale.invert(y)` for the number [y].
  double _invertNumber(double y) {
    final input = _input ??= _piecewiseInput();
    final x = _untransform.apply(input(y));
    return _clamp ? _clampValue(x) : x;
  }

  Interpolator<R> _piecewiseOutput() {
    final td = <double>[for (final d in _domain) _transform.apply(d)];
    final n = math.min(td.length, _range.length);
    if (n > 2) return _polymap<R>(td, _range, _interpolate);
    // DIVERGES(d3-scale): adapt-scale-typed-api, no undefined range ends.
    if (_range.length < 2) return (_) => _unknownValue<R>(unknown, null);
    return _bimap<R>(td, _range, _interpolate);
  }

  double Function(double) _piecewiseInput() {
    final rn = <double>[for (final r in _range) _rangeNumber<R>(r)];
    final td = <double>[for (final d in _domain) _transform.apply(d)];
    final n = math.min(td.length, rn.length);
    return n > 2 ? _polymapNumber(rn, td) : _bimapNumber(rn, td);
  }

  /// Lazily computes the fast-path coefficients for numeric `double`-range
  /// scales (row adapt-scale-fast-forms): inline 2-point affine `m * x + b`,
  /// shifted affine `r0 + (x - d0) * slope`, reciprocal `1 / (d1 - d0)`
  /// transformed/clamped/rounded paths, and flat `Float64List` polylinear
  /// search with zero closures.
  // DIVERGES(d3-scale): adapt-scale-fast-forms, lazy inline fast coefficients.
  void _ensureFast() {
    _fastMode = 0;
    _fastInvMode = 0;
    if (_baseline || !_isDoubleRange) return;
    final range = _range as List<double>;
    final n = math.min(_domain.length, range.length);
    if (n < 2) return;
    final Object factory = _interpolate;
    final rounded = identical(factory, interp.interpolateRound);
    if (!rounded && !identical(factory, interp.interpolateNumber)) return;
    final plain = _transform._kind == _kIdentity;

    if (n > 2) {
      final j = n - 1;
      final td = Float64List(n);
      for (var i = 0; i < n; ++i) {
        final v = plain ? _domain[i] : _transform.apply(_domain[i]);
        if (!v.isFinite || !range[i].isFinite) return;
        td[i] = v;
      }
      final tr = Float64List(n);
      if (td[j] < td[0]) {
        for (var i = 0; i < n; ++i) {
          tr[i] = range[j - i];
        }
        for (var i = 0; i < n ~/ 2; ++i) {
          final tmp = td[i];
          td[i] = td[j - i];
          td[j - i] = tmp;
        }
      } else {
        for (var i = 0; i < n; ++i) {
          tr[i] = range[i];
        }
      }
      final dd = Float64List(j);
      for (var i = 0; i < j; ++i) {
        dd[i] = td[i + 1] - td[i];
      }
      _polyD = td;
      _polyR = tr;
      _polyDd = dd;
      _polyJ = j;
      _fastRounded = rounded;
      _fastPlain = plain;
      _fastMode = 4;
      return;
    }

    final d0 = plain ? _domain[0] : _transform.apply(_domain[0]);
    final d1 = plain ? _domain[1] : _transform.apply(_domain[1]);
    final r0 = range[0];
    final r1 = range[1];
    if (!(d0.isFinite && d1.isFinite && r0.isFinite && r1.isFinite)) return;
    if (d0 != d1) {
      final double fd0;
      final double fd1;
      final double fr0;
      final double fr1;
      if (d1 < d0) {
        fd0 = d1;
        fd1 = d0;
        fr0 = r1;
        fr1 = r0;
      } else {
        fd0 = d0;
        fd1 = d1;
        fr0 = r0;
        fr1 = r1;
      }
      final fdd = fd1 - fd0;
      final slope = (fr1 - fr0) / fdd;
      _fd0 = fd0;
      _fdd = fdd;
      _fr0 = fr0;
      _fr1 = fr1;
      _fSlope = slope;
      _fastRounded = rounded;
      _fastPlain = plain;

      if (plain && !rounded && !_clamp && slope.isFinite) {
        final intercept = fr0 - fd0 * slope;
        if (fd0.abs() <= 1000000 &&
            fd1.abs() <= 1000000 &&
            fd0 * slope + intercept == fr0 &&
            fd1 * slope + intercept == fr1) {
          _fIntercept = intercept;
          _fastMode = 1;
        } else if (fr0 + fdd * slope == fr1) {
          _fastMode = 2;
        } else {
          _fastMode = 3;
        }
      } else {
        _fastMode = 3;
      }
    }
    if (r0 != r1) {
      final double fi0;
      final double fi1;
      final double fe0;
      final double fe1;
      if (r1 < r0) {
        fi0 = r1;
        fi1 = r0;
        fe0 = d1;
        fe1 = d0;
      } else {
        fi0 = r0;
        fi1 = r1;
        fe0 = d0;
        fe1 = d1;
      }
      final fii = fi1 - fi0;
      final invSlope = (fe1 - fe0) / fii;
      final invPlain = _untransform._kind == _kIdentity;
      _fi0 = fi0;
      _fii = fii;
      _fe0 = fe0;
      _fe1 = fe1;
      _fInvSlope = invSlope;
      _fastInvPlain = invPlain;
      if (invPlain && !_clamp && invSlope.isFinite) {
        final invIntercept = fe0 - fi0 * invSlope;
        if (fe0.abs() <= 1000000 &&
            fe1.abs() <= 1000000 &&
            fi0 * invSlope + invIntercept == fe0 &&
            fi1 * invSlope + invIntercept == fe1) {
          _fInvIntercept = invIntercept;
          _fastInvMode = 1;
        } else if (fe0 + fii * invSlope == fe1) {
          _fastInvMode = 2;
        } else {
          _fastInvMode = 3;
        }
      } else {
        _fastInvMode = 3;
      }
    }
  }

  /// The fast form of [_apply] for `_fastMode == 3`.
  @pragma('vm:prefer-inline')
  @pragma('wasm:prefer-inline')
  double _fastApply2(double x) {
    var v = x;
    if (_clamp) {
      if (v < _clampLo) {
        v = _clampLo;
      } else if (v > _clampHi) {
        v = _clampHi;
      }
    }
    if (!_fastPlain) v = _transform.apply(v);
    final t = (v - _fd0) / _fdd;
    final y = _fr0 * (1 - t) + _fr1 * t;
    return _fastRounded ? _jsRound(y) : y;
  }

  /// The fast form of [_apply] for `_fastMode == 4` (polylinear numeric).
  @pragma('vm:prefer-inline')
  @pragma('wasm:prefer-inline')
  double _fastPoly(double x) {
    var v = x;
    if (_clamp) {
      if (v < _clampLo) {
        v = _clampLo;
      } else if (v > _clampHi) {
        v = _clampHi;
      }
    }
    if (!_fastPlain) v = _transform.apply(v);
    final i = _bisectRight(_polyD, v, 1, _polyJ) - 1;
    final dd = _polyDd[i];
    final t = dd != 0 ? (v - _polyD[i]) / dd : 0.5;
    final y = _polyR[i] * (1 - t) + _polyR[i + 1] * t;
    return _fastRounded ? _jsRound(y) : y;
  }

  /// The fast form of [_invertNumber] for `_fastInvMode == 3`.
  @pragma('vm:prefer-inline')
  @pragma('wasm:prefer-inline')
  double _fastInvert2(double y) {
    final t = (y - _fi0) / _fii;
    var x = _fe0 * (1 - t) + _fe1 * t;
    if (!_fastInvPlain) x = _untransform.apply(x);
    if (_clamp) {
      if (x < _clampLo) return _clampLo;
      if (x > _clampHi) return _clampHi;
    }
    return x;
  }
}

/// The number domain of the continuous scales of numbers ([ScaleLinear],
/// [ScalePow], [ScaleLog], [ScaleSymlog]).
base mixin _NumericDomain<R> on ContinuousScale<num, R> {
  @override
  List<double> get domain => List<double>.of(_domain);

  @override
  set domain(Iterable<num> value) {
    _domain = _numbers(value);
    _rescale();
  }

  @override
  R call(num x) => _apply(x.toDouble());

  @override
  double invert(num y) => _invertNumber(y.toDouble());
}

/// The fast forms of a continuous scale of numbers with a `double` range
/// (row adapt-scale-fast-forms): the scales that [scaleLinear],
/// [scalePow], [scaleSqrt], [scaleLog] and [scaleSymlog] return.
// DIVERGES(d3-scale): adapt-scale-fast-forms, inline double fast paths.
base mixin _FastNumber on ContinuousScale<num, double> {
  @override
  bool get _isDoubleRange => true;

  @pragma('vm:prefer-inline')
  @pragma('wasm:prefer-inline')
  @override
  double call(num x) {
    final v = x.toDouble();
    var mode = _fastMode;
    if (mode == 1) {
      final u = unknown;
      if (u != null && v.isNaN) return u;
      return v * _fSlope + _fIntercept;
    }
    if (mode == 2) {
      final u = unknown;
      if (u != null && v.isNaN) return u;
      return _fr0 + (v - _fd0) * _fSlope;
    }
    if (mode < 0) {
      _ensureFast();
      mode = _fastMode;
      if (mode == 1) {
        final u = unknown;
        if (u != null && v.isNaN) return u;
        return v * _fSlope + _fIntercept;
      }
      if (mode == 2) {
        final u = unknown;
        if (u != null && v.isNaN) return u;
        return _fr0 + (v - _fd0) * _fSlope;
      }
    }
    if (mode != 0) {
      if (v.isNaN) return unknown ?? double.nan;
      return mode == 4 ? _fastPoly(v) : _fastApply2(v);
    }
    return _apply(v);
  }

  @pragma('vm:prefer-inline')
  @pragma('wasm:prefer-inline')
  @override
  double invert(num y) {
    final v = y.toDouble();
    var mode = _fastInvMode;
    if (mode == 1) return v * _fInvSlope + _fInvIntercept;
    if (mode == 2) return _fe0 + (v - _fi0) * _fInvSlope;
    if (mode < 0) {
      _ensureFast();
      mode = _fastInvMode;
      if (mode == 1) return v * _fInvSlope + _fInvIntercept;
      if (mode == 2) return _fe0 + (v - _fi0) * _fInvSlope;
    }
    return mode != 0 ? _fastInvert2(v) : _invertNumber(v);
  }
}

/// continuous.js:61 `copy(source, target)`: copies the domain, the range,
/// the interpolator factory, the clamping and the unknown value of [source]
/// to [target], then rescales [target].
S _copyContinuous<S extends ContinuousScale<D, R>, D, R>(
  ContinuousScale<D, R> source,
  S target,
) {
  target
    .._domain = List<double>.of(source._domain)
    .._range = List<R>.of(source._range)
    .._interpolate = source._interpolate
    .._clamp = source._clamp
    ..unknown = source.unknown
    .._rescale();
  return target;
}

/// continuous.js:104 `rangeRound(range)` of the continuous scales of a
/// `double` range: sets the range and the interpolator factory
/// `interpolateRound`.
///
/// Upstream defines it on each continuous scale; the rounded interpolator
/// takes numbers, so the typed method is an extension of the scales of a
/// `double` range.
// DIVERGES(d3-scale): adapt-scale-typed-api, extension of double ranges.
extension ContinuousRangeRound<S extends ContinuousScale<Object, double>> on S {
  /// Sets the range to [range] and the interpolator factory to
  /// `interpolateRound`, and returns this scale (upstream
  /// `scale.rangeRound(range)`).
  S rangeRound(Iterable<num> range) {
    _range = _numbers(range);
    _interpolate = interp.interpolateRound;
    _rescale();
    return this;
  }
}
