// Ported from d3-selection v3.0.0 src/constant.js (ISC, Mike Bostock).

/// Returns a function that always returns [x].
///
/// Ported from `constant` in `d3-selection/src/constant.js:1-5`.
T Function() constant<T>(T x) =>
    () => x;
