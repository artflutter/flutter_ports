// Ported from d3-ease v3.0.1 src/cubic.js (BSD-3-Clause, Mike Bostock).

/// cubic.js:1 `cubicIn`: `t³`.
@pragma('vm:prefer-inline')
@pragma('dart2js:prefer-inline')
@pragma('wasm:prefer-inline')
double cubicIn(double t) => t * t * t;

/// cubic.js:5 `cubicOut`: the reverse of [cubicIn].
@pragma('vm:prefer-inline')
@pragma('dart2js:prefer-inline')
@pragma('wasm:prefer-inline')
double cubicOut(double t) {
  // cubic.js:6 `--t * t * t + 1`.
  final v = t - 1;
  return v * v * v + 1;
}

/// cubic.js:9 `cubicInOut`: [cubicIn] on `[0, 0.5]`, [cubicOut] on
/// `[0.5, 1]`.
@pragma('vm:prefer-inline')
@pragma('dart2js:prefer-inline')
@pragma('wasm:prefer-inline')
double cubicInOut(double t) {
  // cubic.js:10 `((t *= 2) <= 1 ? t * t * t : (t -= 2) * t * t + 2) / 2`.
  final u = t * 2;
  if (u <= 1) return u * u * u / 2;
  final v = u - 2;
  return (v * v * v + 2) / 2;
}
