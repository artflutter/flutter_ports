// Ported from d3-transition v3.0.1 src/transition/on.js (ISC, Mike Bostock).

part of 'index.dart';

final RegExp _space = RegExp(r'\s+');

/// on.js:3 `start(name)`: whether each typename of [name] is `start`, or has
/// no type.
bool _start(String name) {
  for (var t in name.trim().split(_space)) {
    final i = t.indexOf('.');
    if (i >= 0) t = t.substring(0, i);
    if (t.isNotEmpty && t != 'start') return false;
  }
  return true;
}

/// on.js:11 `onFunction(id, name, listener)`: a start listener needs a
/// schedule that is not scheduled yet; another one, a schedule that does not
/// run yet.
D3Transition<T> _on<T>(
  D3Transition<T> transition,
  String name,
  TransitionListener<T>? listener,
) {
  final id = transition.id;
  final start = _start(name);
  Dispatch<TransitionEvent<T>>? on0;
  late Dispatch<TransitionEvent<T>> on1;
  var first = true;
  for (final node in transition._group) {
    if (node == null) continue;
    final schedule = start ? _init<T>(node, id) : _set<T>(node, id);
    final on = schedule.on;

    // If this node shared a dispatch with the previous node, just assign the
    // updated shared dispatch and we’re done! Otherwise, copy-on-write.
    if (first || !identical(on, on0)) {
      first = false;
      on0 = on;
      on1 = (on?.copy() ?? Dispatch<TransitionEvent<T>>(_eventTypes))
        ..on(name, listener);
    }

    schedule.on = on1;
  }
  return transition;
}
