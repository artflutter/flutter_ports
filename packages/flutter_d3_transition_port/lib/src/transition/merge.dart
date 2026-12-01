// Ported from d3-transition v3.0.1 src/transition/merge.js (ISC, Mike Bostock).

part of 'index.dart';

/// merge.js:3 the default export: each null target of [transition] takes
/// the target of [other] at its index.
D3Transition<T> _merge<T>(D3Transition<T> transition, D3Transition<T> other) {
  if (other.id != transition.id) {
    throw ArgumentError('the transitions have different ids');
  }
  final group0 = transition._group;
  final group1 = other._group;
  final merge = <T>[
    for (var i = 0, n = group0.length; i < n; ++i)
      if (i < group1.length) group0[i] ?? group1[i] else group0[i],
  ];
  return D3Transition<T>._(
    List<T>.unmodifiable(merge),
    transition.name,
    transition.id,
  );
}
