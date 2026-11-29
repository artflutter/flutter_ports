// Ported from d3-scale v4.0.2 test/symlog-test.js (ISC, Mike Bostock).

import 'package:flutter_d3_color_port/d3_color.dart';
import 'package:flutter_d3_interpolate_port/d3_interpolate.dart';
import 'package:flutter_d3_scale_port/d3_scale.dart';
import 'package:test/test.dart';

import 'asserts.dart';
import 'date.dart';

// DIVERGES(d3-scale): adapt-scale-typed-api, no interpolateObject in Dart.
Map<String, Color> Function(double) _interpolateObject(
  Map<String, Color> a,
  Map<String, Color> b,
) {
  final i = {for (final k in b.keys) k: interpolate<Color>(a[k]!, b[k]!)};
  return (t) => {for (final e in i.entries) e.key: e.value(t)};
}

// DIVERGES(d3-scale): adapt-scale-typed-api, no interpolateString in Dart.
String Function(double) _interpolatePx(String a, String b) {
  final a0 = double.parse(a.replaceAll('px', ''));
  final b0 = double.parse(b.replaceAll('px', ''));
  return (t) {
    final v = a0 * (1 - t) + b0 * t;
    return '${v == v.truncateToDouble() ? v.toInt() : v}px';
  };
}

