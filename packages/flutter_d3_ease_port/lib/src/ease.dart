// Original code, not ported from d3-ease: the typed function and interface.

/// An easing function: it takes the normalized time [t], typically in
/// `[0, 1]`, and returns the eased time.
///
/// Each easing of the package is an [EaseFunction] or an [Ease]. A
/// parameterized easing such as `easePolyIn` is a const object of a callable
/// class: assign it to an [EaseFunction], and Dart tears off its `call`.
///
/// ```dart
/// const EaseFunction quad = easeQuadInOut;
/// final EaseFunction poly = easePolyIn.exponent(4);
/// quad(0.25); // 0.125
/// ```
typedef EaseFunction = double Function(double t);

/// An easing object of a callable class: `EasePoly`, `EaseBack` or
/// `EaseElastic`, with the parameter methods of upstream.
///
/// ```dart
/// Ease ease = easeBackOut.overshoot(2.5);
/// ease(0.5);
/// ```
// DIVERGES(d3-ease): adapt-ease-callable-classes, a common interface.
abstract interface class const Ease() {
  /// The eased value at the normalized time [t].
  double call(double t);
}
