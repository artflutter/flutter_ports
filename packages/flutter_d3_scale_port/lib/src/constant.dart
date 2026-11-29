// Ported from d3-scale v4.0.2 src/constant.js (ISC, Mike Bostock).

part of 'index.dart';

/// constant.js:1 the default export: the function of one number that returns
/// [x], the degenerate `normalize` of continuous.js.
double Function(double) _constant(double x) =>
    (_) => x;
