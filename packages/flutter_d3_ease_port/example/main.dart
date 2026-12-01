// Original code, not ported from d3-ease: the example of the package.
// The example prints the eased values.
// The types of the declarations show the typed API on purpose.
// ignore_for_file: avoid_print, omit_local_variable_types

import 'package:flutter/animation.dart';
import 'package:flutter_d3_ease_port/flutter_d3_ease_port.dart';

void main() {
  // A plain easing is a typed EaseFunction.
  const EaseFunction ease = easeCubicInOut;
  print('easeCubicInOut(0.25) = ${ease(0.25)}');

  // A parameterized easing derives a new typed easing of its own class.
  final EasePolyInOut poly = easePolyInOut.exponent(4);
  final EaseBackOut back = easeBackOut.overshoot(2.5);
  final EaseElasticOut elastic = easeElasticOut.amplitude(1.2).period(0.4);
  for (final t in [0.0, 0.25, 0.5, 0.75, 1.0]) {
    print('t=$t poly=${poly(t)} back=${back(t)} elastic=${elastic(t)}');
  }

  // Any easing is a Flutter Curve.
  final Curve curve = elastic.toCurve();
  final tween = Tween<double>(
    begin: 0,
    end: 100,
  ).chain(CurveTween(curve: curve));
  print('tween at 0.5 = ${tween.transform(0.5)}');
}
