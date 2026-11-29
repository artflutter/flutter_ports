// Ported from d3-scale v4.0.2 test/sequential-test.js (ISC, Mike Bostock).

import 'package:flutter_d3_scale_port/d3_scale.dart';
import 'package:test/test.dart';

double _identity(double t) => t;

double _i0(double t) => t;

double _i1(double t) => t * 2;

void main() {
  test('scaleSequential() has the expected defaults', () {
    // DIVERGES(d3-scale): adapt-scale-typed-api, the interpolator is
    // required: the identity of upstream is passed.
    final s = scaleSequential<double>(_identity);
    expect(s.domain, [0, 1]);
    expect(s.interpolator(0.42), 0.42);
    expect(s.clamp, false);
    expect(s.unknown, null);
    expect(s(-0.5), -0.5);
    expect(s(0), 0.0);
    expect(s(0.5), 0.5);
    expect(s(1), 1.0);
    expect(s(1.5), 1.5);
  });

  test('sequential.clamp(true) enables clamping', () {
    final s = scaleSequential<double>(_identity)..clamp = true;
    expect(s.clamp, true);
    expect(s(-0.5), 0.0);
    expect(s(0), 0.0);
    expect(s(0.5), 0.5);
    expect(s(1), 1.0);
    expect(s(1.5), 1.0);
  });

  test('sequential.unknown(value) sets the return value for undefined and NaN '
      'input', () {
    final s = scaleSequential<double>(_identity)..unknown = -1;
    expect(s.unknown, -1);
    // DIVERGES(d3-scale): adapt-scale-typed-api, the input is a number:
    // undefined and "N/A" have no typed form, so NaN stands for them.
    expect(s(double.nan), -1);
    expect(s(0.4), 0.4);
  });

  test('sequential.domain() coerces domain values to numbers', () {
    // DIVERGES(d3-scale): adapt-scale-typed-api, the domain takes numbers,
    // not strings.
    final s = scaleSequential<double>(_identity)..domain = [-1.2, 2.4];
    expect(s.domain, [-1.2, 2.4]);
    expect(s(-1.2), 0.0);
    expect(s(0.6), 0.5);
    expect(s(2.4), 1.0);
  });

  test('sequential.domain() accepts an iterable', () {
    // DIVERGES(d3-scale): adapt-scale-typed-api, the domain takes numbers,
    // not strings.
    final s = scaleSequential<double>(_identity)..domain = {-1.2, 2.4};
    expect(s.domain, [-1.2, 2.4]);
  });

  test('sequential.domain() handles a degenerate domain', () {
    final s = scaleSequential<double>(_identity)..domain = [2, 2];
    expect(s.domain, [2, 2]);
    expect(s(-1.2), 0.5);
    expect(s(0.6), 0.5);
    expect(s(2.4), 0.5);
  });

  test('sequential.domain() handles a non-numeric domain', () {
    final s = scaleSequential<double>(_identity)..domain = [double.nan, 2];
    expect(s.domain[0].isNaN, true);
    expect(s.domain[1], 2);
    expect(s(-1.2).isNaN, true);
    expect(s(0.6).isNaN, true);
    expect(s(2.4).isNaN, true);
  });

  test('sequential.domain() only considers the first and second element of the '
      'domain', () {
    final s = scaleSequential<double>(_identity)..domain = [-1, 100, 200];
    expect(s.domain, [-1, 100]);
  });

  test('sequential.copy() returns an isolated copy of the scale', () {
    final s1 = scaleSequential<double>(_identity)
      ..domain = [1, 3]
      ..clamp = true;
    final s2 = s1.copy();
    expect(s2.domain, [1, 3]);
    expect(s2.clamp, true);
    s1.domain = [-1, 2];
    expect(s2.domain, [1, 3]);
    s1.clamp = false;
    expect(s2.clamp, true);
    s2.domain = [3, 4];
    expect(s1.domain, [-1, 2]);
    s2.clamp = true;
    expect(s1.clamp, false);
  });

  test('sequential.interpolator(interpolator) sets the interpolator', () {
    final s = scaleSequential<double>(_i0);
    expect(s.interpolator, same(_i0));
    // DIVERGES(d3-scale): adapt-scale-typed-api, a setter returns nothing;
    // the cascade gives the scale.
    expect(s..interpolator = _i1, same(s));
    expect(s.interpolator, same(_i1));
    expect(s(-0.5), -1.0);
    expect(s(0), 0.0);
    expect(s(0.5), 1.0);
  });

  test('sequential.range() returns the computed range', () {
    final s = scaleSequential<double>((t) => t * 2 + 1);
    expect(s.range, [1, 3]);
  });

  test('sequential.range(range) sets the interpolator', () {
    final s = scaleSequential<double>(_identity)..range = [1, 3];
    expect(s.interpolator(0.5), 2);
    expect(s.range, [1, 3]);
  });

  test('sequential.range(range) ignores additional values', () {
    final s = scaleSequential<double>(_identity)..range = [1, 3, 10];
    expect(s.interpolator(0.5), 2);
    expect(s.range, [1, 3]);
  });

  test('scaleSequential(range) sets the interpolator', () {
    // DIVERGES(d3-scale): adapt-scale-typed-api, the factory takes an
    // interpolator, not a range: the range setter sets it.
    final s = scaleSequential<double>(_identity)..range = [1, 3];
    expect(s.interpolator(0.5), 2);
    expect(s.range, [1, 3]);
  });
}
