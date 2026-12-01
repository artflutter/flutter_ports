// Ported from d3-transition v3.0.1 src/selection/transition.js (ISC, Mike Bostock).

part of '../transition/index.dart';

/// selection/transition.js:6 `defaultTiming`: a delay of 0, a duration of
/// 250 ms and `easeCubicInOut`. The time is `now()` of the creation.
_Timing _defaultTiming() =>
    (time: now(), delay: 0, duration: 250, ease: easeCubicInOut);

/// selection/transition.js:13 `inherit(node, id)`: the schedule [id] of
/// [node] or of its nearest parent.
_Timing _inherit(Object node, int id, TransitionParentOf? parentOf) {
  Object? current = node;
  while (true) {
    final schedule = _tableOf(current!)?.byId(id);
    if (schedule != null) {
      return (
        time: schedule.time,
        delay: schedule.delay,
        duration: schedule.duration,
        ease: schedule.ease,
      );
    }
    current = parentOf?.call(current);
    if (current == null) throw StateError('transition $id not found');
  }
}

/// selection/transition.js:23 `selection.transition(name)`: a new
/// transition of [targets] with the name [name].
///
/// Each target that is not null gets a schedule with the default timing.
/// A target can be any Dart object; a [TransitionTarget] finds its
/// schedules faster.
D3Transition<T> transition<T>(Iterable<T> targets, {String? name}) {
  final id = _newId();
  final timing = _defaultTiming();
  final group = List<T>.unmodifiable(targets);
  for (var i = 0, n = group.length; i < n; ++i) {
    final node = group[i];
    if (node != null) _schedule(node, node, name, id, i, group, timing);
  }
  return D3Transition<T>._(group, name, id);
}

/// selection/transition.js:27 `selection.transition(transition)`: the
/// transition [source] on [targets], with its id and its name.
///
/// A target with no schedule of [source] gets a schedule with the timing of
/// the schedule of its nearest parent ([parentOf]). It throws a
/// [StateError] when no parent has one.
D3Transition<T> transitionFrom<T>(
  Iterable<T> targets,
  D3Transition<Object?> source, {
  TransitionParentOf? parentOf,
}) {
  final id = source.id;
  final name = source.name;
  final group = List<T>.unmodifiable(targets);
  for (var i = 0, n = group.length; i < n; ++i) {
    final node = group[i];
    if (node != null) {
      _schedule(node, node, name, id, i, group, _inherit(node, id, parentOf));
    }
  }
  return D3Transition<T>._(group, name, id);
}
