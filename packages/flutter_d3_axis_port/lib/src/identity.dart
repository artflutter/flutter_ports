// Ported from d3-axis v3.0.0 src/identity.js (ISC, Mike Bostock).

/// Port of `src/identity.js` of d3-axis 3.0.0: the typed identity function.
library;

/// `identity.js:1` returns [x] unchanged.
///
/// Named `axisIdentity` so the `flutter_d3_port` bundle can export every
/// module without colliding with `d3-interpolate`'s `identity` transform
/// (ADR 0011).
// DIVERGES(d3-axis): adapt-axis-typed-api, generic typed axisIdentity function.
@pragma('vm:prefer-inline')
@pragma('dart2js:prefer-inline')
@pragma('wasm:prefer-inline')
T axisIdentity<T>(T x) => x;
