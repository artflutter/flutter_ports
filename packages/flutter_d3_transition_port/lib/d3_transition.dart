// Original code, not ported from d3-transition: the pure library.

/// d3-transition 3.0.1 in native Dart, with no Flutter import (ADR 0011).
///
/// A transition animates any Dart object: the scheduler keeps the schedules
/// of a target in an identity map, or in the slot of a `TransitionTarget`.
/// Each public API is statically typed:
///
/// ```dart
/// final bars = [for (var i = 0; i < 8; i++) Bar(i)];
/// transition(bars)
///     .delayBy((bar, i, _) => i * 40)
///     .duration(600)
///     .ease(easeBackOut)
///     .tweenDouble('x', get: (b) => b.x, set: (b, v) => b.x = v,
///         to: (b, i, _) => i * 30)
///     .transition()
///     .tweenColor('fill', get: (b) => b.fill, set: (b, c) => b.fill = c,
///         to: (_, _, _) => color('steelblue')!);
/// ```
///
/// The library compiles for the VM, for JavaScript and for WebAssembly with
/// no Flutter engine.
library;

export 'package:flutter_d3_transition_port/src/index.dart';
export 'package:flutter_d3_transition_port/src/transition/index.dart';
export 'package:flutter_d3_transition_port/src/upstream.dart';
