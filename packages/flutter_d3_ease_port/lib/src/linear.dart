// Ported from d3-ease v3.0.1 src/linear.js (BSD-3-Clause, Mike Bostock).

/// linear.js:1 `linear`: the identity, `t`.
///
/// Upstream coerces `t` with `+t`. A Dart `double` needs no coercion.
// DIVERGES(d3-ease): adapt-ease-typed-api, a double t needs no +t.
@pragma('vm:prefer-inline')
@pragma('dart2js:prefer-inline')
@pragma('wasm:prefer-inline')
double linear(double t) => t;
