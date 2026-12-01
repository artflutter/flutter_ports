// Ported from d3-transition v3.0.1 src/transition/end.js (ISC, Mike Bostock).

part of 'index.dart';

int _endName = 0;

/// end.js:3 the default export: a future of the end of each target.
///
/// Upstream pushes listeners with no name into the copied dispatch. Here the
/// listeners take a namespace of their own, so `on(type)` does not read
/// them and `on(type, listener)` does not replace them.
Future<void> _end<T>(D3Transition<T> transition) {
  final id = transition.id;
  var size = transition.size();
  final completer = Completer<void>();
  final namespace = '.__end${++_endName}';

  void cancel(TransitionEvent<T> event) {
    if (!completer.isCompleted) {
      completer.completeError(TransitionAbortedException(event.type));
    }
  }

  void end(TransitionEvent<T> event) {
    if (--size == 0 && !completer.isCompleted) completer.complete();
  }

  Dispatch<TransitionEvent<T>>? on0;
  late Dispatch<TransitionEvent<T>> on1;
  var first = true;
  for (final node in transition._group) {
    if (node == null) continue;
    final schedule = _set<T>(node, id);
    final on = schedule.on;

    // If this node shared a dispatch with the previous node, just assign the
    // updated shared dispatch and we’re done! Otherwise, copy-on-write.
    if (first || !identical(on, on0)) {
      first = false;
      on0 = on;
      on1 = (on?.copy() ?? Dispatch<TransitionEvent<T>>(_eventTypes))
        ..on('cancel$namespace interrupt$namespace', cancel)
        ..on('end$namespace', end);
    }

    schedule.on = on1;
  }

  // The selection was empty, resolve end immediately.
  if (size == 0) completer.complete();
  return completer.future;
}
