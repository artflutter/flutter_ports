// Original code, not ported from d3-ease: the Flutter Curve layer.

/// The Flutter layer of the port: a d3-ease easing as a Flutter [Curve].
library;

import 'package:flutter/animation.dart';
import 'package:flutter_d3_ease_port/flutter_d3_ease_port.dart';

/// A Flutter [Curve] that evaluates a d3-ease [EaseFunction].
///
/// [Curve.transform] gives 0 at `t = 0` and 1 at `t = 1` with no call, as
/// for each Flutter curve; each d3-ease easing has these values there too.
/// Between them, the curve returns `ease(t)` as it is: the back and elastic
/// easings leave `[0, 1]`, as `Curves.easeInBack` and `Curves.elasticOut`
/// do.
///
/// ```dart
/// const curve = D3EaseCurve(easeCubicInOut);
/// final elastic = easeElasticOut.amplitude(1.2).period(0.4).toCurve();
/// ```
///
/// Two curves are equal when their functions are equal: the same top-level
/// easing, or the `call` of the same easing object.
final class const D3EaseCurve(
  /// The easing function of the curve.
  final EaseFunction ease,
) extends Curve {
  /// The curve of [ease].
  this;

  @override
  double transformInternal(double t) => ease(t);

  @override
  bool operator ==(Object other) => other is D3EaseCurve && other.ease == ease;

  @override
  int get hashCode => ease.hashCode;

  @override
  String toString() => 'D3EaseCurve($ease)';
}

/// The Flutter [Curve] of a plain easing function.
extension EaseFunctionCurve on EaseFunction {
  /// This easing as a [D3EaseCurve].
  ///
  /// ```dart
  /// final curve = easeBounceOut.toCurve();
  /// ```
  D3EaseCurve toCurve() => D3EaseCurve(this);
}

/// The Flutter [Curve] of a parameterized easing object.
extension EaseCurve on Ease {
  /// This easing as a [D3EaseCurve] of its `call`.
  ///
  /// ```dart
  /// final curve = easePolyInOut.exponent(4).toCurve();
  /// ```
  D3EaseCurve toCurve() => D3EaseCurve(call);
}
