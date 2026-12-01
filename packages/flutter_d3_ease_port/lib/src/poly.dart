// Ported from d3-ease v3.0.1 src/poly.js (BSD-3-Clause, Mike Bostock).
// DIVERGES(d3-ease): adapt-ease-callable-classes, D3 ADR 0031.

import 'dart:math' as math;

import 'package:flutter_d3_ease_port/d3_ease.dart';

/// The largest exponent of the multiplication path of [_power].
const int _maxIntExponent = 32;

/// The whole exponent of the multiplication path of [_power] for [e], or -1.
int _intExponent(double e) =>
    e >= 0 && e <= _maxIntExponent && e == e.truncateToDouble()
    ? e.toInt()
    : -1;

/// `Math.pow(x, e)` of poly.js: by multiplication for a whole exponent [n]
/// in `[0, 32]`, else `math.pow`.
///
/// The square-and-multiply product can differ from `pow` in the last bits
/// (at most a few units in the last place); the endpoints 0 and 1 and the
/// special values (NaN, ±0, ±Infinity) give the `pow` results.
// DIVERGES(d3-ease): adapt-ease-fast-forms, whole exponents multiply.
@pragma('vm:prefer-inline')
@pragma('dart2js:prefer-inline')
@pragma('wasm:prefer-inline')
double _power(double x, double e, int n) {
  // The unrolled forms of the loop of [_powerLoop], with the same products.
  if (n == 3) return x * x * x;
  if (n == 2) return x * x;
  if (n == 4) {
    final x2 = x * x;
    return x2 * x2;
  }
  return _powerLoop(x, e, n);
}

/// The rare paths of [_power]: `math.pow` and the loop. On the VM and with
/// dart2wasm they stay out of line so that [_power] inlines; dart2js inlines
/// them, because a call costs more than the branch on the JS engines.
@pragma('vm:never-inline')
@pragma('dart2js:prefer-inline')
@pragma('wasm:never-inline')
double _powerLoop(double x, double e, int n) {
  if (n < 0) return math.pow(x, e).toDouble();
  var result = 1.0;
  var base = x;
  var k = n;
  while (k > 0) {
    if (k & 1 != 0) result *= base;
    k >>= 1;
    if (k > 0) base *= base;
  }
  return result;
}

/// The polynomial easings [EasePolyIn], [EasePolyOut] and [EasePolyInOut],
/// with the exponent of their creation (3 by default).
///
/// ```dart
/// easePolyIn(0.5); // 0.125
/// easePolyInOut.exponent(4)(0.25); // 0.0078125
/// ```
sealed class const EasePoly() implements Ease {
  /// poly.js:12 `polyIn.exponent = custom`: an easing of the same kind with
  /// the exponent [e].
  EasePoly exponent(num e);
}

/// poly.js:3 `polyIn`: `t^e`.
final class const EasePolyIn._(final double _e, final int _n) extends EasePoly {
  @override
  @pragma('vm:prefer-inline')
  @pragma('dart2js:prefer-inline')
  @pragma('wasm:prefer-inline')
  double call(double t) => _power(t, _e, _n);

  @override
  EasePolyIn exponent(num e) {
    final d = e.toDouble();
    return EasePolyIn._(d, _intExponent(d));
  }
}

/// poly.js:17 `polyOut`: `1 - (1 - t)^e`.
final class const EasePolyOut._(final double _e, final int _n)
    extends EasePoly {
  @override
  @pragma('vm:prefer-inline')
  @pragma('dart2js:prefer-inline')
  @pragma('wasm:prefer-inline')
  double call(double t) => 1 - _power(1 - t, _e, _n);

  @override
  EasePolyOut exponent(num e) {
    final d = e.toDouble();
    return EasePolyOut._(d, _intExponent(d));
  }
}

/// poly.js:31 `polyInOut`: [EasePolyIn] on `[0, 0.5]`, [EasePolyOut] on
/// `[0.5, 1]`.
final class const EasePolyInOut._(final double _e, final int _n)
    extends EasePoly {
  @override
  @pragma('vm:prefer-inline')
  @pragma('dart2js:prefer-inline')
  @pragma('wasm:prefer-inline')
  double call(double t) {
    // poly.js:35 `((t *= 2) <= 1 ? Math.pow(t, e) : 2 - Math.pow(2 - t, e))
    // / 2`.
    final u = t * 2;
    return (u <= 1 ? _power(u, _e, _n) : 2 - _power(2 - u, _e, _n)) / 2;
  }

  @override
  EasePolyInOut exponent(num e) {
    final d = e.toDouble();
    return EasePolyInOut._(d, _intExponent(d));
  }
}

/// poly.js:3 `polyIn` with the default exponent 3 (poly.js:1).
const EasePolyIn polyIn = EasePolyIn._(3, 3);

/// poly.js:17 `polyOut` with the default exponent 3.
const EasePolyOut polyOut = EasePolyOut._(3, 3);

/// poly.js:31 `polyInOut` with the default exponent 3.
const EasePolyInOut polyInOut = EasePolyInOut._(3, 3);
