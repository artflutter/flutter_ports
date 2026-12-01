// Original code, not ported from d3-ease: the static types of the API.
// Each declaration below has an explicit type on purpose: the file compiles
// only while the API keeps these types (D3 ADR 0031).
// ignore_for_file: omit_local_variable_types

import 'package:flutter_d3_ease_port/d3_ease.dart';
import 'package:test/test.dart';

String _kind(EasePoly poly) => switch (poly) {
  EasePolyIn() => 'in',
  EasePolyOut() => 'out',
  EasePolyInOut() => 'inOut',
};

void main() {
  test('a parameter method returns the class of its receiver', () {
    final EasePolyIn polyIn = easePolyIn.exponent(4);
    final EasePolyOut polyOut = easePolyOut.exponent(4);
    final EasePolyInOut polyInOut = easePolyInOut.exponent(4);
    final EaseBackIn backIn = easeBackIn.overshoot(2.5);
    final EaseBackOut backOut = easeBackOut.overshoot(2.5);
    final EaseBackInOut backInOut = easeBackInOut.overshoot(2.5);
    final EaseElasticIn elasticIn = easeElasticIn.amplitude(1.2).period(0.4);
    final EaseElasticOut elasticOut = easeElasticOut.period(0.4);
    final EaseElasticInOut elasticInOut = easeElasticInOut.amplitude(2);
    final List<Ease> all = [
      polyIn,
      polyOut,
      polyInOut,
      backIn,
      backOut,
      backInOut,
      elasticIn,
      elasticOut,
      elasticInOut,
    ];
    for (final Ease ease in all) {
      final double value = ease(0.5);
      expect(value.isFinite, isTrue);
    }
  });

  test('each easing is an EaseFunction', () {
    final List<EaseFunction> functions = [
      easeLinear,
      easeQuad,
      easeCubicIn,
      easeSinOut,
      easeExp,
      easeCircleIn,
      easeBounce,
      easePoly.call,
      easeBack.call,
      easeElastic.call,
      easePolyInOut.exponent(4).call,
      easeBackOut.overshoot(2.5).call,
      easeElasticOut.amplitude(1.2).period(0.4).call,
    ];
    for (final f in functions) {
      expect(f(0), closeTo(0, 1e-12));
      expect(f(1), 1);
    }
  });

  test('the parameterized families are sealed', () {
    expect(_kind(easePolyIn), 'in');
    expect(_kind(easePolyOut.exponent(2)), 'out');
    expect(_kind(easePoly), 'inOut');
  });

  test('the defaults are const objects', () {
    expect(easePolyIn, same(polyIn));
    expect(easeBackInOut, same(backInOut));
    expect(easeElasticOut, same(elasticOut));
    const EaseFunction quad = easeQuadInOut;
    expect(quad, same(quadInOut));
    expect(d3EaseVersion, '3.0.1');
  });
}
