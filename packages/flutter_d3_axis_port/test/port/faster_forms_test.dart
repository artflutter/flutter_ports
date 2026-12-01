// Original code, not ported from d3-axis: faster-form twin parity tests.

import 'package:flutter_d3_axis_port/d3_axis.dart';
import 'package:flutter_d3_path_port/d3_path.dart';
import 'package:flutter_d3_scale_port/d3_scale.dart';
import 'package:flutter_d3_time_port/d3_time.dart';
import 'package:test/test.dart';

import 'baseline_axis.dart';

void _expectParity<D>(Axis<D> axis) {
  final expected = baselineAxisLayout<D>(axis);
  final actual = axis.layout();

  expect(actual, expected);
  expect(actual.domainPath(), expected.domainPath());

  final expectedPositions = baselineTickPositions<D>(axis);
  final actualPositions = axis.computeTickPositions();
  expect(actualPositions, hasLength(expectedPositions.length));
  for (var i = 0; i < expectedPositions.length; ++i) {
    if (expectedPositions[i].isNaN) {
      expect(actualPositions[i].isNaN, isTrue);
    } else {
      expect(actualPositions[i], expectedPositions[i]);
    }
  }

  final pBase = path();
  baselineRenderPath<D>(axis, pBase);

  final pFast = path();
  axis.drawTo(pFast);
  expect(pFast.toString(), pBase.toString());

  final pLayout = path();
  actual.draw(pLayout);
  expect(pLayout.toString(), pBase.toString());
}

void main() {
  group('faster forms match frozen baseline bit-for-bit', () {
    test('all orientations on linear scale', () {
      for (final orient in AxisOrientation.values) {
        final s = scaleLinear(domain: [-25, 175], range: [0, 500]);
        final axis = Axis.linear(orient, s)
          ..ticksCount(12)
          ..tickSizeInner = 7
          ..tickSizeOuter = 5
          ..tickPadding = 4;
        _expectParity(axis);
      }
    });

    test('tickSizeOuter == 0 and negative tickSizeInner', () {
      for (final orient in AxisOrientation.values) {
        final s = scaleLinear(domain: [0, 100], range: [400, 0]);
        final axis = Axis.linear(orient, s)
          ..ticksCount(8, '.2f')
          ..tickSizeInner = -120
          ..tickSizeOuter = 0
          ..offset = 0;
        _expectParity(axis);
      }
    });

    test('log, pow, sqrt, symlog, identity, radial scales', () {
      _expectParity(
        Axis.log(
          AxisOrientation.left,
          scaleLog(domain: [1, 100000], range: [400, 0]),
        ),
      );
      _expectParity(
        Axis.pow(
          AxisOrientation.bottom,
          scaleSqrt(domain: [0, 250], range: [0, 600]),
        ).ticksCount(7),
      );
      _expectParity(
        Axis.symlog(
          AxisOrientation.top,
          scaleSymlog(domain: [-500, 500], range: [0, 400]),
        ).ticksCount(9),
      );
      _expectParity(
        Axis.identity(
          AxisOrientation.bottom,
          scaleIdentity([0, 300]),
        ).ticksCount(6),
      );
      _expectParity(
        Axis.radial(
          AxisOrientation.right,
          scaleRadial(domain: [0, 100], range: [20, 220]),
        ).ticksCount(5),
      );
    });

    test('time scale with count and interval specs', () {
      final t = scaleUtc(
        domain: [DateTime.utc(2025), DateTime.utc(2026)],
        range: [0, 720],
      );
      _expectParity(Axis.time(AxisOrientation.bottom, t).ticksCount(8));
      _expectParity(
        Axis.time(AxisOrientation.top, t).ticksInterval(utcMonth.every(3)!),
      );
    });

    test('band scale unrounded, rounded, and custom offset', () {
      final b1 = scaleBand<String>(
        domain: ['Alpha', 'Beta', 'Gamma', 'Delta', 'Epsilon'],
        range: [0, 450],
      )..padding = 0.2;
      _expectParity(Axis.band(AxisOrientation.bottom, b1));

      final b2 = scaleBand<String>(domain: ['Q1', 'Q2', 'Q3', 'Q4'])
        ..rangeRound([0, 317])
        ..padding = 0.15;
      _expectParity(Axis.band(AxisOrientation.left, b2));
      _expectParity(Axis.band(AxisOrientation.right, b2)..offset = 0);
    });

    test('point and ordinal scales with explicit unknown tickValue', () {
      final pt = scalePoint<String>(
        domain: ['A', 'B', 'C', 'D'],
        range: [0, 300],
      )..padding = 0.5;
      _expectParity(Axis.point(AxisOrientation.bottom, pt));
      _expectParity(
        Axis.point(AxisOrientation.top, pt)..tickValues = ['A', 'MISSING', 'D'],
      );

      final ord = scaleOrdinal<String, double>(
        domain: ['low', 'med', 'high'],
        range: [10, 150, 290],
      );
      _expectParity(Axis.ordinal(AxisOrientation.bottom, ord));
    });
  });
}