void main() {
  test('scaleSymlog() has the expected defaults', () {
    final s = scaleSymlog();
    expect(s.domain, [0, 1]);
    expect(s.range, [0, 1]);
    expect(s.clamp, false);
    expect(s.constant, 1);
  });

  test('symlog(x) maps a domain value x to a range value y', () {
    final s = scaleSymlog()..domain = [-100, 100];
    expect(s(-100), 0);
    expect(s(100), 1);
    expect(s(0), 0.5);
  });

  test('symlog.invert(y) maps a range value y to a domain value x', () {
    final s = scaleSymlog()..domain = [-100, 100];
    assertInDelta(s.invert(1), 100);
  });

  test('symlog.invert(y) coerces range values to numbers', () {
    // DIVERGES(d3-scale): adapt-scale-typed-api, a range of numbers.
    final s = scaleSymlog()..range = [-3, 3];
    expect(s.invert(3), 1);
  });

  test(
    'symlog.invert(y) returns NaN if the range is not coercible to number',
    () {
      // DIVERGES(d3-scale): adapt-scale-typed-api, a number y, typed ranges.
      expect(
        scaleSymlogOf<String>(range: ['#000', '#fff']).invert(0.5).isNaN,
        isTrue,
      );
      expect(
        scaleSymlogOf<Object>(range: [0, '#fff']).invert(0.5).isNaN,
        isTrue,
      );
    },
  );

  test(
    'symlog.constant(constant) sets the constant to the specified value',
    () {
      final s = scaleSymlog()..constant = 5;
      expect(s.constant, 5);
    },
  );

  test('symlog.constant(constant) changing the constant does not change the '
      'domain or range', () {
    final s = scaleSymlog()..constant = 2;
    expect(s.domain, [0, 1]);
    expect(s.range, [0, 1]);
  });

  test('symlog.domain(domain) accepts an array of numbers', () {
    expect((scaleSymlog()..domain = []).domain, <double>[]);
    expect((scaleSymlog()..domain = [1, 0]).domain, [1, 0]);
    expect((scaleSymlog()..domain = [1, 2, 3]).domain, [1, 2, 3]);
  });

  test('symlog.domain(domain) coerces domain values to numbers', () {
    // DIVERGES(d3-scale): adapt-scale-typed-api, dates as their times.
    expect(
      (scaleSymlog()
            ..domain = [
              utc(1990).millisecondsSinceEpoch,
              utc(1991).millisecondsSinceEpoch,
            ])
          .domain,
      [631152000000, 662688000000],
    );
    // DIVERGES(d3-scale): adapt-scale-typed-api, int values, not strings.
    expect((scaleSymlog()..domain = <int>[0, 1]).domain, [0, 1]);
    // DIVERGES(d3-scale): adapt-scale-typed-api, num values, not Number.
    final domain = (scaleSymlog()..domain = <num>[0, 1]).domain;
    expect(domain, [0, 1]);
    expect(domain, isA<List<double>>());
  });

  test('symlog.domain(domain) makes a copy of domain values', () {
    final d = <num>[1, 2];
    final s = scaleSymlog()..domain = d;
    expect(s.domain, [1, 2]);
    d.add(3);
    expect(s.domain, [1, 2]);
    expect(d, [1, 2, 3]);
  });

  test('symlog.domain() returns a copy of domain values', () {
    final s = scaleSymlog();
    final d = s.domain;
    expect(d, [0, 1]);
    d.add(3);
    expect(s.domain, [0, 1]);
  });

  test('symlog.range(range) does not coerce range to numbers', () {
    // DIVERGES(d3-scale): adapt-scale-typed-api, a string interpolator.
    final s = scaleSymlogOf<String>(
      range: ['0px', '2px'],
      interpolate: _interpolatePx,
    );
    expect(s.range, ['0px', '2px']);
    expect(s(1), '2px');
  });

  test('symlog.range(range) can accept range values as arrays or objects', () {
    // DIVERGES(d3-scale): adapt-scale-typed-api, an object interpolator.
    expect(
      scaleSymlogOf<Map<String, Color>>(
        range: [
          {'color': color('red')!},
          {'color': color('blue')!},
        ],
        interpolate: _interpolateObject,
      )(1).map((k, v) => MapEntry(k, v.toString())),
      {'color': 'rgb(0, 0, 255)'},
    );
    // DIVERGES(d3-scale): adapt-scale-typed-api, colors, not CSS texts.
    expect(
      scaleSymlogOf<List<Object?>>(
        range: [
          [color('red')],
          [color('blue')],
        ],
      )(0).toString(),
      '[rgb(255, 0, 0)]',
    );
  });

  test('symlog.range(range) makes a copy of range values', () {
    final r = <double>[1, 2];
    final s = scaleSymlog()..range = r;
    expect(s.range, [1, 2]);
    r.add(3);
    expect(s.range, [1, 2]);
    expect(r, [1, 2, 3]);
  });

  test('symlog.range() returns a copy of range values', () {
    final s = scaleSymlog();
    final r = s.range;
    expect(r, [0, 1]);
    r.add(3);
    expect(s.range, [0, 1]);
  });

  test('symlog.clamp() is false by default', () {
    expect(scaleSymlog().clamp, false);
    expect((scaleSymlog()..range = [10, 20])(3), 30);
    expect((scaleSymlog()..range = [10, 20])(-1), 0);
    expect((scaleSymlog()..range = [10, 20]).invert(30), 3);
    expect((scaleSymlog()..range = [10, 20]).invert(0), -1);
  });

  test('symlog.clamp(true) restricts output values to the range', () {
    expect(
      (scaleSymlog()
        ..clamp = true
        ..range = [10, 20])(2),
      20,
    );
    expect(
      (scaleSymlog()
        ..clamp = true
        ..range = [10, 20])(-1),
      10,
    );
  });

  test('symlog.clamp(true) restricts input values to the domain', () {
    expect(
      (scaleSymlog()
            ..clamp = true
            ..range = [10, 20])
          .invert(30),
      1,
    );
    expect(
      (scaleSymlog()
            ..clamp = true
            ..range = [10, 20])
          .invert(0),
      0,
    );
  });

  test(
    'symlog.clamp(clamp) coerces the specified clamp value to a boolean',
    () {
      // DIVERGES(d3-scale): adapt-scale-typed-api, a bool, not "true" or 1.
      expect((scaleSymlog()..clamp = true).clamp, true);
      // DIVERGES(d3-scale): adapt-scale-typed-api, a bool, not "" or 0.
      expect((scaleSymlog()..clamp = false).clamp, false);
    },
  );

  test(
    'symlog.copy() returns a copy with changes to the domain are isolated',
    () {
      final x = scaleSymlog();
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
    },
  );

  test(
    'symlog.copy() returns a copy with changes to the range are isolated',
    () {
      final x = scaleSymlog();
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
    },
  );

  test(
    'symlog.copy() returns a copy with changes to clamping are isolated',
    () {
      final x = scaleSymlog()..clamp = true;
      final y = x.copy();
      x.clamp = false;
      expect(x(3), 2);
      expect(y(2), 1);
      expect(y.clamp, true);
      y.clamp = false;
      expect(x(3), 2);
      expect(y(3), 2);
      expect(x.clamp, false);
    },
  );

  test(
    'symlog().clamp(true).invert(x) cannot return a value outside the domain',
    () {
      final x = scaleSymlog()
        ..domain = [1, 20]
        ..clamp = true;
      expect(x.invert(0), 1);
      expect(x.invert(1), 20);
    },
  );
}
