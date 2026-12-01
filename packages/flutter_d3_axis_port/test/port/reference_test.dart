// Original code, not ported from d3-axis: Node.js reference parity tests.

import 'package:flutter_d3_axis_port/d3_axis.dart';
import 'package:flutter_d3_scale_port/d3_scale.dart';
import 'package:flutter_d3_time_port/d3_time.dart';
import 'package:test/test.dart';

import 'd3_axis_reference.dart';

AxisLayout<Object> _runCase(String name) {
  Axis<D> make<D>(AxisOrientation o, AxisScale<D> s) => Axis<D>(o, s);

  switch (name) {
    case 'linear_top_default':
      return axisTop(
        scaleLinear(domain: [0, 100], range: [0, 400]).toAxisScale(),
      ).layout();
    case 'linear_right_default':
      return axisRight(
        scaleLinear(domain: [0, 100], range: [0, 400]).toAxisScale(),
      ).layout();
    case 'linear_bottom_default':
      return axisBottom(
        scaleLinear(domain: [0, 100], range: [0, 400]).toAxisScale(),
      ).layout();
    case 'linear_left_default':
      return axisLeft(
        scaleLinear(domain: [0, 100], range: [0, 400]).toAxisScale(),
      ).layout();
    case 'linear_top_no_outer':
      return (make(
              AxisOrientation.top,
              scaleLinear(domain: [-50, 50], range: [400, 0]).toAxisScale(),
            ).ticksCount(5)
            ..tickSizeInner = 8
            ..tickSizeOuter = 0
            ..tickPadding = 4
            ..offset = 0)
          .layout();
    case 'linear_right_no_outer':
      return (make(
              AxisOrientation.right,
              scaleLinear(domain: [-50, 50], range: [400, 0]).toAxisScale(),
            ).ticksCount(5)
            ..tickSizeInner = 8
            ..tickSizeOuter = 0
            ..tickPadding = 4
            ..offset = 0)
          .layout();
    case 'linear_bottom_no_outer':
      return (make(
              AxisOrientation.bottom,
              scaleLinear(domain: [-50, 50], range: [400, 0]).toAxisScale(),
            ).ticksCount(5)
            ..tickSizeInner = 8
            ..tickSizeOuter = 0
            ..tickPadding = 4
            ..offset = 0)
          .layout();
    case 'linear_left_no_outer':
      return (make(
              AxisOrientation.left,
              scaleLinear(domain: [-50, 50], range: [400, 0]).toAxisScale(),
            ).ticksCount(5)
            ..tickSizeInner = 8
            ..tickSizeOuter = 0
            ..tickPadding = 4
            ..offset = 0)
          .layout();
    case 'linear_bottom_negative_inner':
      return (axisBottom(
              scaleLinear(domain: [0, 10], range: [0, 500]).toAxisScale(),
            ).ticksCount(5, '.1f')
            ..tickSizeInner = -200
            ..tickSizeOuter = 0
            ..tickPadding = 6)
          .layout();
    case 'linear_left_explicit_values':
      return (axisLeft(
              scaleLinear(domain: [0, 100], range: [300, 0]).toAxisScale(),
            ).ticksCount(5, '%')
            ..tickValues = [0, 25, 50, 75, 100]
            ..offset = 0.5)
          .layout();
    case 'linear_top_polylinear_range':
      return axisTop(
        scaleLinear(domain: [0, 50, 100], range: [0, 150, 400]).toAxisScale(),
      ).ticksCount(4).layout();
    case 'log_bottom_default':
      return axisBottom(
        scaleLog(domain: [1, 1000], range: [0, 300]).toAxisScale(),
      ).layout();
    case 'log_left_count5':
      return axisLeft(
        scaleLog(domain: [1, 10000], range: [400, 0]).toAxisScale(),
      ).ticksCount(5, '.0e').layout();
    case 'pow_bottom_exp2':
      final s = scalePow(domain: [0, 10], range: [0, 400])..exponent = 2;
      return axisBottom(s.toAxisScale()).ticksCount(5).layout();
    case 'sqrt_right':
      return axisRight(
        scaleSqrt(domain: [0, 100], range: [0, 200]).toAxisScale(),
      ).ticksCount(5).layout();
    case 'symlog_bottom':
      return axisBottom(
        scaleSymlog(domain: [-100, 100], range: [0, 400]).toAxisScale(),
      ).ticksCount(6).layout();
    case 'identity_bottom':
      return axisBottom(scaleIdentity([0, 500]).toAxisScale())
          .ticksCount(5)
          .layout();
    case 'radial_right':
      return axisRight(
        scaleRadial(domain: [0, 100], range: [10, 200]).toAxisScale(),
      ).ticksCount(4).layout();
    case 'utc_bottom_count':
      return axisBottom(
        scaleUtc(
          domain: [DateTime.utc(2024), DateTime.utc(2024, 7)],
          range: [0, 600],
        ).toAxisScale(),
      ).ticksCount(6).layout();
    case 'utc_bottom_interval':
      return axisBottom(
        scaleUtc(
          domain: [DateTime.utc(2024), DateTime.utc(2024, 12, 31)],
          range: [0, 600],
        ).toAxisScale(),
      ).ticksInterval(utcMonth.every(2)!, '%b %Y').layout();
    case 'band_bottom_default':
      final s = scaleBand<String>(domain: ['A', 'B', 'C', 'D'], range: [0, 400])
        ..padding = 0.1;
      return axisBottom(s.toAxisScale()).layout();
    case 'band_bottom_round':
      final s = scaleBand<String>(domain: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'])
        ..rangeRound([0, 353])
        ..padding = 0.15;
      return axisBottom(s.toAxisScale()).layout();
    case 'band_bottom_offset0':
      final s = scaleBand<String>(domain: ['A', 'B', 'C'], range: [0, 300])
        ..padding = 0.2;
      return (axisBottom(s.toAxisScale())..offset = 0).layout();
    case 'band_left_reversed':
      final s = scaleBand<String>(
        domain: ['Q1', 'Q2', 'Q3', 'Q4'],
        range: [240, 0],
      )..padding = 0.2;
      return axisLeft(s.toAxisScale()).layout();
    case 'band_narrow_large_offset':
      final s = scaleBand<String>(domain: ['a', 'b', 'c'], range: [0, 2]);
      return (axisBottom(s.toAxisScale())..offset = 2).layout();
    case 'point_bottom_default':
      final s = scalePoint<String>(
        domain: ['Jan', 'Feb', 'Mar', 'Apr'],
        range: [0, 300],
      )..padding = 0.5;
      return axisBottom(s.toAxisScale()).layout();
    case 'point_top_round_offset0':
      final s = scalePoint<String>(domain: ['X', 'Y', 'Z'])
        ..rangeRound([0, 200]);
      return (axisTop(s.toAxisScale())..offset = 0).layout();
    case 'ordinal_bottom':
      final s = scaleOrdinal<String, double>(
        domain: ['low', 'mid', 'high'],
        range: [20, 140, 260],
      );
      return axisBottom(s.toAxisScale()).layout();
    default:
      throw StateError('Unknown reference case: $name');
  }
}

void main() {
  group('Node.js d3-axis v3.0.0 reference parity', () {
    for (final c in axisReferenceCases) {
      test(c.name, () {
        final layout = _runCase(c.name);
        expect(layout.domainPath(), c.domainPath);
        expect(layout.direction * layout.tickSizeInner, c.tickLineEnd);
        expect(layout.direction * layout.spacing, c.labelCoord);
        expect(layout.ticks, hasLength(c.positions.length));
        expect(layout.tickPositions, hasLength(c.positions.length));
        for (var i = 0; i < c.positions.length; ++i) {
          expect(layout.ticks[i].position, closeTo(c.positions[i], 1e-11));
          expect(layout.tickPositions[i], closeTo(c.positions[i], 1e-11));
          expect(layout.ticks[i].label, c.labels[i]);
        }
      });
    }
  });
}
