// Ported from d3-brush v3.0.0 src/constant.js (ISC, Mike Bostock).

part of 'index.dart';

/// Returns a statically typed accessor that always returns [value].
T Function() brushConstant<T>(T value) =>
    () => value;
