// Original code, not ported from d3-ease: the Node.js reference parity test.
// The data comes from tool/reference/d3_ease_reference.mjs on the pinned
// upstream source in Node.js v24.22.1 darwin-arm64 (D3 ADR 0009).

import 'dart:math' as math;

import 'package:flutter_d3_ease_port/d3_ease.dart';
import 'package:test/test.dart';

import 'd3_ease_reference.dart';

/// The parameters of the generator, as JavaScript writes them in a name.
const _exponents = [
  '0',
  '0.5',
  '1',
  '2',
  '2.5',
  '3',
  '4',
  '5',
  '7',
  '16',
  '32',
  '33',
  '-1',
];
const _overshoots = ['0', '1', '2.5', '-1'];
const _elastic = [
  ('1.3', '0.3'),
  ('1.5', '1'),
  ('0.5', '0.45'),
  ('2', '0.2'),
  ('1.2', '0.4'),
];

/// Each case of the generator: the 31 exports, then the parameterized forms.
final Map<String, EaseFunction> easeCases = {
  'easeBack': easeBack.call,
  'easeBackIn': easeBackIn.call,
  'easeBackInOut': easeBackInOut.call,
  'easeBackOut': easeBackOut.call,
  'easeBounce': easeBounce,
  'easeBounceIn': easeBounceIn,
  'easeBounceInOut': easeBounceInOut,
  'easeBounceOut': easeBounceOut,
  'easeCircle': easeCircle,
  'easeCircleIn': easeCircleIn,
  'easeCircleInOut': easeCircleInOut,
  'easeCircleOut': easeCircleOut,
  'easeCubic': easeCubic,
  'easeCubicIn': easeCubicIn,
  'easeCubicInOut': easeCubicInOut,
  'easeCubicOut': easeCubicOut,
  'easeElastic': easeElastic.call,
  'easeElasticIn': easeElasticIn.call,
  'easeElasticInOut': easeElasticInOut.call,
  'easeElasticOut': easeElasticOut.call,
  'easeExp': easeExp,
  'easeExpIn': easeExpIn,
  'easeExpInOut': easeExpInOut,
  'easeExpOut': easeExpOut,
  'easeLinear': easeLinear,
  'easePoly': easePoly.call,
  'easePolyIn': easePolyIn.call,
  'easePolyInOut': easePolyInOut.call,
  'easePolyOut': easePolyOut.call,
  'easeQuad': easeQuad,
  'easeQuadIn': easeQuadIn,
  'easeQuadInOut': easeQuadInOut,
  'easeQuadOut': easeQuadOut,
  'easeSin': easeSin,
  'easeSinIn': easeSinIn,
  'easeSinInOut': easeSinInOut,
  'easeSinOut': easeSinOut,
  for (final e in _exponents) ...{
    'easePolyIn.exponent($e)': easePolyIn.exponent(double.parse(e)).call,
    'easePolyOut.exponent($e)': easePolyOut.exponent(double.parse(e)).call,
    'easePolyInOut.exponent($e)': easePolyInOut.exponent(double.parse(e)).call,
  },
  for (final s in _overshoots) ...{
    'easeBackIn.overshoot($s)': easeBackIn.overshoot(double.parse(s)).call,
    'easeBackOut.overshoot($s)': easeBackOut.overshoot(double.parse(s)).call,
    'easeBackInOut.overshoot($s)': easeBackInOut
        .overshoot(double.parse(s))
        .call,
  },
  for (final (a, p) in _elastic) ...{
    'easeElasticIn.amplitude($a).period($p)': easeElasticIn
        .amplitude(double.parse(a))
        .period(double.parse(p))
        .call,
    'easeElasticOut.amplitude($a).period($p)': easeElasticOut
        .amplitude(double.parse(a))
        .period(double.parse(p))
        .call,
    'easeElasticInOut.amplitude($a).period($p)': easeElasticInOut
        .amplitude(double.parse(a))
        .period(double.parse(p))
        .call,
    'easeElasticOut.period($p).amplitude($a)': easeElasticOut
        .period(double.parse(p))
        .amplitude(double.parse(a))
        .call,
  },
};

/// The relative tolerance of a finite value: `dart:math` and V8 can differ
/// in the last bits of `pow`, `sin`, `cos`, `asin` and `sqrt` (row
/// `platform-ease-math-last-bit`), and the multiplication path of a whole
/// exponent rounds differently than `pow` (row `adapt-ease-fast-forms`).
const double _tolerance = 1e-12;

void _expectReference(double actual, double expected, String reason) {
  if (expected.isNaN) {
    expect(actual.isNaN, isTrue, reason: '$reason: $actual is not NaN');
  } else if (expected.isInfinite) {
    expect(actual, expected, reason: reason);
  } else {
    final bound = _tolerance * math.max(1, expected.abs());
    expect(
      (actual - expected).abs() <= bound,
      isTrue,
      reason: '$reason: $actual differs from $expected by more than $bound',
    );
  }
}

void main() {
  test('the cases are the cases of the generator', () {
    expect(easeCases.keys, unorderedEquals(d3EaseReference.keys));
  });

  for (final MapEntry(key: name, value: ease) in easeCases.entries) {
    test('$name matches upstream d3-ease in Node.js', () {
      final expected = d3EaseReference[name]!;
      for (var i = 0; i < referenceTs.length; i++) {
        final t = i == referenceNegativeZero
            ? double.parse('-0')
            : referenceTs[i];
        _expectReference(ease(t), expected[i], '$name($t)');
      }
    });
  }

  // Upstream compares strictly only at 0 and 1. In between, the last bit
  // of sin, cos, pow and sqrt depends on the platform: Windows gives
  // easeSinOut(0.5) = 0.7071067811865476, V8 0.7071067811865475.
  test('the 31 exports give the exact upstream values at 0 and 1', () {
    for (final name in d3EaseReference.keys.where((n) => !n.contains('.'))) {
      final ease = easeCases[name]!;
      final expected = d3EaseReference[name]!;
      for (final t in const [0.0, 1.0]) {
        final i = referenceTs.indexOf(t);
        expect(ease(t), expected[i], reason: '$name($t)');
      }
    }
  });
}
