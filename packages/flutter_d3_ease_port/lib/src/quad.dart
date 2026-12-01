// Ported from d3-ease v3.0.1 src/quad.js (BSD-3-Clause, Mike Bostock).

/// quad.js:1 `quadIn`: `t²`.
@pragma('vm:prefer-inline')
@pragma('dart2js:prefer-inline')
@pragma('wasm:prefer-inline')
double quadIn(double t) => t * t;

/// quad.js:5 `quadOut`: the reverse of [quadIn].
@pragma('vm:prefer-inline')
@pragma('dart2js:prefer-inline')
@pragma('wasm:prefer-inline')
double quadOut(double t) => t * (2 - t);

/// quad.js:9 `quadInOut`: [quadIn] on `[0, 0.5]`, [quadOut] on `[0.5, 1]`.
@pragma('vm:prefer-inline')
@pragma('dart2js:prefer-inline')
@pragma('wasm:prefer-inline')
double quadInOut(double t) {
  // quad.js:10 `((t *= 2) <= 1 ? t * t : --t * (2 - t) + 1) / 2`.
  final u = t * 2;
  if (u <= 1) return u * u / 2;
  final v = u - 1;
  return (v * (2 - v) + 1) / 2;
}
