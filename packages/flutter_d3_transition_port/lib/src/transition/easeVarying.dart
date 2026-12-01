// Ported from d3-transition v3.0.1 src/transition/easeVarying.js (ISC, Mike Bostock).

part of 'index.dart';

/// easeVarying.js:3 `easeVarying(id, value)`: the factory runs first, then
/// the schedule takes its easing.
D3Transition<T> _easeVarying<T>(
  D3Transition<T> transition,
  TransitionValue<T, EaseFunction> value,
) {
  final id = transition.id;
  final group = transition._group;
  for (var i = 0, n = group.length; i < n; ++i) {
    final node = group[i];
    if (node != null) {
      final v = value(node, i, group);
      _set<T>(node, id).ease = v;
    }
  }
  return transition;
}
