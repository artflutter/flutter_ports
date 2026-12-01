// Original code, not ported from d3-ease: the tests of the Flutter layer.

import 'package:flutter/animation.dart';
import 'package:flutter_d3_ease_port/flutter_d3_ease_port.dart';
import 'package:test/test.dart';

const _interior = [0.05, 0.1, 0.25, 0.3, 0.5, 0.7, 0.75, 0.9, 0.95];

void main() {
  test('a D3EaseCurve evaluates its easing inside (0, 1)', () {
    const curve = D3EaseCurve(easeCubicInOut);
    for (final t in _interior) {
      expect(curve.transform(t), easeCubicInOut(t));
    }
  });

  test('a D3EaseCurve maps 0 to 0 and 1 to 1, as each Curve does', () {
    final curves = [
      for (final ease in <EaseFunction>[
        easeLinear,
        easeQuadIn,
        easeSinOut,
        easeExpInOut,
        easeCircleIn,
        easeBounceOut,
        easeBackIn.call,
        easeElasticOut.call,
        easePolyInOut.exponent(5).call,
      ])
        D3EaseCurve(ease),
    ];
    for (final curve in curves) {
      expect(curve.transform(0), 0);
      expect(curve.transform(1), 1);
    }
  });

  test('toCurve() works on functions and on easing objects', () {
    expect(easeBounceOut.toCurve().transform(0.4), easeBounceOut(0.4));
    final poly = easePolyInOut.exponent(4);
    expect(poly.toCurve().transform(0.3), poly(0.3));
    final back = easeBackOut.overshoot(2.5);
    expect(back.toCurve().transform(0.6), back(0.6));
    final elastic = easeElasticOut.amplitude(1.2).period(0.4);
    for (final t in _interior) {
      expect(elastic.toCurve().transform(t), elastic(t));
    }
  });

  test('back and elastic curves leave [0, 1] as upstream', () {
    expect(easeBackIn.toCurve().transform(0.3), lessThan(0));
    expect(easeElasticOut.toCurve().transform(0.1), greaterThan(1));
  });

  test('two curves of the same easing are equal', () {
    expect(const D3EaseCurve(easeQuadIn), easeQuadIn.toCurve());
    expect(
      const D3EaseCurve(easeQuadIn).hashCode,
      easeQuadIn.toCurve().hashCode,
    );
    expect(easePolyIn.toCurve(), easePolyIn.toCurve());
    expect(easeQuadIn.toCurve(), isNot(easeQuadOut.toCurve()));
    expect(
      easePolyIn.exponent(4).toCurve(),
      isNot(easePolyIn.exponent(4).toCurve()),
    );
  });

  test('flipped, CurveTween and Interval work with a D3EaseCurve', () {
    final curve = easeCubicIn.toCurve();
    for (final t in _interior) {
      expect(curve.flipped.transform(t), 1 - easeCubicIn(1 - t));
    }
    final tween = Tween<double>(
      begin: 10,
      end: 20,
    ).chain(CurveTween(curve: curve));
    expect(tween.transform(0.5), 10 + 10 * easeCubicIn(0.5));
    final interval = Interval(0.5, 1, curve: easeQuadOut.toCurve());
    expect(interval.transform(0.75), easeQuadOut(0.5));
  });

  test('toString names the easing', () {
    expect(easeQuadIn.toCurve().toString(), startsWith('D3EaseCurve('));
  });
}
