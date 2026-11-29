// Ported from d3-scale v4.0.2 test/radial-test.js (ISC, Mike Bostock).

import 'package:flutter_d3_scale_port/d3_scale.dart';
import 'package:test/test.dart';

void main() {
  test('scaleRadial() has the expected defaults', () {
    final s = scaleRadial();
    expect(s.domain, [0, 1]);
    expect(s.range, [0, 1]);
    expect(s.clamp, false);
    expect(s.round, false);
  });

  test('scaleRadial(range) sets the range', () {
    final s = scaleRadial(range: [100, 200]);
    expect(s.domain, [0, 1]);
    expect(s.range, [100, 200]);
    expect(s(0.5), 158.11388300841898);
  });

  test('scaleRadial(domain, range) sets the range', () {
    final s = scaleRadial(domain: [1, 2], range: [10, 20]);
    expect(s.domain, [1, 2]);
    expect(s.range, [10, 20]);
    expect(s(1.5), 15.811388300841896);
  });

  test('radial(x) maps a domain value x to a range value y', () {
    expect(scaleRadial(range: [1, 2])(0.5), 1.5811388300841898);
  });

  test('radial(x) ignores extra range values if the domain is smaller than '
      'the range', () {
    expect(
      (scaleRadial()
        ..domain = [-10, 0]
        ..range = [2, 3, 4]
        ..clamp = true)(-5),
      2.5495097567963922,
    );
    expect(
      (scaleRadial()
        ..domain = [-10, 0]
        ..range = [2, 3, 4]
        ..clamp = true)(50),
      3,
    );
  });

  test('radial(x) ignores extra domain values if the range is smaller than '
      'the domain', () {
    expect(
      (scaleRadial()
        ..domain = [-10, 0, 100]
        ..range = [2, 3]
        ..clamp = true)(-5),
      2.5495097567963922,
    );
    expect(
      (scaleRadial()
        ..domain = [-10, 0, 100]
        ..range = [2, 3]
        ..clamp = true)(50),
      3,
    );
  });

  test('radial(x) maps an empty domain to the middle of the range', () {
    expect(
      (scaleRadial()
        ..domain = [0, 0]
        ..range = [1, 2])(0),
      1.5811388300841898,
    );
    expect(
      (scaleRadial()
        ..domain = [0, 0]
        ..range = [2, 1])(1),
      1.5811388300841898,
    );
  });

  test('radial(x) can map a bilinear domain with two values to the '
      'corresponding range', () {
    final s = scaleRadial()..domain = [1, 2];
    expect(s.domain, [1, 2]);
    expect(s(0.5), -0.7071067811865476);
    expect(s(1.0), 0.0);
    expect(s(1.5), 0.7071067811865476);
    expect(s(2.0), 1.0);
    expect(s(2.5), 1.224744871391589);
    expect(s.invert(-0.5), 0.75);
    expect(s.invert(0.0), 1.0);
    expect(s.invert(0.5), 1.25);
    expect(s.invert(1.0), 2.0);
    expect(s.invert(1.5), 3.25);
  });

  test('radial(NaN) returns undefined', () {
    final s = scaleRadial();
    // DIVERGES(d3-scale): adapt-scale-typed-api, a double result: NaN, not
    // undefined, with no unknown value; no undefined, text or object input.
    expect(s(double.nan).isNaN, true);
    expect(s.unknown, isNull);
  });

  test('radial.unknown(unknown)(NaN) returns the specified unknown value', () {
    // DIVERGES(d3-scale): adapt-scale-typed-api, the unknown value is a
    // double, not the text "foo".
    expect((scaleRadial()..unknown = 42)(double.nan), 42);
  });

  test('radial(x) can handle a negative range', () {
    expect(scaleRadial(range: [-1, -2])(0.5), -1.5811388300841898);
  });

  test('radial(x) can clamp negative values', () {
    expect((scaleRadial(range: [-1, -2])..clamp = true)(-0.5), -1);
    expect((scaleRadial()..clamp = true)(-0.5), 0);
    expect(
      (scaleRadial(domain: [-0.25, 0], range: [1, 2])..clamp = true)(-0.5),
      1,
    );
  });
}
