// Ported from d3-transition v3.0.1 src/selection/interrupt.js (ISC, Mike Bostock).

part of '../transition/index.dart';

/// selection/interrupt.js:3 `selection.interrupt(name)`: calls [interrupt]
/// with [name] for each target of [targets] that is not null, and returns
/// [targets].
I interruptAll<I extends Iterable<Object?>>(I targets, [String? name]) {
  for (final target in targets) {
    if (target != null) interrupt(target, name);
  }
  return targets;
}
