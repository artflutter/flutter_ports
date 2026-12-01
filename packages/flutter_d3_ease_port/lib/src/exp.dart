// Ported from d3-ease v3.0.1 src/exp.js (BSD-3-Clause, Mike Bostock).

import 'package:flutter_d3_ease_port/d3_ease.dart';

/// exp.js:3 `expIn`: `2^(10t - 10)`, normalized so that it is exactly 0 at
/// `t = 0` and exactly 1 at `t = 1` ([tpmt]).
@pragma('vm:prefer-inline')
@pragma('dart2js:prefer-inline')
@pragma('wasm:prefer-inline')
double expIn(double t) => tpmt(1 - t);

/// exp.js:7 `expOut`: the reverse of [expIn].
@pragma('vm:prefer-inline')
@pragma('dart2js:prefer-inline')
@pragma('wasm:prefer-inline')
double expOut(double t) => 1 - tpmt(t);

/// exp.js:11 `expInOut`: [expIn] on `[0, 0.5]`, [expOut] on `[0.5, 1]`.
@pragma('vm:prefer-inline')
@pragma('dart2js:prefer-inline')
@pragma('wasm:prefer-inline')
double expInOut(double t) {
  // exp.js:12 `((t *= 2) <= 1 ? tpmt(1 - t) : 2 - tpmt(t - 1)) / 2`.
  final u = t * 2;
  return (u <= 1 ? tpmt(1 - u) : 2 - tpmt(u - 1)) / 2;
}
