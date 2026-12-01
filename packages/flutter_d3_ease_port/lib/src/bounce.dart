// Ported from d3-ease v3.0.1 src/bounce.js (BSD-3-Clause, Mike Bostock).

const double _b1 = 4 / 11;
const double _b2 = 6 / 11;
const double _b3 = 8 / 11;
const double _b4 = 3 / 4;
const double _b5 = 9 / 11;
const double _b6 = 10 / 11;
const double _b7 = 15 / 16;
const double _b8 = 21 / 22;
const double _b9 = 63 / 64;
const double _b0 = 1 / _b1 / _b1;

/// bounce.js:12 `bounceIn`: the reverse of [bounceOut].
@pragma('vm:prefer-inline')
@pragma('dart2js:prefer-inline')
@pragma('wasm:prefer-inline')
double bounceIn(double t) => 1 - bounceOut(1 - t);

/// bounce.js:16 `bounceOut`: a bouncing ball that comes to rest at 1.
@pragma('vm:prefer-inline')
@pragma('dart2js:prefer-inline')
@pragma('wasm:prefer-inline')
double bounceOut(double t) {
  // bounce.js:17 `b0 * (t -= b2) * t + b4` and the two other arcs: the
  // product is `(b0 * v) * v`, in the upstream order.
  if (t < _b1) return _b0 * t * t;
  if (t < _b3) {
    final v = t - _b2;
    return _b0 * v * v + _b4;
  }
  if (t < _b6) {
    final v = t - _b5;
    return _b0 * v * v + _b7;
  }
  final v = t - _b8;
  return _b0 * v * v + _b9;
}

/// bounce.js:20 `bounceInOut`: [bounceIn] on `[0, 0.5]`, [bounceOut] on
/// `[0.5, 1]`.
@pragma('vm:prefer-inline')
@pragma('dart2js:prefer-inline')
@pragma('wasm:prefer-inline')
double bounceInOut(double t) {
  final u = t * 2;
  return (u <= 1 ? 1 - bounceOut(1 - u) : bounceOut(u - 1) + 1) / 2;
}
