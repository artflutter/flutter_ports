// Ported from d3-transition v3.0.1 src/transition/delay.js (ISC, Mike Bostock).

part of 'index.dart';

/// delay.js:3 `delayFunction(id, value)`.
D3Transition<T> _delayFunction<T>(
  D3Transition<T> transition,
  TransitionValue<T, double> value,
) {
  final id = transition.id;
  final group = transition._group;
  for (var i = 0, n = group.length; i < n; ++i) {
    final node = group[i];
    if (node != null) _init<T>(node, id).delay = value(node, i, group);
  }
  return transition;
}

/// delay.js:9 `delayConstant(id, value)`.
D3Transition<T> _delayConstant<T>(D3Transition<T> transition, double value) {
  final id = transition.id;
  for (final node in transition._group) {
    if (node != null) _init<T>(node, id).delay = value;
  }
  return transition;
}
