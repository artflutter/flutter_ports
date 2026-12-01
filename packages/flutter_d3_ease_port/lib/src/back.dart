// Ported from d3-ease v3.0.1 src/back.js (BSD-3-Clause, Mike Bostock).
// DIVERGES(d3-ease): adapt-ease-callable-classes, D3 ADR 0031.

import 'package:flutter_d3_ease_port/d3_ease.dart';

/// The anticipatory easings [EaseBackIn], [EaseBackOut] and [EaseBackInOut],
/// with the overshoot of their creation (1.70158 by default).
///
/// ```dart
/// easeBackOut(0.5);
/// easeBackOut.overshoot(2.5)(0.5);
/// ```
sealed class const EaseBack() implements Ease {
  /// back.js:10 `backIn.overshoot = custom`: an easing of the same kind with
  /// the overshoot [s].
  EaseBack overshoot(num s);
}

/// back.js:3 `backIn`: `t² · ((s + 1) · t - s)`, in the upstream form
/// `t · t · (s · (t - 1) + t)`.
final class const EaseBackIn._(final double _s) extends EaseBack {
  @override
  @pragma('vm:prefer-inline')
  @pragma('dart2js:prefer-inline')
  @pragma('wasm:prefer-inline')
  double call(double t) => t * t * (_s * (t - 1) + t);

  @override
  EaseBackIn overshoot(num s) => EaseBackIn._(s.toDouble());
}

/// back.js:15 `backOut`: the reverse of [EaseBackIn].
final class const EaseBackOut._(final double _s) extends EaseBack {
  @override
  @pragma('vm:prefer-inline')
  @pragma('dart2js:prefer-inline')
  @pragma('wasm:prefer-inline')
  double call(double t) {
    // back.js:19 `--t * t * ((t + 1) * s + t) + 1`.
    final v = t - 1;
    return v * v * ((v + 1) * _s + v) + 1;
  }

  @override
  EaseBackOut overshoot(num s) => EaseBackOut._(s.toDouble());
}

/// back.js:27 `backInOut`: [EaseBackIn] on `[0, 0.5]`, [EaseBackOut] on
/// `[0.5, 1]`.
///
/// The object keeps `s + 1` of its creation: the same double that upstream
/// computes at each call.
final class const EaseBackInOut._(final double _s, final double _s1)
    extends EaseBack {
  @override
  @pragma('vm:prefer-inline')
  @pragma('dart2js:prefer-inline')
  @pragma('wasm:prefer-inline')
  double call(double t) {
    // back.js:31 `((t *= 2) < 1 ? t * t * ((s + 1) * t - s)
    // : (t -= 2) * t * ((s + 1) * t + s) + 2) / 2`.
    final u = t * 2;
    if (u < 1) return u * u * (_s1 * u - _s) / 2;
    final v = u - 2;
    return (v * v * (_s1 * v + _s) + 2) / 2;
  }

  @override
  // DIVERGES(d3-ease): adapt-ease-fast-forms, s + 1 at the creation.
  EaseBackInOut overshoot(num s) {
    final d = s.toDouble();
    return EaseBackInOut._(d, d + 1);
  }
}

/// back.js:3 `backIn` with the default overshoot 1.70158 (back.js:1).
const EaseBackIn backIn = EaseBackIn._(1.70158);

/// back.js:15 `backOut` with the default overshoot 1.70158.
const EaseBackOut backOut = EaseBackOut._(1.70158);

/// back.js:27 `backInOut` with the default overshoot 1.70158; 2.70158 is the
/// double `1.70158 + 1`.
const EaseBackInOut backInOut = EaseBackInOut._(1.70158, 2.70158);
