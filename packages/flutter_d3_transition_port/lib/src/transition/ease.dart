// Ported from d3-transition v3.0.1 src/transition/ease.js (ISC, Mike Bostock).

part of 'index.dart';

/// ease.js:3 `easeConstant(id, value)`. The type of [value] replaces the
/// check `typeof value !== "function"`.
D3Transition<T> _easeConstant<T>(
  D3Transition<T> transition,
  EaseFunction value,
) {
  final id = transition.id;
  for (final node in transition._group) {
    if (node != null) _set<T>(node, id).ease = value;
  }
  return transition;
}
