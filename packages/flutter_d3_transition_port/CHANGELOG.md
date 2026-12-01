# 0.1.0

- Port d3-transition 3.0.1 with a fully typed, DOM-free API: `D3Transition<T>`
  for any Dart object, `transition`, `transitionFrom`, `active`, `interrupt`,
  `interruptAll`, the seven `TransitionState` values and the lifecycle events
  `start`, `end`, `interrupt` and `cancel` with `TransitionEvent<T>`.
- Staggered timing with `delayBy`, `durationBy` and `easeVarying`, named
  concurrent channels, chained transitions with `transition()`, and `end()` as a
  `Future<void>`.
- Typed tweens: `tween`, `tweenValue`, `tweenOf`, `tweenDouble`, `tweenColor`,
  and the flat tweens `tweenBuffer` (`Float64List`) and `tweenArgb`
  (`Uint32List`), which a tick writes with no call and no allocation.
- Add `TransitionVsync`, the d3-timer clock of a Flutter page, and
  `TransitionFrameNotifier`, a repaint signal of the running transitions.
