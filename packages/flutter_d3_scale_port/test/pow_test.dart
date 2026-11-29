// Ported from d3-scale v4.0.2 test/pow-test.js (ISC, Mike Bostock).
// ignore_for_file: avoid_redundant_argument_values

import 'dart:math' as math;

import 'package:flutter_d3_color_port/d3_color.dart';
import 'package:flutter_d3_interpolate_port/d3_interpolate.dart';
import 'package:flutter_d3_scale_port/d3_scale.dart';
import 'package:test/test.dart';

import 'asserts.dart';
import 'date.dart';
import 'roundEpsilon.dart';

/// The value at 0.5 of a power scale of the colors [a] and [b], as a text.
String _mid(String a, String b) =>
    scalePowOf<Color>(range: [color(a)!, color(b)!])(0.5).toString();

/// A power scale of the colors red, white and green.
ScalePow<Color> _colors() =>
    scalePowOf<Color>(range: [color('red')!, color('white')!, color('green')!]);

/// An interpolator of `<number>px` texts: the typed stand-in of the
/// `interpolateString` of upstream, which the generic `interpolate` of the
/// port does not choose for a [String].
String Function(double) _interpolatePx(String a, String b) {
  final x = double.parse(a.substring(0, a.length - 2));
  final y = double.parse(b.substring(0, b.length - 2));
  return (t) {
    final v = x * (1 - t) + y * t;
    return '${v == v.truncateToDouble() ? v.toInt() : v}px';
  };
}

