// Ported from d3-ease v3.0.1 src/sin.js (BSD-3-Clause, Mike Bostock).

import 'dart:math' as math;

/// sin.js:1 `pi`.
const double _pi = math.pi;

/// sin.js:2 `halfPi`.
const double _halfPi = _pi / 2;

/// sin.js:4 `sinIn`: `1 - cos(t·π/2)`, exactly 1 at `t = 1`.
// DIVERGES(d3-ease): platform-ease-math-last-bit, cos and sin of dart:math.
@pragma('vm:prefer-inline')
@pragma('dart2js:prefer-inline')
@pragma('wasm:prefer-inline')
double sinIn(double t) => t == 1 ? 1 : 1 - math.cos(t * _halfPi);

/// sin.js:8 `sinOut`: `sin(t·π/2)`.
@pragma('vm:prefer-inline')
@pragma('dart2js:prefer-inline')
@pragma('wasm:prefer-inline')
double sinOut(double t) => math.sin(t * _halfPi);

/// sin.js:12 `sinInOut`: `(1 - cos(π·t)) / 2`.
@pragma('vm:prefer-inline')
@pragma('dart2js:prefer-inline')
@pragma('wasm:prefer-inline')
double sinInOut(double t) => (1 - math.cos(_pi * t)) / 2;
