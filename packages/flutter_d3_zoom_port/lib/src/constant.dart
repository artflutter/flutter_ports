// Ported from d3-zoom v3.0.0 src/constant.js (ISC, Mike Bostock).

part of 'index.dart';

/// constant.js:1 `x => () => x`: returns a zero-argument function that always
/// produces [x].
T Function() _constant<T>(T x) =>
    () => x;
