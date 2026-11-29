// Ported from d3-scale v4.0.2 test/log-test.js (ISC, Mike Bostock).

import 'dart:math' as math;

import 'package:flutter_d3_color_port/d3_color.dart';
import 'package:flutter_d3_interpolate_port/d3_interpolate.dart';
import 'package:flutter_d3_scale_port/d3_scale.dart';
import 'package:test/test.dart';

import 'asserts.dart';
import 'date.dart';
import 'roundEpsilon.dart';

// DIVERGES(d3-scale): adapt-scale-typed-api, no interpolateObject in Dart.
Map<String, Color> Function(double) _interpolateObject(
  Map<String, Color> a,
  Map<String, Color> b,
) {
  final i = {for (final k in b.keys) k: interpolate<Color>(a[k]!, b[k]!)};
  return (t) => {for (final e in i.entries) e.key: e.value(t)};
}

/// The time of the date of [year], the 0-based [month] and [day] in
/// `America/Los_Angeles` (the `TZ` of the upstream tests), on any host.
///
/// The US rules of 1987 to 2006: PDT (UTC-7) from the first Sunday of April
/// at 2:00 to the last Sunday of October at 2:00, else PST (UTC-8).
// DIVERGES(d3-scale): platform-scale-tz-tests, fixed America/Los_Angeles.
int _time(int year, int month, int day, [int hours = 0]) {
  final t = utc(year, month, day, hours);
  final april = utc(year, 3, 1 + (7 - utc(year, 3).weekday) % 7, 2);
  final october = utc(year, 9, 31 - utc(year, 9, 31).weekday % 7, 2);
  final pdt = !t.isBefore(april) && t.isBefore(october);
  return t.millisecondsSinceEpoch + (pdt ? 7 : 8) * 3600000;
}

/// The date of [_time] as a UTC [DateTime].
DateTime _date(int year, int month, int day) =>
    DateTime.fromMillisecondsSinceEpoch(_time(year, month, day), isUtc: true);

/// A log scale of the colors [range] (upstream `range([...])` of CSS texts).
ScaleLog<Color> _colors(List<String> range) =>
    scaleLogOf<Color>(range: [for (final c in range) color(c)!]);

