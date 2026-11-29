// Ported from d3-scale v4.0.2 test/sqrt-test.js (ISC, Mike Bostock).

import 'dart:math' as math;

import 'package:flutter_d3_color_port/d3_color.dart';
import 'package:flutter_d3_interpolate_port/d3_interpolate.dart';
import 'package:flutter_d3_scale_port/d3_scale.dart';
import 'package:test/test.dart';

void main() {
  test('scaleSqrt() has the expected defaults', () {
    final s = scaleSqrt();
    expect(s.domain, [0, 1]);
    expect(s.range, [0, 1]);
    expect(s.clamp, false);
    expect(s.exponent, 0.5);
    // DIVERGES(d3-scale): adapt-scale-typed-api, typed default interpolator.
    expect(s.interpolate(0, 1)(0.5), 0.5);
    expect(
      interpolate<List<Object?>>([color('red')], [color('blue')])(0.5)
          .toString(),
      '[rgb(128, 0, 128)]',
    );
  });

  test('sqrt(x) maps a domain value x to a range value y', () {
    expect(scaleSqrt()(0.5), math.sqrt1_2);
  });
}
