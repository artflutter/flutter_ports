// Original code, not ported from d3-brush: frozen allocating baseline.

part of 'index.dart';

/// Returns a statically typed accessor that always returns [value].
T Function() brushConstant<T>(T value) =>
    () => value;