void main() {
  test('scaleLog() has the expected defaults', () {
    final x = scaleLog();
    expect(x.domain, [1, 10]);
    expect(x.range, [0, 1]);
    expect(x.clamp, false);
    expect(x.base, 10);
    // DIVERGES(d3-scale): adapt-scale-typed-api, typed default interpolator.
    expect(x.interpolate(0, 1)(0.5), 0.5);
    expect(
      interpolate<List<Object?>>([color('red')], [color('blue')])(0.5)
          .toString(),
      '[rgb(128, 0, 128)]',
    );
    assertInDelta(x(5), 0.69897);
    assertInDelta(x.invert(0.69897), 5);
    assertInDelta(x(3.162278), 0.5);
    assertInDelta(x.invert(0.5), 3.162278);
  });

  test('log.domain(…) coerces values to numbers', () {
    // DIVERGES(d3-scale): adapt-scale-typed-api, dates as their times.
    final x = scaleLog()..domain = [_time(1990, 0, 1), _time(1991, 0, 1)];
    expect(x.domain[0], isA<double>());
    expect(x.domain[1], isA<double>());
    assertInDelta(x(_time(1989, 9, 20)), -0.2061048);
    assertInDelta(x(_time(1990, 0, 1)), 0.0000000);
    assertInDelta(x(_time(1990, 2, 15)), 0.2039385);
    assertInDelta(x(_time(1990, 4, 27)), 0.4057544);
    assertInDelta(x(_time(1991, 0, 1)), 1.0000000);
    assertInDelta(x(_time(1991, 2, 15)), 1.1942797);
    // DIVERGES(d3-scale): adapt-scale-typed-api, int values, not strings.
    x.domain = <int>[1, 10];
    expect(x.domain[0], isA<double>());
    expect(x.domain[1], isA<double>());
    assertInDelta(x(5), 0.69897);
    // DIVERGES(d3-scale): adapt-scale-typed-api, num values, not Number.
    x.domain = <num>[1, 10];
    expect(x.domain[0], isA<double>());
    expect(x.domain[1], isA<double>());
    assertInDelta(x(5), 0.69897);
  });

  test('log.domain(…) can take negative values', () {
    final x = scaleLog()..domain = [-100, -1];
    expect(x.ticks().map(x.tickFormat(double.infinity)).toList(), [
      '−100',
      '−90', '−80', '−70', '−60', '−50', '−40', '−30', '−20', '−10', //
      '−9', '−8', '−7', '−6', '−5', '−4', '−3', '−2', '−1',
    ]);
    assertInDelta(x(-50), 0.150515);
  });

  test('log.domain(…).range(…) can take more than two values', () {
    // DIVERGES(d3-scale): adapt-scale-typed-api, colors, not CSS texts.
    final x = _colors(['red', 'white', 'green'])..domain = [0.1, 1, 100];
    expect(x(0.5).toString(), 'rgb(255, 178, 178)');
    expect(x(50).toString(), 'rgb(38, 147, 38)');
    expect(x(75).toString(), 'rgb(16, 136, 16)');
  });

  test('log.domain(…) preserves specified domain exactly, with no floating '
      'point error', () {
    final x = scaleLog()..domain = [0.1, 1000];
    expect(x.domain, [0.1, 1000]);
  });

  test('log.ticks(…) returns exact ticks, with no floating point error', () {
    expect((scaleLog()..domain = [0.15, 0.68]).ticks(), [
      0.2,
      0.3,
      0.4,
      0.5,
      0.6,
    ]);
    expect((scaleLog()..domain = [0.68, 0.15]).ticks(), [
      0.6,
      0.5,
      0.4,
      0.3,
      0.2,
    ]);
    expect((scaleLog()..domain = [-0.15, -0.68]).ticks(), [
      -0.2,
      -0.3,
      -0.4,
      -0.5,
      -0.6,
    ]);
    expect((scaleLog()..domain = [-0.68, -0.15]).ticks(), [
      -0.6,
      -0.5,
      -0.4,
      -0.3,
      -0.2,
    ]);
  });

  test('log.range(…) does not coerce values to numbers', () {
    // DIVERGES(d3-scale): adapt-scale-typed-api, a typed range of strings.
    final x = scaleLogOf<String>(range: ['0', '2']);
    expect(x.range[0], isA<String>());
    expect(x.range[1], isA<String>());
  });

  test('log.range(…) can take colors', () {
    // DIVERGES(d3-scale): adapt-scale-typed-api, colors, not CSS texts.
    final x = _colors(['red', 'blue']);
    expect(x(5).toString(), 'rgb(77, 0, 178)');
    x.range = [color('#ff0000')!, color('#0000ff')!];
    expect(x(5).toString(), 'rgb(77, 0, 178)');
    x.range = [color('#f00')!, color('#00f')!];
    expect(x(5).toString(), 'rgb(77, 0, 178)');
    x.range = [const Rgb(255, 0, 0), const Hsl(240, 1, 0.5)];
    expect(x(5).toString(), 'rgb(77, 0, 178)');
    x.range = [color('hsl(0,100%,50%)')!, color('hsl(240,100%,50%)')!];
    expect(x(5).toString(), 'rgb(77, 0, 178)');
  });

  test('log.range(…) can take arrays or objects', () {
    // DIVERGES(d3-scale): adapt-scale-typed-api, an object interpolator.
    final x = scaleLogOf<Map<String, Color>>(
      range: [
        {'color': color('red')!},
        {'color': color('blue')!},
      ],
      interpolate: _interpolateObject,
    );
    expect(x(5).map((k, v) => MapEntry(k, v.toString())), {
      'color': 'rgb(77, 0, 178)',
    });
    // DIVERGES(d3-scale): adapt-scale-typed-api, a typed range of lists.
    final y = scaleLogOf<List<Object?>>(
      range: [
        [color('red')],
        [color('blue')],
      ],
    );
    expect(y(5).toString(), '[rgb(77, 0, 178)]');
  });

  test('log.interpolate(f) sets the interpolator', () {
    // DIVERGES(d3-scale): adapt-scale-typed-api, colors, not CSS texts.
    final x = _colors(['red', 'blue']);
    expect(x.interpolate, interpolate<Color>);
    expect(x(5).toString(), 'rgb(77, 0, 178)');
    x.interpolate = interpolateHsl;
    expect(x(5).toString(), 'rgb(154, 0, 255)');
  });

  test('log(x) does not clamp by default', () {
    final x = scaleLog();
    expect(x.clamp, false);
    assertInDelta(x(0.5), -0.3010299);
    assertInDelta(x(15), 1.1760913);
  });

  test('log.clamp(true)(x) clamps to the domain', () {
    final x = scaleLog()..clamp = true;
    assertInDelta(x(-1), 0);
    assertInDelta(x(5), 0.69897);
    assertInDelta(x(15), 1);
    x.domain = [10, 1];
    assertInDelta(x(-1), 1);
    assertInDelta(x(5), 0.30103);
    assertInDelta(x(15), 0);
  });

  test('log.clamp(true).invert(y) clamps to the range', () {
    final x = scaleLog()..clamp = true;
    assertInDelta(x.invert(-0.1), 1);
    assertInDelta(x.invert(0.69897), 5);
    assertInDelta(x.invert(1.5), 10);
    x.domain = [10, 1];
    assertInDelta(x.invert(-0.1), 10);
    assertInDelta(x.invert(0.30103), 5);
    assertInDelta(x.invert(1.5), 1);
  });

  test('log(x) maps a number x to a number y', () {
    final x = scaleLog()..domain = [1, 2];
    assertInDelta(x(0.5), -1.0000000);
    assertInDelta(x(1.0), 0.0000000);
    assertInDelta(x(1.5), 0.5849625);
    assertInDelta(x(2.0), 1.0000000);
    assertInDelta(x(2.5), 1.3219281);
  });

  test('log.invert(y) maps a number y to a number x', () {
    final x = scaleLog()..domain = [1, 2];
    assertInDelta(x.invert(-1.0000000), 0.5);
    assertInDelta(x.invert(0.0000000), 1.0);
    assertInDelta(x.invert(0.5849625), 1.5);
    assertInDelta(x.invert(1.0000000), 2.0);
    assertInDelta(x.invert(1.3219281), 2.5);
  });

  test('log.invert(y) coerces y to number', () {
    // DIVERGES(d3-scale): adapt-scale-typed-api, numbers, not strings.
    final x = scaleLog()..range = [0, 2];
    assertInDelta(x.invert(1), 3.1622777);
    // DIVERGES(d3-scale): adapt-scale-typed-api, a typed range of dates.
    final y = scaleLogOf<DateTime>(
      range: [_date(1990, 0, 1), _date(1991, 0, 1)],
    );
    assertInDelta(y.invert(_time(1990, 6, 2, 13)), 3.1622777);
    // DIVERGES(d3-scale): adapt-scale-typed-api, a typed range of strings.
    final z = scaleLogOf<String>(range: ['#000', '#fff']);
    expect(z.invert(0.6).isNaN, isTrue);
  });

  test('log.base(b) sets the log base, changing the ticks', () {
    final x = scaleLog()..domain = [1, 32];
    expect((x..base = 2).ticks().map(x.tickFormat()).toList(), [
      '1',
      '2',
      '4',
      '8',
      '16',
      '32',
    ]);
    expect((x..base = math.e).ticks().map(x.tickFormat()).toList(), [
      '1',
      '2.71828182846',
      '7.38905609893',
      '20.0855369232',
    ]);
  });

  test('log.nice() nices the domain, extending it to powers of ten', () {
    final x = (scaleLog()..domain = [1.1, 10.9]).nice();
    expect(x.domain, [1, 100]);
    (x..domain = [10.9, 1.1]).nice();
    expect(x.domain, [100, 1]);
    (x..domain = [0.7, 11.001]).nice();
    expect(x.domain, [0.1, 100]);
    (x..domain = [123.1, 6.7]).nice();
    expect(x.domain, [1000, 1]);
    (x..domain = [0.01, 0.49]).nice();
    expect(x.domain, [0.01, 1]);
    (x..domain = [1.5, 50]).nice();
    expect(x.domain, [1, 100]);
    assertInDelta(x(1), 0);
    assertInDelta(x(100), 1);
  });

  test('log.nice() works on degenerate domains', () {
    final x = (scaleLog()..domain = [0, 0]).nice();
    expect(x.domain, [0, 0]);
    (x..domain = [0.5, 0.5]).nice();
    expect(x.domain, [0.1, 1]);
  });

  test('log.nice() on a polylog domain only affects the extent', () {
    final x = (scaleLog()..domain = [1.1, 1.5, 10.9]).nice();
    expect(x.domain, [1, 1.5, 100]);
    (x..domain = [-123.1, -1.5, -0.5]).nice();
    expect(x.domain, [-1000, -1.5, -0.1]);
  });

  test('log.copy() isolates changes to the domain', () {
    final x = scaleLog();
    final y = x.copy();
    x.domain = [10, 100];
    expect(y.domain, [1, 10]);
    assertInDelta(x(10), 0);
    assertInDelta(y(1), 0);
    y.domain = [100, 1000];
    assertInDelta(x(100), 1);
    assertInDelta(y(100), 0);
    expect(x.domain, [10, 100]);
    expect(y.domain, [100, 1000]);
  });

  test('log.copy() isolates changes to the domain via nice', () {
    final x = scaleLog()..domain = [1.5, 50];
    final y = x.copy().nice();
    expect(x.domain, [1.5, 50]);
    assertInDelta(x(1.5), 0);
    assertInDelta(x(50), 1);
    assertInDelta(x.invert(0), 1.5);
    assertInDelta(x.invert(1), 50);
    expect(y.domain, [1, 100]);
    assertInDelta(y(1), 0);
    assertInDelta(y(100), 1);
    assertInDelta(y.invert(0), 1);
    assertInDelta(y.invert(1), 100);
  });

  test('log.copy() isolates changes to the range', () {
    final x = scaleLog();
    final y = x.copy();
    x.range = [1, 2];
    assertInDelta(x.invert(1), 1);
    assertInDelta(y.invert(1), 10);
    expect(y.range, [0, 1]);
    y.range = [2, 3];
    assertInDelta(x.invert(2), 10);
    assertInDelta(y.invert(2), 1);
    expect(x.range, [1, 2]);
    expect(y.range, [2, 3]);
  });

  test('log.copy() isolates changes to the interpolator', () {
    // DIVERGES(d3-scale): adapt-scale-typed-api, colors, not CSS texts.
    final x = _colors(['red', 'blue']);
    final y = x.copy();
    x.interpolate = interpolateHsl;
    expect(x(5).toString(), 'rgb(154, 0, 255)');
    expect(y(5).toString(), 'rgb(77, 0, 178)');
    expect(y.interpolate, interpolate<Color>);
  });

  test('log.copy() isolates changes to clamping', () {
    final x = scaleLog()..clamp = true;
    final y = x.copy();
    x.clamp = false;
    assertInDelta(x(0.5), -0.30103);
    assertInDelta(y(0.5), 0);
    expect(y.clamp, true);
    y.clamp = false;
    assertInDelta(x(20), 1.30103);
    assertInDelta(y(20), 1.30103);
    expect(x.clamp, false);
  });

  test(
    'log.ticks() generates the expected power-of-ten for ascending ticks',
    () {
      final s = scaleLog();
      expect((s..domain = [1e-1, 1e1]).ticks().map(roundEpsilon).toList(), [
        0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9, //
        1, 2, 3, 4, 5, 6, 7, 8, 9, 10,
      ]);
      expect((s..domain = [1e-1, 1e0]).ticks().map(roundEpsilon).toList(), [
        0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9, 1, //
      ]);
      expect((s..domain = [-1e0, -1e-1]).ticks().map(roundEpsilon).toList(), [
        -1, -0.9, -0.8, -0.7, -0.6, -0.5, -0.4, -0.3, -0.2, -0.1, //
      ]);
    },
  );

  test('log.ticks() generates the expected power-of-ten ticks for descending '
      'domains', () {
    final s = scaleLog();
    expect(
      (s..domain = [-1e-1, -1e1]).ticks().map(roundEpsilon).toList(),
      [
        -10, -9, -8, -7, -6, -5, -4, -3, -2, -1, //
        -0.9, -0.8, -0.7, -0.6, -0.5, -0.4, -0.3, -0.2, -0.1,
      ].reversed.toList(),
    );
    expect(
      (s..domain = [-1e-1, -1e0]).ticks().map(roundEpsilon).toList(),
      [
        -1, -0.9, -0.8, -0.7, -0.6, -0.5, -0.4, -0.3, -0.2, -0.1, //
      ].reversed.toList(),
    );
    expect(
      (s..domain = [1e0, 1e-1]).ticks().map(roundEpsilon).toList(),
      [
        0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9, 1, //
      ].reversed.toList(),
    );
  });

  test(
    'log.ticks() generates the expected power-of-ten ticks for small domains',
    () {
      final s = scaleLog();
      expect((s..domain = [1, 5]).ticks(), [1, 2, 3, 4, 5]);
      expect((s..domain = [5, 1]).ticks(), [5, 4, 3, 2, 1]);
      expect((s..domain = [-1, -5]).ticks(), [-1, -2, -3, -4, -5]);
      expect((s..domain = [-5, -1]).ticks(), [-5, -4, -3, -2, -1]);
      expect((s..domain = [286.9252014, 329.4978332]).ticks(1), [300]);
      expect((s..domain = [286.9252014, 329.4978332]).ticks(2), [300]);
      expect((s..domain = [286.9252014, 329.4978332]).ticks(3), [300, 320]);
      expect((s..domain = [286.9252014, 329.4978332]).ticks(4), [
        290,
        300,
        310,
        320,
      ]);
      expect((s..domain = [286.9252014, 329.4978332]).ticks(), [
        290, 295, 300, 305, 310, 315, 320, 325, //
      ]);
    },
  );

  test(
    'log.ticks() generates linear ticks when the domain extent is small',
    () {
      final s = scaleLog();
      expect((s..domain = [41, 42]).ticks(), [
        41, 41.1, 41.2, 41.3, 41.4, 41.5, 41.6, 41.7, 41.8, 41.9, 42, //
      ]);
      expect((s..domain = [42, 41]).ticks(), [
        42, 41.9, 41.8, 41.7, 41.6, 41.5, 41.4, 41.3, 41.2, 41.1, 41, //
      ]);
      expect((s..domain = [1600, 1400]).ticks(), [
        1600, 1580, 1560, 1540, 1520, 1500, 1480, 1460, 1440, 1420, 1400, //
      ]);
    },
  );

  test('log.base(base).ticks() generates the expected power-of-base ticks', () {
    final s = scaleLog()..base = math.e;
    expect((s..domain = [0.1, 100]).ticks().map(roundEpsilon).toList(), [
      0.135335283237,
      0.367879441171,
      1,
      2.718281828459,
      7.389056098931,
      20.085536923188,
      54.598150033144,
    ]);
  });

  test('log.tickFormat() is equivalent to log.tickFormat(10)', () {
    final s = scaleLog();
    expect((s..domain = [1e-1, 1e1]).ticks().map(s.tickFormat()).toList(), [
      '100m', '200m', '300m', '400m', '500m', '', '', '', '', //
      '1', '2', '3', '4', '5', '', '', '', '', '10',
    ]);
  });

  test('log.tickFormat(count) returns a filtered "s" format', () {
    final s = scaleLog();
    final t = (s..domain = [1e-1, 1e1]).ticks();
    // The explicit count 10 of upstream.
    // ignore: avoid_redundant_argument_values
    expect(t.map(s.tickFormat(10)).toList(), [
      '100m', '200m', '300m', '400m', '500m', '', '', '', '', //
      '1', '2', '3', '4', '5', '', '', '', '', '10',
    ]);
    expect(t.map(s.tickFormat(5)).toList(), [
      '100m', '200m', '', '', '', '', '', '', '', //
      '1', '2', '', '', '', '', '', '', '', '10',
    ]);
    expect(t.map(s.tickFormat(1)).toList(), [
      '100m', '', '', '', '', '', '', '', '', //
      '1', '', '', '', '', '', '', '', '', '10',
    ]);
    expect(t.map(s.tickFormat(0)).toList(), [
      '100m', '', '', '', '', '', '', '', '', //
      '1', '', '', '', '', '', '', '', '', '10',
    ]);
  });

  test(
    'log.tickFormat(count, format) returns the specified format, filtered',
    () {
      final s = scaleLog();
      final t = (s..domain = [1e-1, 1e1]).ticks();
      expect(t.map(s.tickFormat(10, '+')).toList(), [
        '+0.1', '+0.2', '+0.3', '+0.4', '+0.5', '', '', '', '', //
        '+1', '+2', '+3', '+4', '+5', '', '', '', '', '+10',
      ]);
    },
  );

  test('log.base(base).tickFormat() returns the "," format', () {
    final s = scaleLog()..base = math.e;
    expect((s..domain = [1e-1, 1e1]).ticks().map(s.tickFormat()).toList(), [
      '0.135335283237',
      '0.367879441171',
      '1',
      '2.71828182846',
      '7.38905609893',
    ]);
  });

  test('log.base(base).tickFormat(count) returns a filtered "," format', () {
    final s = scaleLog()..base = 16;
    final t = (s..domain = [1e-1, 1e1]).ticks();
    // The explicit count 10 of upstream.
    // ignore: avoid_redundant_argument_values
    expect(t.map(s.tickFormat(10)).toList(), [
      '0.125', '0.1875', '0.25', '0.3125', '0.375', '', '', '', '', '', //
      '', '', '', '', '1', '2', '3', '4', '5', '6', '', '', '', '',
    ]);
    expect(t.map(s.tickFormat(5)).toList(), [
      '0.125', '0.1875', '', '', '', '', '', '', '', '', //
      '', '', '', '', '1', '2', '3', '', '', '', '', '', '', '',
    ]);
    expect(t.map(s.tickFormat(1)).toList(), [
      '', '', '', '', '', '', '', '', '', '', //
      '', '', '', '', '1', '', '', '', '', '', '', '', '', '',
    ]);
  });

  test('log.ticks() generates log ticks', () {
    final x = scaleLog();
    expect(x.ticks().map(x.tickFormat(double.infinity)).toList(), [
      '1', '2', '3', '4', '5', '6', '7', '8', '9', //
      '10',
    ]);
    x.domain = [100, 1];
    expect(x.ticks().map(x.tickFormat(double.infinity)).toList(), [
      '100',
      '90', '80', '70', '60', '50', '40', '30', '20', '10', //
      '9', '8', '7', '6', '5', '4', '3', '2', '1',
    ]);
    x.domain = [0.49999, 0.006029505943610648];
    expect(x.ticks().map(x.tickFormat(double.infinity)).toList(), [
      '400m', '300m', '200m', '100m', //
      '90m', '80m', '70m', '60m', '50m', '40m', '30m', '20m', '10m',
      '9m', '8m', '7m',
    ]);
    x.domain = [0.95, 1.05e8];
    expect(x.ticks().map(x.tickFormat(8)).where((s) => s.isNotEmpty).toList(), [
      '1',
      '10',
      '100',
      '1k',
      '10k',
      '100k',
      '1M',
      '10M',
      '100M',
    ]);
  });

  test('log.tickFormat(count) filters ticks to about count', () {
    final x = scaleLog();
    expect(x.ticks().map(x.tickFormat(5)).toList(), [
      '1', '2', '3', '4', '5', '', '', '', '', //
      '10',
    ]);
    x.domain = [100, 1];
    // The explicit count 10 of upstream.
    // ignore: avoid_redundant_argument_values
    expect(x.ticks().map(x.tickFormat(10)).toList(), [
      '100',
      '', '', '', '', '50', '40', '30', '20', '10', //
      '', '', '', '', '5', '4', '3', '2', '1',
    ]);
  });

  test('log.ticks(count) filters powers-of-ten ticks for huge domains', () {
    final x = scaleLog()..domain = [1e10, 1];
    expect(x.ticks().map(x.tickFormat()).toList(), [
      '10G', '1G', '100M', '10M', '1M', '100k', '10k', '1k', '100', '10', //
      '1',
    ]);
    x.domain = [1e-29, 1e-1];
    expect(x.ticks().map(x.tickFormat()).toList(), [
      '0.0001y', '0.01y', '1y', '100y', '10z', '1a', '100a', '10f', '1p', //
      '100p', '10n', '1µ', '100µ', '10m',
    ]);
  });

  test('log.ticks() generates ticks that cover the domain', () {
    final x = scaleLog()..domain = [0.01, 10000];
    expect(x.ticks(20).map(x.tickFormat(20)).toList(), [
      '10m', '20m', '30m', '', '', '', '', '', '', //
      '100m', '200m', '300m', '', '', '', '', '', '',
      '1', '2', '3', '', '', '', '', '', '',
      '10', '20', '30', '', '', '', '', '', '',
      '100', '200', '300', '', '', '', '', '', '',
      '1k', '2k', '3k', '', '', '', '', '', '',
      '10k',
    ]);
  });

  test('log.ticks() generates ticks that cover the niced domain', () {
    final x = (scaleLog()..domain = [0.0124123, 1230.4]).nice();
    expect(x.ticks(20).map(x.tickFormat(20)).toList(), [
      '10m', '20m', '30m', '', '', '', '', '', '', //
      '100m', '200m', '300m', '', '', '', '', '', '',
      '1', '2', '3', '', '', '', '', '', '',
      '10', '20', '30', '', '', '', '', '', '',
      '100', '200', '300', '', '', '', '', '', '',
      '1k', '2k', '3k', '', '', '', '', '', '',
      '10k',
    ]);
  });

  test('log.tickFormat(count, format) returns a filtered format', () {
    final x = scaleLog()..domain = [1000.1, 1];
    // DIVERGES(d3-scale): adapt-scale-typed-api, a specifier, not a format.
    expect(x.ticks().map(x.tickFormat(10, '+,d')).toList(), [
      '+1,000',
      '', '', '', '', '', '', '+300', '+200', '+100', //
      '', '', '', '', '', '', '+30', '+20', '+10',
      '', '', '', '', '', '', '+3', '+2', '+1',
    ]);
  });

  test('log.tickFormat(count, specifier) returns a filtered format', () {
    final x = scaleLog()..domain = [1000.1, 1];
    expect(x.ticks().map(x.tickFormat(10, 's')).toList(), [
      '1k',
      '', '', '', '', '', '', '300', '200', '100', //
      '', '', '', '', '', '', '30', '20', '10',
      '', '', '', '', '', '', '3', '2', '1',
    ]);
  });

  test('log.tickFormat(count, specifier) trims trailing zeroes by default', () {
    final x = scaleLog()..domain = [100.1, 0.02];
    expect(x.ticks().map(x.tickFormat(10, 'f')).toList(), [
      '100',
      '', '', '', '', '', '', '', '20', '10', //
      '', '', '', '', '', '', '', '2', '1',
      '', '', '', '', '', '', '', '0.2', '0.1',
      '', '', '', '', '', '', '', '0.02',
    ]);
  });

  test(
    'log.tickFormat(count, specifier) with base two trims trailing zeroes by '
    'default',
    () {
      final x = scaleLog()
        ..base = 2
        ..domain = [100.1, 0.02];
      expect(x.ticks().map(x.tickFormat(10, 'f')).toList(), [
        '64', '32', '16', '8', '4', '2', '1', '0.5', '0.25', '0.125', //
        '0.0625', '0.03125',
      ]);
    },
  );

  test(
    'log.tickFormat(count, specifier) preserves trailing zeroes if needed',
    () {
      final x = scaleLog()..domain = [100.1, 0.02];
      expect(x.ticks().map(x.tickFormat(10, '.1f')).toList(), [
        '100.0',
        '', '', '', '', '', '', '', '20.0', '10.0', //
        '', '', '', '', '', '', '', '2.0', '1.0',
        '', '', '', '', '', '', '', '0.2', '0.1',
        '', '', '', '', '', '', '', '0.0',
      ]);
    },
  );

  test('log.ticks() returns the empty array when the domain is degenerate', () {
    final x = scaleLog();
    expect((x..domain = [0, 1]).ticks(), <double>[]);
    expect((x..domain = [1, 0]).ticks(), <double>[]);
    expect((x..domain = [0, -1]).ticks(), <double>[]);
    expect((x..domain = [-1, 0]).ticks(), <double>[]);
    expect((x..domain = [-1, 1]).ticks(), <double>[]);
    expect((x..domain = [0, 0]).ticks(), <double>[]);
  });
}
