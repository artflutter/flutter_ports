// Ported from d3-scale v4.0.2 test/threshold-test.js (ISC, Mike Bostock).

import 'package:flutter_d3_scale_port/d3_scale.dart';
import 'package:test/test.dart';

void main() {
  test('scaleThreshold() has the expected defaults', () {
    final x = scaleThreshold();
    expect(x.domain, [0.5]);
    expect(x.range, [0, 1]);
    expect(x(0.50), 1);
    expect(x(0.49), 0);
  });

  test('threshold(x) maps a number to a discrete value in the range', () {
    // DIVERGES(d3-scale): adapt-scale-typed-api, the typed twin of a range
    // of strings.
    final x = scaleThresholdOf<num, String>(
      domain: [1 / 3, 2 / 3],
      range: ['a', 'b', 'c'],
    );
    expect(x(0), 'a');
    expect(x(0.2), 'a');
    expect(x(0.4), 'b');
    expect(x(0.6), 'b');
    expect(x(0.8), 'c');
    expect(x(1), 'c');
  });

  test(
    'threshold(x) returns undefined if the specified value x is not orderable',
    () {
      // DIVERGES(d3-scale): adapt-scale-typed-api, a nullable range type:
      // null stands for undefined. The input is a number: no argument,
      // undefined and null have no typed form, so NaN stands for them.
      final x = scaleThresholdOf<num, String?>(
        domain: [1 / 3, 2 / 3],
        range: ['a', 'b', 'c'],
      );
      expect(x(double.nan), null);
    },
  );

  test('threshold.domain(…) supports arbitrary orderable values', () {
    // DIVERGES(d3-scale): adapt-scale-typed-api, the typed twin of a domain
    // of strings.
    final x = scaleThresholdOf<String, int>(
      domain: ['10', '2'],
      range: [0, 1, 2],
    );
    expect(x.domain[0], '10');
    expect(x.domain[1], '2');
    expect(x('0'), 0);
    expect(x('12'), 1);
    expect(x('3'), 2);
  });

  test('threshold.domain(…) accepts an iterable', () {
    // DIVERGES(d3-scale): adapt-scale-typed-api, the typed twin of a domain
    // of strings.
    final x = scaleThresholdOf<String, int>(
      domain: {'10', '2'},
      range: [0, 1, 2],
    );
    expect(x.domain, ['10', '2']);
  });

  test('threshold.range(…) supports arbitrary values', () {
    final a = Object();
    final b = Object();
    final c = Object();
    // DIVERGES(d3-scale): adapt-scale-typed-api, the typed twin of a range
    // of objects.
    final x = scaleThresholdOf<num, Object>(
      domain: [1 / 3, 2 / 3],
      range: [a, b, c],
    );
    expect(x(0), same(a));
    expect(x(0.2), same(a));
    expect(x(0.4), same(b));
    expect(x(0.6), same(b));
    expect(x(0.8), same(c));
    expect(x(1), same(c));
  });

  test('threshold.range(…) accepts an iterable', () {
    // DIVERGES(d3-scale): adapt-scale-typed-api, the typed twin of a domain
    // of strings.
    final x = scaleThresholdOf<String, int>(
      domain: ['10', '2'],
      range: {0, 1, 2},
    );
    expect(x.range, [0, 1, 2]);
  });

  test('threshold.invertExtent(y) returns the domain extent for the specified '
      'range value', () {
    final a = Object();
    final b = Object();
    final c = Object();
    // DIVERGES(d3-scale): adapt-scale-typed-api, the typed twin of a range
    // of objects; null stands for undefined.
    final x = scaleThresholdOf<num, Object>(
      domain: [1 / 3, 2 / 3],
      range: [a, b, c],
    );
    expect(x.invertExtent(a), (null, 1 / 3));
    expect(x.invertExtent(b), (1 / 3, 2 / 3));
    expect(x.invertExtent(c), (2 / 3, null));
    expect(x.invertExtent(Object()), (null, null));
  });
}
