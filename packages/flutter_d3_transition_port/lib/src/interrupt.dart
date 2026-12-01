// Ported from d3-transition v3.0.1 src/interrupt.js (ISC, Mike Bostock).

part of 'transition/index.dart';

/// interrupt.js:3 the default export: stops each transition of [target] with
/// the name [name].
///
/// A transition that runs gets the event `interrupt`; a transition that did
/// not start gets the event `cancel`. Each one leaves the table of the
/// target at once.
void interrupt(Object target, [String? name]) {
  final schedules = _tableOf(target);
  if (schedules == null) return;
  var empty = true;

  final items = schedules.snapshot();
  for (var i = 0, n = items.length; i < n; ++i) {
    final schedule = items[i];
    if (!schedule._inTable) continue;
    if (schedule.name != name) {
      empty = false;
      continue;
    }
    final state = schedule.state.index;
    final active =
        state > TransitionState.starting.index &&
        state < TransitionState.ending.index;
    schedule
      ..state = TransitionState.ended
      .._stopTimer()
      .._emit(
        active ? TransitionEventType.interrupt : TransitionEventType.cancel,
      );
    schedules.remove(schedule);
  }

  if (empty) _setTableOf(target, null);
}
