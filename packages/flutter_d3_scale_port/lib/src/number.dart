// Ported from d3-scale v4.0.2 src/number.js (ISC, Mike Bostock).

part of 'index.dart';

/// number.js:1 the default export: `+x`, the number of a domain value.
///
/// The typed domains take numbers, so the coercion is `toDouble()`.
// DIVERGES(d3-scale): adapt-scale-typed-api, typed num instead of +x.
@pragma('vm:prefer-inline')
double _number(num x) => x.toDouble();

/// The list of the numbers of [values], growable (`Array.from(_, number)`).
List<double> _numbers(Iterable<num> values) => <double>[
  for (final v in values) _number(v),
];
