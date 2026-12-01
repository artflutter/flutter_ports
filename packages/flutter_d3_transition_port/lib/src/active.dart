// Ported from d3-transition v3.0.1 src/active.js (ISC, Mike Bostock).

part of 'transition/index.dart';

/// active.js:6 the default export: the active transition of [target] with
/// the name [name], or null.
///
/// A transition is active on a target from its start event to its end: its
/// state is after [TransitionState.scheduled]. The result has the one target
/// [target] and the id of the schedule.
D3Transition<T>? active<T>(T target, [String? name]) {
  if (target == null) return null;
  final schedules = _tableOf(target);
  if (schedules != null) {
    for (final schedule in schedules.items) {
      if (schedule.state.index > TransitionState.scheduled.index &&
          schedule.name == name) {
        return D3Transition<T>._(
          List<T>.unmodifiable([target]),
          name,
          schedule.id,
        );
      }
    }
  }
  return null;
}
