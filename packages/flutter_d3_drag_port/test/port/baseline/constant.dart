// Original code, not ported from d3-drag: frozen first Dart implementation.

/// Returns a typed constant accessor.
T Function() dragConstant<T>(T value) =>
    () => value;
