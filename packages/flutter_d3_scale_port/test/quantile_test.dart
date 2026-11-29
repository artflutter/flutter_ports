// Ported from d3-scale v4.0.2 test/quantile-test.js (ISC, Mike Bostock).

import 'package:flutter_d3_scale_port/d3_scale.dart';
import 'package:test/test.dart';

const _sample = <num>[3, 6, 7, 8, 8, 10, 13, 15, 16, 20];

bool _isNaNPair((double, double) extent) => extent.$1.isNaN && extent.$2.isNaN;

void main() {
  test('scaleQuantile() has the expected default', () {
    final s = scaleQuantile<int>();
    expect(s.domain, <double>[]);
    expect(s.range, <int>[]);
    expect(s.unknown, null);
  });

  test('quantile(x) uses the R-7 algorithm to compute quantiles', () {
    final s = scaleQuantile<int>()
      ..domain = _sample
      ..range = [0, 1, 2, 3];
    expect([3, 6, 6.9, 7, 7.1].map(s.call).toList(), [0, 0, 0, 0, 0]);
    expect([8, 8.9].map(s.call).toList(), [1, 1]);
    expect([9, 9.1, 10, 13].map(s.call).toList(), [2, 2, 2, 2]);
    expect([14.9, 15, 15.1, 16, 20].map(s.call).toList(), [3, 3, 3, 3, 3]);
    s
      ..domain = [3, 6, 7, 8, 8, 9, 10, 13, 15, 16, 20]
      ..range = [0, 1, 2, 3];
    expect([3, 6, 6.9, 7, 7.1].map(s.call).toList(), [0, 0, 0, 0, 0]);
    expect([8, 8.9].map(s.call).toList(), [1, 1]);
    expect([9, 9.1, 10, 13].map(s.call).toList(), [2, 2, 2, 2]);
    expect([14.9, 15, 15.1, 16, 20].map(s.call).toList(), [3, 3, 3, 3, 3]);
  });

  test('quantile(x) returns undefined if the input value is NaN', () {
    // DIVERGES(d3-scale): adapt-scale-typed-api, a nullable range type: null
    // stands for undefined.
    final s = scaleQuantile<int?>()
      ..domain = _sample
      ..range = [0, 1, 2, 3];
    expect(s(double.nan), null);
  });

  test('quantile.domain() values are sorted in ascending order', () {
    final s = scaleQuantile<int>()
      ..domain = [6, 3, 7, 8, 8, 13, 20, 15, 16, 10];
    expect(s.domain, [3, 6, 7, 8, 8, 10, 13, 15, 16, 20]);
  });

  test('quantile.domain() values are coerced to numbers', () {
    // DIVERGES(d3-scale): adapt-scale-typed-api, the domain takes numbers,
    // not strings; integers coerce to doubles.
    final s = scaleQuantile<int>()..domain = [6, 13, 20];
    expect(s.domain, isA<List<double>>());
    expect(s.domain, [6, 13, 20]);
  });

  test('quantile.domain() accepts an iterable', () {
    final s = scaleQuantile<int>()..domain = {6, 13, 20};
    expect(s.domain, [6, 13, 20]);
  });

  test('quantile.domain() values are allowed to be zero', () {
    final s = scaleQuantile<int>()..domain = [1, 2, 0, 0, null];
    expect(s.domain, [0, 0, 1, 2]);
  });

  test('quantile.domain() non-numeric values are ignored', () {
    // DIVERGES(d3-scale): adapt-scale-typed-api, null stands for both
    // undefined and null.
    final s = scaleQuantile<int>()
      ..domain = [
        6,
        3,
        double.nan,
        null,
        7,
        8,
        8,
        13,
        null,
        20,
        15,
        16,
        10,
        double.nan,
      ];
    expect(s.domain, [3, 6, 7, 8, 8, 10, 13, 15, 16, 20]);
  });

  test('quantile.quantiles() returns the inner thresholds', () {
    final s = scaleQuantile<int>()
      ..domain = _sample
      ..range = [0, 1, 2, 3];
    expect(s.quantiles(), [7.25, 9, 14.5]);
    s
      ..domain = [3, 6, 7, 8, 8, 9, 10, 13, 15, 16, 20]
      ..range = [0, 1, 2, 3];
    expect(s.quantiles(), [7.5, 9, 14]);
  });

  test('quantile.range() cardinality determines the number of quantiles', () {
    final s = scaleQuantile<int?>()..domain = _sample;
    expect((s..range = [0, 1, 2, 3]).quantiles(), [7.25, 9, 14.5]);
    expect((s..range = [0, 1]).quantiles(), [9]);
    // DIVERGES(d3-scale): adapt-scale-typed-api, a list of nulls stands for
    // the sparse arrays [,,,,,] and [,,,,,,].
    expect((s..range = List<int?>.filled(5, null)).quantiles(), [
      6.8,
      8,
      11.2,
      15.2,
    ]);
    expect((s..range = List<int?>.filled(6, null)).quantiles(), [
      6.5,
      8,
      9,
      13,
      15.5,
    ]);
  });

  test('quantile.range() accepts an iterable', () {
    final s = scaleQuantile<int>()
      ..domain = _sample
      ..range = {0, 1, 2, 3};
    expect(s.range, [0, 1, 2, 3]);
  });

  test('quantile.range() values are arbitrary', () {
    final a = Object();
    final b = Object();
    final c = Object();
    final s = scaleQuantile<Object>()
      ..domain = _sample
      ..range = [a, b, c, a];
    expect([3, 6, 6.9, 7, 7.1].map(s.call).toList(), [a, a, a, a, a]);
    expect([8, 8.9].map(s.call).toList(), [b, b]);
    expect([9, 9.1, 10, 13].map(s.call).toList(), [c, c, c, c]);
    expect([14.9, 15, 15.1, 16, 20].map(s.call).toList(), [a, a, a, a, a]);
  });

  test(
    'quantile.invertExtent() maps a value in the range to a domain extent',
    () {
      final s = scaleQuantile<int>()
        ..domain = _sample
        ..range = [0, 1, 2, 3];
      expect(s.invertExtent(0), (3.0, 7.25));
      expect(s.invertExtent(1), (7.25, 9.0));
      expect(s.invertExtent(2), (9.0, 14.5));
      expect(s.invertExtent(3), (14.5, 20.0));
    },
  );

  test('quantile.invertExtent() allows arbitrary range values', () {
    final a = Object();
    final b = Object();
    final s = scaleQuantile<Object>()
      ..domain = _sample
      ..range = [a, b];
    expect(s.invertExtent(a), (3.0, 9.0));
    expect(s.invertExtent(b), (9.0, 20.0));
  });

  test('quantile.invertExtent() returns [NaN, NaN] when the given value is '
      'not in the range', () {
    final s = scaleQuantile<Object>()..domain = _sample;
    expect(_isNaNPair(s.invertExtent(-1)), true);
    expect(_isNaNPair(s.invertExtent(0.5)), true);
    expect(_isNaNPair(s.invertExtent(2)), true);
    expect(_isNaNPair(s.invertExtent('a')), true);
  });

  test('quantile.invertExtent() returns the first match if duplicate values '
      'exist in the range', () {
    final s = scaleQuantile<int>()
      ..domain = _sample
      ..range = [0, 1, 2, 0];
    expect(s.invertExtent(0), (3.0, 7.25));
    expect(s.invertExtent(1), (7.25, 9.0));
    expect(s.invertExtent(2), (9.0, 14.5));
  });

  test('quantile.unknown(value) sets the return value for undefined, null, '
      'and NaN input', () {
    final s = scaleQuantile<int>()
      ..domain = _sample
      ..range = [0, 1, 2, 3]
      ..unknown = -1;
    // DIVERGES(d3-scale): adapt-scale-typed-api, the input is a number:
    // undefined, null and "N/A" have no typed form, so NaN stands for them.
    expect(s(double.nan), -1);
    expect(s(2), 0);
    expect(s(3), 0);
    expect(s(21), 3);
  });
}
