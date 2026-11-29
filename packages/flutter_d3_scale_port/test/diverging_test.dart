// Ported from d3-scale v4.0.2 test/diverging-test.js (ISC, Mike Bostock).

import 'package:flutter_d3_scale_port/d3_scale.dart';
import 'package:test/test.dart';

double _identity(double t) => t;

double _i0(double t) => t;

double _i1(double t) => t * 2;

void main() {
  test('scaleDiverging() has the expected defaults', () {
    // DIVERGES(d3-scale): adapt-scale-typed-api, the interpolator is
    // required: the identity of upstream is passed.
    final s = scaleDiverging<double>(_identity);
    expect(s.domain, [0, 0.5, 1]);
    expect(s.interpolator(0.42), 0.42);
    expect(s.clamp, false);
    expect(s(-0.5), -0.5);
    expect(s(0), 0.0);
    expect(s(0.5), 0.5);
    expect(s(1), 1.0);
    expect(s(1.5), 1.5);
  });

  test('diverging.clamp(true) enables clamping', () {
    final s = scaleDiverging<double>(_identity)..clamp = true;
    expect(s.clamp, true);
    expect(s(-0.5), 0.0);
    expect(s(0), 0.0);
    expect(s(0.5), 0.5);
    expect(s(1), 1.0);
    expect(s(1.5), 1.0);
  });

  test('diverging.domain() coerces domain values to numbers', () {
    // DIVERGES(d3-scale): adapt-scale-typed-api, the domain takes numbers,
    // not strings.
    final s = scaleDiverging<double>(_identity)..domain = [-1.2, 0, 2.4];
    expect(s.domain, [-1.2, 0, 2.4]);
    expect(s(-1.2), 0.000);
    expect(s(0.6), 0.625);
    expect(s(2.4), 1.000);
  });

  test('diverging.domain() accepts an iterable', () {
    final s = scaleDiverging<double>(_identity)..domain = {-1.2, 0, 2.4};
    expect(s.domain, [-1.2, 0, 2.4]);
  });

  test('diverging.domain() handles a degenerate domain', () {
    final s = scaleDiverging<double>(_identity)..domain = [2, 2, 3];
    expect(s.domain, [2, 2, 3]);
    expect(s(-1.2), 0.5);
    expect(s(0.6), 0.5);
    expect(s(2.4), 0.7);
    expect((s..domain = [1, 2, 2]).domain, [1, 2, 2]);
    expect(s(-1), -1);
    expect(s(0.5), -0.25);
    expect(s(2.4), 0.5);
    expect((s..domain = [2, 2, 2]).domain, [2, 2, 2]);
    expect(s(-1), 0.5);
    expect(s(0.5), 0.5);
    expect(s(2.4), 0.5);
  });

  test('diverging.domain() handles a descending domain', () {
    final s = scaleDiverging<double>(_identity)..domain = [4, 2, 1];
    expect(s.domain, [4, 2, 1]);
    expect(s(1.2), 0.9);
    expect(s(2), 0.5);
    expect(s(3), 0.25);
  });

  test('divergingLog.domain() handles a descending domain', () {
    final s = scaleDivergingLog<double>(_identity)..domain = [3, 2, 1];
    expect(s.domain, [3, 2, 1]);
    expect(s(1.2), 1 - 0.1315172029168969);
    expect(s(2), 1 - 0.5000000000000000);
    // DIVERGES(d3-scale): platform-scale-libm-ulp, platform math.log 1-ulp
    // difference from V8 fdlibm.
    expect(s(2.8), closeTo(1 - 0.9149213210862197, 1e-12));
  });

  test('divergingLog.domain() handles a descending negative domain', () {
    final s = scaleDivergingLog<double>(_identity)..domain = [-1, -2, -3];
    expect(s.domain, [-1, -2, -3]);
    expect(s(-1.2), 0.1315172029168969);
    expect(s(-2), 0.5000000000000000);
    // DIVERGES(d3-scale): platform-scale-libm-ulp, platform math.log 1-ulp
    // difference from V8 fdlibm.
    expect(s(-2.8), closeTo(0.9149213210862197, 1e-12));
  });

  test('diverging.domain() handles a non-numeric domain', () {
    final s = scaleDiverging<double>(_identity)..domain = [double.nan, 2, 3];
    expect(s.domain[0].isNaN, true);
    expect(s(-1.2).isNaN, true);
    expect(s(0.6).isNaN, true);
    expect(s(2.4), 0.7);
    expect((s..domain = [1, double.nan, 2]).domain[1].isNaN, true);
    expect(s(-1).isNaN, true);
    expect(s(0.5).isNaN, true);
    expect(s(2.4).isNaN, true);
    expect((s..domain = [0, 1, double.nan]).domain[2].isNaN, true);
    expect(s(-1), -0.5);
    expect(s(0.5), 0.25);
    expect(s(2.4).isNaN, true);
  });

  test(
    'diverging.domain() only considers the first three elements of the domain',
    () {
      final s = scaleDiverging<double>(_identity)..domain = [-1, 100, 200, 3];
      expect(s.domain, [-1, 100, 200]);
    },
  );

  test('diverging.copy() returns an isolated copy of the scale', () {
    final s1 = scaleDiverging<double>(_identity)
      ..domain = [1, 2, 3]
      ..clamp = true;
    final s2 = s1.copy();
    expect(s2.domain, [1, 2, 3]);
    expect(s2.clamp, true);
    s1.domain = [-1, 1, 2];
    expect(s2.domain, [1, 2, 3]);
    s1.clamp = false;
    expect(s2.clamp, true);
    s2.domain = [3, 4, 5];
    expect(s1.domain, [-1, 1, 2]);
    s2.clamp = true;
    expect(s1.clamp, false);
  });

  test('diverging.range() returns the computed range', () {
    final s = scaleDiverging<double>((t) => t * 2 + 1);
    expect(s.range, [1, 2, 3]);
  });

  test('diverging.interpolator(interpolator) sets the interpolator', () {
    final s = scaleDiverging<double>(_i0);
    expect(s.interpolator, same(_i0));
    // DIVERGES(d3-scale): adapt-scale-typed-api, a setter returns nothing;
    // the cascade gives the scale.
    expect(s..interpolator = _i1, same(s));
    expect(s.interpolator, same(_i1));
    expect(s(-0.5), -1.0);
    expect(s(0), 0.0);
    expect(s(0.5), 1.0);
  });

  test('diverging.range(range) sets the interpolator', () {
    final s = scaleDiverging<double>(_identity)..range = [1, 3, 10];
    expect(s.interpolator(0.5), 3);
    expect(s.range, [1, 3, 10]);
  });

  test('diverging.range(range) ignores additional values', () {
    final s = scaleDiverging<double>(_identity)..range = [1, 3, 10, 20];
    expect(s.interpolator(0.5), 3);
    expect(s.range, [1, 3, 10]);
  });

  test('scaleDiverging(range) sets the interpolator', () {
    // DIVERGES(d3-scale): adapt-scale-typed-api, the factory takes an
    // interpolator, not a range: the range setter sets it.
    final s = scaleDiverging<double>(_identity)..range = [1, 3, 10];
    expect(s.interpolator(0.5), 3);
    expect(s.range, [1, 3, 10]);
  });
}
