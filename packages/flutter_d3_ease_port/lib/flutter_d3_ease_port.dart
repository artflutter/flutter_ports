// Original code, not ported from d3-ease: the public library of the package.
/// A native Dart port of [d3-ease](https://github.com/d3/d3-ease) 3.0.1 for
/// Flutter.
///
/// The library exports `d3_ease.dart` and the Flutter layer: `D3EaseCurve`,
/// a Flutter `Curve` of an easing, and `toCurve()` on an `EaseFunction` and
/// on an `Ease` (ADR 0011).
///
/// ```dart
/// CurvedAnimation(parent: controller, curve: easeBounceOut.toCurve());
/// CurvedAnimation(
///   parent: controller,
///   curve: easeElasticOut.amplitude(1.2).period(0.4).toCurve(),
/// );
/// ```
library;

export 'package:flutter_d3_ease_port/d3_ease.dart';
export 'package:flutter_d3_ease_port/src/ui/ease_curve.dart';
