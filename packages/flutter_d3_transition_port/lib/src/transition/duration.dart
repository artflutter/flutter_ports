// Ported from d3-transition v3.0.1 src/transition/duration.js (ISC, Mike Bostock).

part of 'index.dart';

/// duration.js:3 `durationFunction(id, value)`.
D3Transition<T> _durationFunction<T>(
  D3Transition<T> transition,
  TransitionValue<T, double> value,
) {
  final id = transition.id;
  final group = transition._group;
  for (var i = 0, n = group.length; i < n; ++i) {
    final node = group[i];
    if (node != null) _set<T>(node, id).duration = value(node, i, group);
  }
  return transition;
}

/// duration.js:9 `durationConstant(id, value)`.
D3Transition<T> _durationConstant<T>(D3Transition<T> transition, double value) {
  final id = transition.id;
  for (final node in transition._group) {
    if (node != null) _set<T>(node, id).duration = value;
  }
  return transition;
}
