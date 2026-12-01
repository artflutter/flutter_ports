// Ported from d3-drag v3.0.0 src/constant.js (ISC, Mike Bostock).

/// Returns a typed constant accessor.
T Function() dragConstant<T>(T value) =>
    () => value;