void main() {
  test('scalePow() has the expected defaults', () {
    final s = scalePow();
    expect(s.domain, [0, 1]);
    expect(s.range, [0, 1]);
    expect(s.clamp, false);
    expect(s.exponent, 1);
    // DIVERGES(d3-scale): adapt-scale-typed-api, typed default interpolator;
    // the object of an array becomes a list of colors.
    expect(s.interpolate(0, 1)(0.5), 0.5);
    expect(
      interpolate<List<Object?>>([color('red')], [color('blue')])(0.5)
          .toString(),
      '[rgb(128, 0, 128)]',
    );
  });

  test('pow(x) maps a domain value x to a range value y', () {
    expect((scalePow()..exponent = 0.5)(0.5), math.sqrt1_2);
  });

  test('pow(x) ignores extra range values if the domain is smaller than the '
      'range', () {
    // DIVERGES(d3-scale): adapt-scale-typed-api, a range of colors, not
    // texts.
    expect(
      (_colors()
            ..domain = [-10, 0]
            ..clamp = true)(-5)
          .toString(),
      'rgb(255, 128, 128)',
    );
    expect(
      (_colors()
            ..domain = [-10, 0]
            ..clamp = true)(50)
          .toString(),
      'rgb(255, 255, 255)',
    );
  });

  test('pow(x) ignores extra domain values if the range is smaller than the '
      'domain', () {
    // DIVERGES(d3-scale): adapt-scale-typed-api, a range of colors, not
    // texts.
    ScalePow<Color> s() =>
        scalePowOf<Color>(range: [color('red')!, color('white')!])
          ..domain = [-10, 0, 100];
    expect((s()..clamp = true)(-5).toString(), 'rgb(255, 128, 128)');
    expect((s()..clamp = true)(50).toString(), 'rgb(255, 255, 255)');
  });

  test('pow(x) maps an empty domain to the middle of the range', () {
    expect(
      (scalePow()
        ..domain = [0, 0]
        ..range = [1, 2])(0),
      1.5,
    );
    expect(
      (scalePow()
        ..domain = [0, 0]
        ..range = [2, 1])(1),
      1.5,
    );
  });

  test('pow(x) can map a bipow domain with two values to the corresponding '
      'range', () {
    final s = scalePow()..domain = [1, 2];
    expect(s.domain, [1, 2]);
    expect(s(0.5), -0.5);
    expect(s(1.0), 0.0);
    expect(s(1.5), 0.5);
    expect(s(2.0), 1.0);
    expect(s(2.5), 1.5);
    expect(s.invert(-0.5), 0.5);
    expect(s.invert(0.0), 1.0);
    expect(s.invert(0.5), 1.5);
    expect(s.invert(1.0), 2.0);
    expect(s.invert(1.5), 2.5);
  });

  test('pow(x) can map a polypow domain with more than two values to the '
      'corresponding range', () {
    // DIVERGES(d3-scale): adapt-scale-typed-api, a range of colors, not
    // texts, and a second scale for the range of numbers.
    final c = _colors()..domain = [-10, 0, 100];
    expect(c.domain, [-10, 0, 100]);
    expect(c(-5).toString(), 'rgb(255, 128, 128)');
    expect(c(50).toString(), 'rgb(128, 192, 128)');
    expect(c(75).toString(), 'rgb(64, 160, 64)');
    final s = scalePow()
      ..domain = [4, 2, 1]
      ..range = [1, 2, 4];
    expect(s(1.5), 3);
    expect(s(3), 1.5);
    expect(s.invert(1.5), 3);
    expect(s.invert(3), 1.5);
    s
      ..domain = [1, 2, 4]
      ..range = [4, 2, 1];
    expect(s(1.5), 3);
    expect(s(3), 1.5);
    expect(s.invert(1.5), 3);
    expect(s.invert(3), 1.5);
  });

  test('pow.invert(y) maps a range value y to a domain value x', () {
    expect((scalePow()..range = [1, 2]).invert(1.5), 0.5);
  });

  test('pow.invert(y) maps an empty range to the middle of the domain', () {
    expect(
      (scalePow()
            ..domain = [1, 2]
            ..range = [0, 0])
          .invert(0),
      1.5,
    );
    expect(
      (scalePow()
            ..domain = [2, 1]
            ..range = [0, 0])
          .invert(1),
      1.5,
    );
  });

  test('pow.invert(y) coerces range values to numbers', () {
    // DIVERGES(d3-scale): adapt-scale-typed-api, no texts of numbers; a
    // range of dates converts to their times, the input is a time.
    expect((scalePow()..range = [0, 2]).invert(1), 0.5);
    expect(
      scalePowOf<DateTime>(range: [local(1990), local(1991)])
          .invert(local(1990, 6, 2, 13).millisecondsSinceEpoch),
      0.5,
    );
  });

  test('pow.invert(y) returns NaN if the range is not coercible to '
      'number', () {
    // DIVERGES(d3-scale): adapt-scale-typed-api, colors, not texts; the
    // input "#999" is NaN as a number.
    expect(
      scalePowOf<Color>(range: [color('#000')!, color('#fff')!])
          .invert(double.nan)
          .isNaN,
      true,
    );
    expect(
      scalePowOf<Object>(range: [0.0, color('#fff')!]).invert(0.5).isNaN,
      true,
    );
  });

  test('pow.exponent(exponent) sets the exponent to the specified value', () {
    final x = scalePow()
      ..exponent = 0.5
      ..domain = [1, 2];
    assertInDelta(x(1), 0, 1e-6);
    assertInDelta(x(1.5), 0.5425821, 1e-6);
    assertInDelta(x(2), 1, 1e-6);
    expect(x.exponent, 0.5);
    x
      ..exponent = 2
      ..domain = [1, 2];
    assertInDelta(x(1), 0, 1e-6);
    assertInDelta(x(1.5), 0.41666667, 1e-6);
    assertInDelta(x(2), 1, 1e-6);
    expect(x.exponent, 2);
    x
      ..exponent = -1
      ..domain = [1, 2];
    assertInDelta(x(1), 0, 1e-6);
    assertInDelta(x(1.5), 0.6666667, 1e-6);
    assertInDelta(x(2), 1, 1e-6);
    expect(x.exponent, -1);
  });

  test('pow.exponent(exponent) changing the exponent does not change the '
      'domain or range', () {
    final x = scalePow()
      ..domain = [1, 2]
      ..range = [3, 4]
      ..exponent = 0.5;
    expect(x.domain, [1, 2]);
    expect(x.range, [3, 4]);
    x.exponent = 2;
    expect(x.domain, [1, 2]);
    expect(x.range, [3, 4]);
    x.exponent = -1;
    expect(x.domain, [1, 2]);
    expect(x.range, [3, 4]);
  });

  test('pow.domain(domain) accepts an array of numbers', () {
    expect((scalePow()..domain = []).domain, <double>[]);
    expect((scalePow()..domain = [1, 0]).domain, [1, 0]);
    expect((scalePow()..domain = [1, 2, 3]).domain, [1, 2, 3]);
  });

  test('pow.domain(domain) coerces domain values to numbers', () {
    // DIVERGES(d3-scale): adapt-scale-typed-api, the domain takes numbers:
    // dates as their times, no texts or Number objects.
    final times = [
      local(1990).millisecondsSinceEpoch,
      local(1991).millisecondsSinceEpoch,
    ];
    expect((scalePow()..domain = times).domain, times);
    if (isAmericaLosAngeles) {
      expect(times, [631180800000, 662716800000]);
    }
    expect((scalePow()..domain = [0.0, 1.0]).domain, [0, 1]);
    expect((scalePow()..domain = [0, 1]).domain, [0, 1]);
  });

  test('pow.domain(domain) makes a copy of domain values', () {
    final d = [1, 2];
    final s = scalePow()..domain = d;
    expect(s.domain, [1, 2]);
    d.add(3);
    expect(s.domain, [1, 2]);
    expect(d, [1, 2, 3]);
  });

  test('pow.domain() returns a copy of domain values', () {
    final s = scalePow();
    final d = s.domain;
    expect(d, [0, 1]);
    d.add(3);
    expect(s.domain, [0, 1]);
  });

  test('pow.range(range) does not coerce range to numbers', () {
    // DIVERGES(d3-scale): adapt-scale-typed-api, a range of texts needs an
    // interpolator factory of texts (no interpolateString in the generic
    // interpolate).
    final s = scalePowOf<String>(
      range: ['0px', '2px'],
      interpolate: _interpolatePx,
    );
    expect(s.range, ['0px', '2px']);
    expect(s(0.5), '1px');
  });

  test('pow.range(range) can accept range values as colors', () {
    // DIVERGES(d3-scale): adapt-scale-typed-api, colors parsed from texts.
    expect(_mid('red', 'blue'), 'rgb(128, 0, 128)');
    expect(_mid('#ff0000', '#0000ff'), 'rgb(128, 0, 128)');
    expect(_mid('#f00', '#00f'), 'rgb(128, 0, 128)');
    expect(_mid('rgb(255,0,0)', 'hsl(240,100%,50%)'), 'rgb(128, 0, 128)');
    expect(_mid('rgb(100%,0%,0%)', 'hsl(240,100%,50%)'), 'rgb(128, 0, 128)');
    expect(_mid('hsl(0,100%,50%)', 'hsl(240,100%,50%)'), 'rgb(128, 0, 128)');
  });

  test('pow.range(range) can accept range values as arrays or objects', () {
    // DIVERGES(d3-scale): adapt-scale-typed-api, no object interpolation;
    // lists of colors.
    expect(
      scalePowOf<List<Object?>>(
        range: [
          [color('red')],
          [color('blue')],
        ],
      )(0.5).toString(),
      '[rgb(128, 0, 128)]',
    );
  });

  test('pow.range(range) makes a copy of range values', () {
    final r = [1.0, 2.0];
    final s = scalePow()..range = r;
    expect(s.range, [1, 2]);
    r.add(3);
    expect(s.range, [1, 2]);
    expect(r, [1, 2, 3]);
  });

  test('pow.range() returns a copy of range values', () {
    final s = scalePow();
    final r = s.range;
    expect(r, [0, 1]);
    r.add(3);
    expect(s.range, [0, 1]);
  });

  test('pow.rangeRound(range) is an alias for '
      'pow.range(range).interpolate(interpolateRound)', () {
    expect(scalePow().rangeRound([0, 10])(0.59), 6);
  });

  test('pow.clamp() is false by default', () {
    expect(scalePow().clamp, false);
    expect((scalePow()..range = [10, 20])(2), 30);
    expect((scalePow()..range = [10, 20])(-1), 0);
    expect((scalePow()..range = [10, 20]).invert(30), 2);
    expect((scalePow()..range = [10, 20]).invert(0), -1);
  });

  test('pow.clamp(true) restricts output values to the range', () {
    expect(
      (scalePow()
        ..clamp = true
        ..range = [10, 20])(2),
      20,
    );
    expect(
      (scalePow()
        ..clamp = true
        ..range = [10, 20])(-1),
      10,
    );
  });

  test('pow.clamp(true) restricts input values to the domain', () {
    expect(
      (scalePow()
            ..clamp = true
            ..range = [10, 20])
          .invert(30),
      1,
    );
    expect(
      (scalePow()
            ..clamp = true
            ..range = [10, 20])
          .invert(0),
      0,
    );
  });

  test('pow.clamp(clamp) coerces the specified clamp value to a boolean', () {
    // DIVERGES(d3-scale): adapt-scale-typed-api, the clamp is a bool; no
    // texts or numbers to coerce.
    expect((scalePow()..clamp = true).clamp, true);
    expect((scalePow()..clamp = false).clamp, false);
  });

  test('pow.interpolate(interpolate) takes a custom interpolator '
      'factory', () {
    Object Function(double) interpolate(Object a, Object b) =>
        (t) => [a, b, t];
    final s = scalePowOf<Object>(range: ['a', 'b'])
      ..domain = [10, 20]
      ..interpolate = interpolate;
    expect(s.interpolate, same(interpolate));
    expect(s(15), ['a', 'b', 0.5]);
  });

  test('pow.nice() is an alias for pow.nice(10)', () {
    expect((scalePow()..domain = [0, 0.96]).nice().domain, [0, 1]);
    expect((scalePow()..domain = [0, 96]).nice().domain, [0, 100]);
  });

  test('pow.nice(count) extends the domain to match the desired ticks', () {
    expect((scalePow()..domain = [0, 0.96]).nice(10).domain, [0, 1]);
    expect((scalePow()..domain = [0, 96]).nice(10).domain, [0, 100]);
    expect((scalePow()..domain = [0.96, 0]).nice(10).domain, [1, 0]);
    expect((scalePow()..domain = [96, 0]).nice(10).domain, [100, 0]);
    expect((scalePow()..domain = [0, -0.96]).nice(10).domain, [0, -1]);
    expect((scalePow()..domain = [0, -96]).nice(10).domain, [0, -100]);
    expect((scalePow()..domain = [-0.96, 0]).nice(10).domain, [-1, 0]);
    expect((scalePow()..domain = [-96, 0]).nice(10).domain, [-100, 0]);
  });

  test('pow.nice(count) nices the domain, extending it to round numbers', () {
    expect((scalePow()..domain = [1.1, 10.9]).nice(10).domain, [1, 11]);
    expect((scalePow()..domain = [10.9, 1.1]).nice(10).domain, [11, 1]);
    expect((scalePow()..domain = [0.7, 11.001]).nice(10).domain, [0, 12]);
    expect((scalePow()..domain = [123.1, 6.7]).nice(10).domain, [130, 0]);
    expect((scalePow()..domain = [0, 0.49]).nice(10).domain, [0, 0.5]);
  });

  test('pow.nice(count) has no effect on degenerate domains', () {
    expect((scalePow()..domain = [0, 0]).nice(10).domain, [0, 0]);
    expect((scalePow()..domain = [0.5, 0.5]).nice(10).domain, [0.5, 0.5]);
  });

  test('pow.nice(count) nicing a polypow domain only affects the '
      'extent', () {
    expect((scalePow()..domain = [1.1, 1, 2, 3, 10.9]).nice(10).domain, [
      1,
      1,
      2,
      3,
      11,
    ]);
    expect((scalePow()..domain = [123.1, 1, 2, 3, -0.9]).nice(10).domain, [
      130,
      1,
      2,
      3,
      -10,
    ]);
  });

  test('pow.nice(count) accepts a tick count to control nicing step', () {
    expect((scalePow()..domain = [12, 87]).nice(5).domain, [0, 100]);
    expect((scalePow()..domain = [12, 87]).nice(10).domain, [10, 90]);
    expect((scalePow()..domain = [12, 87]).nice(100).domain, [12, 87]);
  });

  test('pow.ticks(count) returns the expected ticks for an ascending '
      'domain', () {
    final s = scalePow();
    List<double> t(int count) => s.ticks(count).map(roundEpsilon).toList();
    expect(t(10), [0.0, 0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9, 1.0]);
    expect(t(9), [0.0, 0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9, 1.0]);
    expect(t(8), [0.0, 0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9, 1.0]);
    expect(t(7), [0.0, 0.2, 0.4, 0.6, 0.8, 1.0]);
    expect(t(6), [0.0, 0.2, 0.4, 0.6, 0.8, 1.0]);
    expect(t(5), [0.0, 0.2, 0.4, 0.6, 0.8, 1.0]);
    expect(t(4), [0.0, 0.2, 0.4, 0.6, 0.8, 1.0]);
    expect(t(3), [0.0, 0.5, 1.0]);
    expect(t(2), [0.0, 0.5, 1.0]);
    expect(t(1), [0.0, 1.0]);
    s.domain = [-100, 100];
    expect(s.ticks(10), [-100, -80, -60, -40, -20, 0, 20, 40, 60, 80, 100]);
    expect(s.ticks(9), [-100, -80, -60, -40, -20, 0, 20, 40, 60, 80, 100]);
    expect(s.ticks(8), [-100, -80, -60, -40, -20, 0, 20, 40, 60, 80, 100]);
    expect(s.ticks(7), [-100, -80, -60, -40, -20, 0, 20, 40, 60, 80, 100]);
    expect(s.ticks(6), [-100, -50, 0, 50, 100]);
    expect(s.ticks(5), [-100, -50, 0, 50, 100]);
    expect(s.ticks(4), [-100, -50, 0, 50, 100]);
    expect(s.ticks(3), [-100, -50, 0, 50, 100]);
    expect(s.ticks(2), [-100, 0, 100]);
    expect(s.ticks(1), [0]);
  });

  test('pow.ticks(count) returns the expected ticks for a descending '
      'domain', () {
    final s = scalePow()..domain = [1, 0];
    List<double> t(int count) => s.ticks(count).map(roundEpsilon).toList();
    List<num> r(List<num> values) => values.reversed.toList();
    expect(t(10), r([0.0, 0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9, 1.0]));
    expect(t(9), r([0.0, 0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9, 1.0]));
    expect(t(8), r([0.0, 0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9, 1.0]));
    expect(t(7), r([0.0, 0.2, 0.4, 0.6, 0.8, 1.0]));
    expect(t(6), r([0.0, 0.2, 0.4, 0.6, 0.8, 1.0]));
    expect(t(5), r([0.0, 0.2, 0.4, 0.6, 0.8, 1.0]));
    expect(t(4), r([0.0, 0.2, 0.4, 0.6, 0.8, 1.0]));
    expect(t(3), r([0.0, 0.5, 1.0]));
    expect(t(2), r([0.0, 0.5, 1.0]));
    expect(t(1), r([0.0, 1.0]));
    s.domain = [100, -100];
    expect(s.ticks(10), r([-100, -80, -60, -40, -20, 0, 20, 40, 60, 80, 100]));
    expect(s.ticks(9), r([-100, -80, -60, -40, -20, 0, 20, 40, 60, 80, 100]));
    expect(s.ticks(8), r([-100, -80, -60, -40, -20, 0, 20, 40, 60, 80, 100]));
    expect(s.ticks(7), r([-100, -80, -60, -40, -20, 0, 20, 40, 60, 80, 100]));
    expect(s.ticks(6), r([-100, -50, 0, 50, 100]));
    expect(s.ticks(5), r([-100, -50, 0, 50, 100]));
    expect(s.ticks(4), r([-100, -50, 0, 50, 100]));
    expect(s.ticks(3), r([-100, -50, 0, 50, 100]));
    expect(s.ticks(2), r([-100, 0, 100]));
    expect(s.ticks(1), r([0]));
  });

  test('pow.ticks(count) returns the expected ticks for a polypow '
      'domain', () {
    final s = scalePow()..domain = [0, 0.25, 0.9, 1];
    List<double> t(int count) => s.ticks(count).map(roundEpsilon).toList();
    expect(t(10), [0.0, 0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9, 1.0]);
    expect(t(9), [0.0, 0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9, 1.0]);
    expect(t(8), [0.0, 0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9, 1.0]);
    expect(t(7), [0.0, 0.2, 0.4, 0.6, 0.8, 1.0]);
    expect(t(6), [0.0, 0.2, 0.4, 0.6, 0.8, 1.0]);
    expect(t(5), [0.0, 0.2, 0.4, 0.6, 0.8, 1.0]);
    expect(t(4), [0.0, 0.2, 0.4, 0.6, 0.8, 1.0]);
    expect(t(3), [0.0, 0.5, 1.0]);
    expect(t(2), [0.0, 0.5, 1.0]);
    expect(t(1), [0.0, 1.0]);
    s.domain = [-100, 0, 100];
    expect(s.ticks(10), [-100, -80, -60, -40, -20, 0, 20, 40, 60, 80, 100]);
    expect(s.ticks(9), [-100, -80, -60, -40, -20, 0, 20, 40, 60, 80, 100]);
    expect(s.ticks(8), [-100, -80, -60, -40, -20, 0, 20, 40, 60, 80, 100]);
    expect(s.ticks(7), [-100, -80, -60, -40, -20, 0, 20, 40, 60, 80, 100]);
    expect(s.ticks(6), [-100, -50, 0, 50, 100]);
    expect(s.ticks(5), [-100, -50, 0, 50, 100]);
    expect(s.ticks(4), [-100, -50, 0, 50, 100]);
    expect(s.ticks(3), [-100, -50, 0, 50, 100]);
    expect(s.ticks(2), [-100, 0, 100]);
    expect(s.ticks(1), [0]);
  });

  test('pow.ticks(count) returns the empty array if count is not a positive '
      'integer', () {
    final s = scalePow();
    expect(s.ticks(double.nan), <double>[]);
    expect(s.ticks(0), <double>[]);
    expect(s.ticks(-1), <double>[]);
    expect(s.ticks(double.infinity), <double>[]);
  });

  test('pow.ticks() is an alias for pow.ticks(10)', () {
    final s = scalePow();
    expect(s.ticks(), s.ticks(10));
  });

  test('pow.tickFormat() is an alias for pow.tickFormat(10)', () {
    expect(scalePow().tickFormat()(0.2), '0.2');
    expect((scalePow()..domain = [-100, 100]).tickFormat()(-20), '−20');
  });

  test('pow.tickFormat(count) returns a format suitable for the ticks', () {
    expect(scalePow().tickFormat(10)(0.2), '0.2');
    expect(scalePow().tickFormat(20)(0.2), '0.20');
    expect((scalePow()..domain = [-100, 100]).tickFormat(10)(-20), '−20');
  });

  test('pow.tickFormat(count, specifier) sets the appropriate fixed precision '
      'if not specified', () {
    expect(scalePow().tickFormat(10, '+f')(0.2), '+0.2');
    expect(scalePow().tickFormat(20, '+f')(0.2), '+0.20');
    expect(scalePow().tickFormat(10, '+%')(0.2), '+20%');
    expect(
      (scalePow()..domain = [0.19, 0.21]).tickFormat(10, '+%')(0.2),
      '+20.0%',
    );
  });

  test('pow.tickFormat(count, specifier) sets the appropriate round precision '
      'if not specified', () {
    final s = scalePow()..domain = [0, 9];
    expect(s.tickFormat(10, '')(2.10), '2');
    expect(s.tickFormat(100, '')(2.01), '2');
    expect(s.tickFormat(100, '')(2.11), '2.1');
    expect(s.tickFormat(10, 'e')(2.10), '2e+0');
    expect(s.tickFormat(100, 'e')(2.01), '2.0e+0');
    expect(s.tickFormat(100, 'e')(2.11), '2.1e+0');
    expect(s.tickFormat(10, 'g')(2.10), '2');
    expect(s.tickFormat(100, 'g')(2.01), '2.0');
    expect(s.tickFormat(100, 'g')(2.11), '2.1');
    expect(s.tickFormat(10, 'r')(2.10e6), '2000000');
    expect(s.tickFormat(100, 'r')(2.01e6), '2000000');
    expect(s.tickFormat(100, 'r')(2.11e6), '2100000');
    expect((scalePow()..domain = [0, 0.9]).tickFormat(10, 'p')(0.210), '20%');
    expect(
      (scalePow()..domain = [0.19, 0.21]).tickFormat(10, 'p')(0.201),
      '20.1%',
    );
  });

  test('pow.tickFormat(count, specifier) sets the appropriate prefix '
      'precision if not specified', () {
    final s = scalePow()..domain = [0, 1e6];
    expect(s.tickFormat(10, r'$s')(0.51e6), r'$0.5M');
    expect(s.tickFormat(100, r'$s')(0.501e6), r'$0.50M');
  });

  test('pow.copy() returns a copy with changes to the domain are '
      'isolated', () {
    final x = scalePow();
    final y = x.copy();
    x.domain = [1, 2];
    expect(y.domain, [0, 1]);
    expect(x(1), 0);
    expect(y(1), 1);
    y.domain = [2, 3];
    expect(x(2), 1);
    expect(y(2), 0);
    expect(x.domain, [1, 2]);
    expect(y.domain, [2, 3]);
    final y2 = (x..domain = [1, 1.9]).copy();
    x.nice(5);
    expect(x.domain, [1, 2]);
    expect(y2.domain, [1, 1.9]);
  });

  test('pow.copy() returns a copy with changes to the range are isolated', () {
    final x = scalePow();
    final y = x.copy();
    x.range = [1, 2];
    expect(x.invert(1), 0);
    expect(y.invert(1), 1);
    expect(y.range, [0, 1]);
    y.range = [2, 3];
    expect(x.invert(2), 1);
    expect(y.invert(2), 0);
    expect(x.range, [1, 2]);
    expect(y.range, [2, 3]);
  });

  test('pow.copy() returns a copy with changes to the interpolator are '
      'isolated', () {
    // DIVERGES(d3-scale): adapt-scale-typed-api, a range of colors, not
    // texts: the constant interpolator gives the color blue.
    final blue = color('blue')!;
    final x = scalePowOf<Color>(range: [color('red')!, blue]);
    final y = x.copy();
    final i0 = x.interpolate;
    Color Function(double) i1(Color a, Color b) =>
        (_) => b;
    x.interpolate = i1;
    expect(y.interpolate, same(i0));
    expect(x(0.5), same(blue));
    expect(y(0.5).toString(), 'rgb(128, 0, 128)');
  });

  test('pow.copy() returns a copy with changes to clamping are isolated', () {
    final x = scalePow()..clamp = true;
    final y = x.copy();
    x.clamp = false;
    expect(x(2), 2);
    expect(y(2), 1);
    expect(y.clamp, true);
    y.clamp = false;
    expect(x(2), 2);
    expect(y(2), 2);
    expect(x.clamp, false);
  });

  test('pow().clamp(true).invert(x) cannot return a value outside the '
      'domain', () {
    final x = scalePow()
      ..exponent = 0.5
      ..domain = [1, 20]
      ..clamp = true;
    expect(x.invert(0), 1);
    expect(x.invert(1), 20);
  });

  test('scaleSqrt() is an alias for pow().exponent(0.5)', () {
    final s = scaleSqrt();
    expect(s.exponent, 0.5);
    assertInDelta(s(0.5), math.sqrt1_2, 1e-6);
    assertInDelta(s.invert(math.sqrt1_2), 0.5, 1e-6);
  });
}
