// Ported from d3-ease v3.0.1 src/math.js (BSD-3-Clause, Mike Bostock).

import 'dart:math' as math;

/// math.js:2 `tpmt`: two power minus ten times [x], scaled to `[0, 1]`.
///
/// `tpmt(0)` is exactly 1 and `tpmt(1)` is exactly 0: the offset `2^-10`
/// and the scale `1 / (1 - 2^-10)` are the upstream constants, so the
/// exponential easings start and end exactly at 0 and 1.
// DIVERGES(d3-ease): platform-ease-math-last-bit, pow of dart:math.
@pragma('vm:prefer-inline')
@pragma('dart2js:prefer-inline')
@pragma('wasm:prefer-inline')
double tpmt(double x) =>
    (math.pow(2.0, -10 * x).toDouble() - 0.0009765625) * 1.0009775171065494;
