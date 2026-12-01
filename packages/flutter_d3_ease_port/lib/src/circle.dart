// Ported from d3-ease v3.0.1 src/circle.js (BSD-3-Clause, Mike Bostock).

import 'dart:math' as math;

/// circle.js:1 `circleIn`: `1 - √(1 - t²)`.
// DIVERGES(d3-ease): platform-ease-math-last-bit, sqrt of dart:math.
@pragma('vm:prefer-inline')
@pragma('dart2js:prefer-inline')
@pragma('wasm:prefer-inline')
double circleIn(double t) => 1 - math.sqrt(1 - t * t);

/// circle.js:5 `circleOut`: the reverse of [circleIn].
@pragma('vm:prefer-inline')
@pragma('dart2js:prefer-inline')
@pragma('wasm:prefer-inline')
double circleOut(double t) {
  // circle.js:6 `Math.sqrt(1 - --t * t)`.
  final v = t - 1;
  return math.sqrt(1 - v * v);
}

/// circle.js:9 `circleInOut`: [circleIn] on `[0, 0.5]`, [circleOut] on
/// `[0.5, 1]`.
@pragma('vm:prefer-inline')
@pragma('dart2js:prefer-inline')
@pragma('wasm:prefer-inline')
double circleInOut(double t) {
  // circle.js:10 `((t *= 2) <= 1 ? 1 - Math.sqrt(1 - t * t)
  // : Math.sqrt(1 - (t -= 2) * t) + 1) / 2`.
  final u = t * 2;
  if (u <= 1) return (1 - math.sqrt(1 - u * u)) / 2;
  final v = u - 2;
  return (math.sqrt(1 - v * v) + 1) / 2;
}
