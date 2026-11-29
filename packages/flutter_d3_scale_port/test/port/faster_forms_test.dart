// Original code, not ported from d3-scale: faster-form twin tests.
//
// Compares the optimized fast paths (inline 2-point numeric continuous scales,
// inline Float64List binary search, O(1) band/point arithmetic, zero-allocation
// sequential/diverging mapping) against literal generic / closure-based
// equivalents across edge cases (ascending, descending, clamped, rounded,
// NaN, negative zero, infinities, degenerate domains).

import 'dart:math' as math;

import 'package:flutter_d3_array_port/d3_array.dart' as array;
import 'package:flutter_d3_interpolate_port/d3_interpolate.dart' as interp;
import 'package:flutter_d3_scale_port/d3_scale.dart';
import 'package:test/test.dart';

void _expectCloseDouble(double actual, double expected, String label) {
  if (expected.isNaN) {
    expect(actual.isNaN, isTrue, reason: '$label: expected NaN, got $actual');
  } else if (expected.isInfinite) {
    expect(actual, expected, reason: label);
  } else {
    final tol = expected.abs() > 1 ? expected.abs() * 1e-12 : 1e-12;
    expect(actual, closeTo(expected, tol), reason: label);
  }
}

void main() {
  const probes = <double>[
    -1000000000,
    -100,
    -12.5,
    -1,
    -0.5,
    // Preserve IEEE 754 negative zero probe.
    // ignore: prefer_int_literals
    -0.0,
    0,
    1e-9,
    0.25,
    0.5,
    0.75,
    1,
    2.5,
    10,
    50,
    99.9,
    100,
    1000,
    1000000000,
    double.nan,
  ];

  test('2-point fast continuous scales match generic scaleXOf<double>', () {
    // Passing a custom wrapper around interpolateNumber disables the
    // identical(factory, interpolateNumber) fast path, exercising the generic
    // bimap closure path for bit-for-bit comparison.
    double Function(double) slowNum(double a, double b) =>
        interp.interpolateNumber(a, b);
    double Function(double) slowRound(double a, double b) =>
        interp.interpolateRound(a, b);

    final domains = <List<double>>[
      [0, 1],
      [0, 100],
      [100, 0],
      [-50, 25],
      [25, -50],
      [0, 0],
      [5, 5],
      [1e-6, 1e6],
    ];
    final ranges = <List<double>>[
      [0, 1],
      [0, 960],
      [960, 0],
      [-200, 300],
      [10, 10],
    ];

    for (final d in domains) {
      for (final r in ranges) {
        for (final clamp in [false, true]) {
          for (final round in [false, true]) {
            final fast = scaleLinear(domain: d)..clamp = clamp;
            if (round) {
              fast.rangeRound(r);
            } else {
              fast.range = r;
            }
            final slow = scaleLinearOf<double>(
              domain: d,
              range: r,
              interpolate: round ? slowRound : slowNum,
            )..clamp = clamp;

            for (final x in probes) {
              _expectCloseDouble(
                fast(x),
                slow(x),
                'linear($d,$r,clamp=$clamp,round=$round)($x)',
              );
              _expectCloseDouble(
                fast.invert(x),
                slow.invert(x),
                'linear.invert($d,$r,clamp=$clamp,round=$round)($x)',
              );
            }
            // Endpoints must remain exact.
            if (d[0] != d[1]) {
              expect(fast(d[0]), slow(d[0]));
              expect(fast(d[1]), slow(d[1]));
            }
          }
        }
      }
    }
  });

  test('fast pow, sqrt, log, symlog match generic ...Of<double>', () {
    double Function(double) slowNum(double a, double b) =>
        interp.interpolateNumber(a, b);

    for (final exp in [0.5, 1.0, 2.0, 3.0, -0.5]) {
      final fast = scalePow(domain: [-10, 100], range: [0, 500])
        ..exponent = exp
        ..clamp = exp < 0;
      final slow =
          scalePowOf<double>(
              domain: [-10, 100],
              range: [0, 500],
              interpolate: slowNum,
            )
            ..exponent = exp
            ..clamp = exp < 0;
      for (final x in probes) {
        _expectCloseDouble(fast(x), slow(x), 'pow($exp)($x)');
        _expectCloseDouble(fast.invert(x), slow.invert(x), 'pow($exp).inv($x)');
      }
    }

    for (final d in [
      [1.0, 1000.0],
      [1000.0, 1.0],
      [-1000.0, -1.0],
    ]) {
      final fast = scaleLog(domain: d, range: [0, 400]);
      final slow = scaleLogOf<double>(
        domain: d,
        range: [0, 400],
        interpolate: slowNum,
      );
      for (final x in const [
        1.0,
        2.0,
        10.0,
        50.0,
        500.0,
        1000.0,
        -10.0,
        -500.0,
      ]) {
        _expectCloseDouble(fast(x), slow(x), 'log($d)($x)');
      }
      for (final y in const [0.0, 100.0, 200.0, 400.0]) {
        _expectCloseDouble(fast.invert(y), slow.invert(y), 'log($d).inv($y)');
      }
    }

    for (final c in [0.5, 1.0, 10.0]) {
      final fast = scaleSymlog(domain: [-100, 100], range: [0, 1])
        ..constant = c;
      final slow = scaleSymlogOf<double>(
        domain: [-100, 100],
        range: [0, 1],
        interpolate: slowNum,
      )..constant = c;
      for (final x in probes) {
        _expectCloseDouble(fast(x), slow(x), 'symlog($c)($x)');
        _expectCloseDouble(
          fast.invert(x),
          slow.invert(x),
          'symlog($c).inv($x)',
        );
      }
    }

    // Polylinear flat Float64List fast path vs generic polymap.
    for (final d in [
      [0.0, 50.0, 100.0],
      [100.0, 50.0, 0.0],
      [-10.0, 0.0, 20.0, 100.0],
    ]) {
      final r = [for (var i = 0; i < d.length; ++i) i * 250.0];
      final fast = scaleLinear(domain: d, range: r);
      final slow = scaleLinearOf<double>(
        domain: d,
        range: r,
        interpolate: slowNum,
      );
      for (final x in probes) {
        _expectCloseDouble(fast(x), slow(x), 'poly($d)($x)');
      }
    }
  });

  test('fast scaleUtc matches generic scaleUtcOf<double>', () {
    double Function(double) slowNum(double a, double b) =>
        interp.interpolateNumber(a, b);
    final d0 = DateTime.utc(2000);
    final d1 = DateTime.utc(2025);
    final fast = scaleUtc(domain: [d0, d1], range: [0, 1000]);
    final slow = scaleUtcOf<double>(
      domain: [d0, d1],
      range: [0, 1000],
      interpolate: slowNum,
    );
    for (final year in [1995, 2000, 2010, 2012, 2020, 2025, 2030]) {
      final dt = DateTime.utc(year, 6, 15);
      _expectCloseDouble(fast(dt), slow(dt), 'utc($year)');
    }
    for (final y in const [-100.0, 0.0, 250.0, 500.0, 1000.0, 1200.0]) {
      expect(
        (fast.invert(y).millisecondsSinceEpoch -
                slow.invert(y).millisecondsSinceEpoch)
            .abs(),
        lessThanOrEqualTo(1),
      );
    }
  });

  test('O(1) band and point scales match upstream sequence(n) formula', () {
    for (final range in [
      [0.0, 960.0],
      [960.0, 0.0],
      [13.0, 501.0],
    ]) {
      for (final round in [false, true]) {
        for (final align in [0.0, 0.25, 0.5, 1.0]) {
          final domain = List<String>.generate(15, (i) => 'item$i');
          final band = scaleBand<String>(domain: domain, range: range)
            ..paddingInner = 0.2
            ..paddingOuter = 0.35
            ..align = align
            ..round = round;

          // Literal upstream band.js formula.
          final reverse = range[1] < range[0];
          var start = reverse ? range[1] : range[0];
          final stop = reverse ? range[0] : range[1];
          var step = (stop - start) / math.max<double>(1, 15 - 0.2 + 0.35 * 2);
          if (round) step = step.floorToDouble();
          start += (stop - start - step * (15 - 0.2)) * align;
          var bw = step * (1 - 0.2);
          if (round) {
            start = start.roundToDouble();
            bw = bw.roundToDouble();
          }
          var starts = [for (var i = 0; i < 15; ++i) start + step * i];
          if (reverse) starts = starts.reversed.toList();

          expect(band.step, step);
          expect(band.bandwidth, bw);
          for (var i = 0; i < 15; ++i) {
            expect(band(domain[i]), starts[i]);
          }
          expect(band('missing'), isNull);
        }
      }
    }
  });

  test('fast quantize, quantile and threshold match array.bisect', () {
    final qz = scaleQuantizeOf<String>(
      domain: [0, 100],
      range: ['a', 'b', 'c', 'd', 'e'],
    );
    final qzT = qz.thresholds();
    for (final x in probes.where((v) => !v.isNaN)) {
      expect(qz(x), qz.range[array.bisect<double>(qzT, x, 0, qzT.length)]);
    }

    final ql = scaleQuantile<String>(
      domain: [1, 2, 3, 5, 8, 13, 21, 34, 55, 89],
      range: ['low', 'mid', 'high', 'top'],
    );
    final qlT = ql.quantiles();
    for (final x in probes.where((v) => !v.isNaN)) {
      expect(ql(x), ql.range[array.bisect<double>(qlT, x)]);
    }

    final th = scaleThresholdOf<num, String>(
      domain: [0, 10, 50, 100],
      range: ['v0', 'v1', 'v2', 'v3', 'v4'],
    );
    for (final x in probes.where((v) => !v.isNaN)) {
      expect(th(x), th.range[array.bisect<num>(th.domain, x, 0, 4)]);
    }
  });
}
