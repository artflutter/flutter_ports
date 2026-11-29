// Original code, not ported from d3-scale: the number helpers of the port.

part of 'index.dart';

/// Whether the build turns off the fast forms of row adapt-scale-fast-forms
/// (`--define=d3_scale.baseline=true`), for the baseline columns of
/// `doc/performance.md`. The released builds keep the fast forms.
const bool _baseline = bool.fromEnvironment('d3_scale.baseline');

/// `Math.round(x)`: the whole number nearest to [x], where a half rounds
/// toward positive infinity (`-2.5` gives `-2`, `-0.5` gives `-0.0`).
///
/// [double.roundToDouble] rounds a half away from zero, so a negative half
/// takes the whole number above.
@pragma('vm:prefer-inline')
@pragma('dart2js:prefer-inline')
double _jsRound(double x) {
  final r = x.roundToDouble();
  return r - x == -0.5 ? -(-r - 1) : r;
}

/// `Math.pow(x, y)`: [math.pow] with the ECMAScript results for a NaN
/// exponent and for `(±1) ** ±Infinity` (NaN, where C `pow` gives 1).
@pragma('vm:prefer-inline')
double _jsPow(double x, double y) {
  if (y.isNaN) return double.nan;
  if (y.isInfinite && x.abs() == 1) return double.nan;
  return math.pow(x, y).toDouble();
}

/// The exact powers of ten `1e-330` to `1e330`, as `+("1e" + k)` parses
/// them (each is the correctly rounded double of the decimal text).
final Float64List _pow10Table = () {
  final table = Float64List(661);
  for (var k = -330; k <= 330; ++k) {
    table[k + 330] = double.parse('1e$k');
  }
  return table;
}();

/// log.js:20 `pow10(x)`: `isFinite(x) ? +("1e" + x) : x < 0 ? 0 : x`.
///
/// The text `"1e" + x` parses for a whole number `x` only: a fraction (or a
/// number of 1e21 and more, whose text has an exponent) gives NaN, as the
/// parse of `"1e1.5"` does.
double _pow10(double x) {
  if (!x.isFinite) return x.isNaN ? x : (x < 0 ? 0.0 : x);
  if (x != x.truncateToDouble() || x.abs() >= 1e21) return double.nan;
  if (x < -330) return 0;
  if (x > 330) return double.infinity;
  return _pow10Table[x.toInt() + 330];
}

/// `Math.log10(x)`, exact for the powers of ten.
///
/// Dart has no `log10`: `log(x) / ln10` gives `2.9999999999999996` for 1000,
/// and the floor of the logarithm decides the log ticks. Thus an exact power
/// of ten gives its exponent; another value is within one ulp of
/// `Math.log10`.
double _log10(double x) {
  final e = math.log(x) * math.log10e;
  if (!e.isFinite) return e;
  final r = e.roundToDouble();
  return r.abs() <= 330 && x == _pow10Table[r.toInt() + 330] ? r : e;
}

/// `Math.log2(x)`, exact for the powers of two.
double _log2(double x) {
  final e = math.log(x) * math.log2e;
  if (!e.isFinite) return e;
  final r = e.roundToDouble();
  return r.abs() <= 1074 && x == math.pow(2.0, r) ? r : e;
}

/// Fast `ln(1 + y)` for non-negative [y] (used by symlog).
@pragma('vm:prefer-inline')
@pragma('dart2js:prefer-inline')
@pragma('wasm:prefer-inline')
double _log1pNonNeg(double y) {
  if (y == 0 || y == double.infinity) return y;
  final u = 1.0 + y;
  if (u == 1.0) return y;
  final d = u - 1.0;
  return d == y ? math.log(u) : math.log(u) * (y / d);
}

/// `Math.expm1(x)`: `e ** x - 1`, accurate for a small [x] (Kahan's form).
double _expm1(double x) {
  if (x.isNaN || x == 0) return x;
  if (x == double.infinity) return x;
  if (x == double.negativeInfinity) return -1;
  final u = math.exp(x);
  if (u == 1.0) return x;
  final um1 = u - 1.0;
  if (um1 == -1.0) return -1;
  if (u.isInfinite) return u;
  return um1 * (x / math.log(u));
}

/// `Math.sign(x)` (with `-0.0` and NaN as they are).
@pragma('vm:prefer-inline')
double _sign(double x) => x.sign;

/// The item [i] of [list], or NaN past its end (a JS read of a missing
/// index gives `undefined`, which a numeric context reads as NaN).
@pragma('vm:prefer-inline')
double _at(List<double> list, int i) =>
    i >= 0 && i < list.length ? list[i] : double.nan;

/// `bisectRight(a, x, lo, hi)` of d3-array for numbers, inline over an unboxed
/// [Float64List]: the index after the items of `a[lo..hi)` at most [x]; a NaN
/// [x] gives [hi], as the `compare(x, x) !== 0` test of the d3-array bisector
/// does.
@pragma('vm:prefer-inline')
@pragma('dart2js:prefer-inline')
@pragma('wasm:prefer-inline')
int _bisectRight(Float64List a, double x, int lo, int hi) {
  var l = lo;
  var h = hi;
  if (l >= h) return l;
  if (x.isNaN) return h;
  while (l < h) {
    final mid = (l + h) >>> 1;
    if (a[mid] <= x) {
      l = mid + 1;
    } else {
      h = mid;
    }
  }
  return l;
}

/// The value of an unknown input, or of an output that the range cannot
/// give, for a scale with no unknown value set (D3 ADR 0027 §4).
///
/// [unknown] when it is of type [R] (a set value, or `null` for a nullable
/// [R]); else NaN when [R] admits a double (`double`, `num`, `Object`); else
/// an [ArgumentError], where upstream returns `undefined`.
R _unknownValue<R>(R? unknown, Object? input) {
  if (unknown is R) return unknown;
  if (double.nan case final R nan) return nan;
  throw ArgumentError.value(
    input,
    'x',
    'the input has no value in the range and the scale has no unknown value; '
        'set unknown to choose the value of such an input',
  );
}
