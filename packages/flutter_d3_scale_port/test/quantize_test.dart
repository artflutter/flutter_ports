// Ported from d3-scale v4.0.2 test/quantize-test.js (ISC, Mike Bostock).
// ignore_for_file: avoid_redundant_argument_values

import 'package:flutter_d3_array_port/d3_array.dart' show range;
import 'package:flutter_d3_scale_port/d3_scale.dart';
import 'package:test/test.dart';

import 'asserts.dart';

bool _isNaNPair((double, double) extent) => extent.$1.isNaN && extent.$2.isNaN;

void main() {
  test('scaleQuantize() has the expected defaults', () {
    final s = scaleQuantize();
    expect(s.domain, [0, 1]);
    expect(s.range, [0, 1]);
    expect(s.thresholds(), [0.5]);
    expect(s(0.25), 0);
    expect(s(0.75), 1);
  });

  test('quantize(value) maps a number to a discrete value in the range', () {
    final s = scaleQuantize()..range = [0, 1, 2];
    expect(s.thresholds(), [1 / 3, 2 / 3]);
    expect(s(0), 0);
    expect(s(0.2), 0);
    expect(s(0.4), 1);
    expect(s(0.6), 1);
    expect(s(0.8), 2);
    expect(s(1), 2);
  });

  test('quantize(value) clamps input values to the domain', () {
    final a = Object();
    final b = Object();
    final c = Object();
    // DIVERGES(d3-scale): adapt-scale-typed-api, the typed twin of a range
    // of objects.
    final s = scaleQuantizeOf<Object>(range: [a, b, c]);
    expect(s(-0.5), same(a));
    expect(s(1.5), same(c));
  });

  test('quantize.unknown(value) sets the return value for undefined, null, '
      'and NaN input', () {
    final s = scaleQuantize()
      ..range = [0, 1, 2]
      ..unknown = -1;
    // DIVERGES(d3-scale): adapt-scale-typed-api, the input is a number:
    // undefined and null have no typed form, so NaN stands for them.
    expect(s(double.nan), -1);
  });

  test('quantize.domain() coerces domain values to numbers', () {
    // DIVERGES(d3-scale): adapt-scale-typed-api, the domain takes numbers,
    // not strings.
    final s = scaleQuantize()..domain = [-1.2, 2.4];
    expect(s.domain, [-1.2, 2.4]);
    expect(s(-1.2), 0);
    expect(s(0.5), 0);
    expect(s(0.7), 1);
    expect(s(2.4), 1);
  });

  test('quantize.domain() accepts an iterable', () {
    final s = scaleQuantize()..domain = {1, 2};
    expect(s.domain, [1, 2]);
  });

  test('quantize.domain() only considers the first and second element of the '
      'domain', () {
    final s = scaleQuantize()..domain = [-1, 100, 200];
    expect(s.domain, [-1, 100]);
  });

  test(
    'quantize.range() cardinality determines the degree of quantization',
    () {
      final s = scaleQuantize();
      assertInDelta((s..range = range(0, 1.001, 0.001))(1 / 3), 0.333, 1e-6);
      assertInDelta((s..range = range(0, 1.010, 0.010))(1 / 3), 0.330, 1e-6);
      assertInDelta((s..range = range(0, 1.100, 0.100))(1 / 3), 0.300, 1e-6);
      assertInDelta((s..range = range(0, 1.200, 0.200))(1 / 3), 0.400, 1e-6);
      assertInDelta((s..range = range(0, 1.250, 0.250))(1 / 3), 0.250, 1e-6);
      assertInDelta((s..range = range(0, 1.500, 0.500))(1 / 3), 0.500, 1e-6);
      assertInDelta((s..range = range(1))(1 / 3), 0, 1e-6);
    },
  );

  test('quantize.range() values are arbitrary', () {
    final a = Object();
    final b = Object();
    final c = Object();
    // DIVERGES(d3-scale): adapt-scale-typed-api, the typed twin of a range
    // of objects.
    final s = scaleQuantizeOf<Object>(range: [a, b, c]);
    expect(s(0), same(a));
    expect(s(0.2), same(a));
    expect(s(0.4), same(b));
    expect(s(0.6), same(b));
    expect(s(0.8), same(c));
    expect(s(1), same(c));
  });

  test(
    'quantize.invertExtent() maps a value in the range to a domain extent',
    () {
      final s = scaleQuantize()..range = [0, 1, 2, 3];
      expect(s.invertExtent(0), (0.00, 0.25));
      expect(s.invertExtent(1), (0.25, 0.50));
      expect(s.invertExtent(2), (0.50, 0.75));
      expect(s.invertExtent(3), (0.75, 1.00));
    },
  );

  test('quantize.invertExtent() allows arbitrary range values', () {
    final a = Object();
    final b = Object();
    // DIVERGES(d3-scale): adapt-scale-typed-api, the typed twin of a range
    // of objects.
    final s = scaleQuantizeOf<Object>(range: [a, b]);
    expect(s.invertExtent(a), (0.0, 0.5));
    expect(s.invertExtent(b), (0.5, 1.0));
  });

  test('quantize.invertExtent() returns [NaN, NaN] when the given value is '
      'not in the range', () {
    final s = scaleQuantize();
    expect(_isNaNPair(s.invertExtent(-1)), true);
    expect(_isNaNPair(s.invertExtent(0.5)), true);
    expect(_isNaNPair(s.invertExtent(2)), true);
    // DIVERGES(d3-scale): adapt-scale-typed-api, a string is not a value of
    // a number range: the typed twin of an object range looks it up.
    final o = scaleQuantizeOf<Object>(range: s.range);
    expect(_isNaNPair(o.invertExtent('a')), true);
  });

  test('quantize.invertExtent() returns the first match if duplicate values '
      'exist in the range', () {
    final s = scaleQuantize()..range = [0, 1, 2, 0];
    expect(s.invertExtent(0), (0.00, 0.25));
    expect(s.invertExtent(1), (0.25, 0.50));
  });

  test('quantize.invertExtent(y) is exactly consistent with quantize(x)', () {
    final s = scaleQuantize()
      ..domain = [4.2, 6.2]
      ..range = range(10);
    for (final y in s.range) {
      final e = s.invertExtent(y);
      expect(s(e.$1), y);
      expect(s(e.$2), y < 9 ? y + 1 : y);
    }
  });
}
