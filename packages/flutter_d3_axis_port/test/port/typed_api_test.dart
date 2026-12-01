// Original code, not ported from d3-axis: static type contract tests.

import 'dart:typed_data';

import 'package:flutter_d3_axis_port/d3_axis.dart';
import 'package:flutter_d3_path_port/d3_path.dart';
import 'package:flutter_d3_scale_port/d3_scale.dart';
import 'package:flutter_d3_time_port/d3_time.dart';
import 'package:test/test.dart';

void main() {
  group('static type contracts and API ergonomics', () {
    test('axisIdentity is generic and preserves type', () {
      expect(axisIdentity<int>(42), 42);
      expect(axisIdentity<String>('hello'), 'hello');
      expect(axisIdentity<double>(3.5), 3.5);
    });

    test('AxisOrientation direction and orientation flags', () {
      expect(AxisOrientation.top.direction, -1);
      expect(AxisOrientation.top.isHorizontal, isTrue);
      expect(AxisOrientation.top.isVertical, isFalse);

      expect(AxisOrientation.right.direction, 1);
      expect(AxisOrientation.right.isHorizontal, isFalse);
      expect(AxisOrientation.right.isVertical, isTrue);

      expect(AxisOrientation.bottom.direction, 1);
      expect(AxisOrientation.bottom.isHorizontal, isTrue);
      expect(AxisOrientation.bottom.isVertical, isFalse);

      expect(AxisOrientation.left.direction, -1);
      expect(AxisOrientation.left.isHorizontal, isFalse);
      expect(AxisOrientation.left.isVertical, isTrue);
    });

    test(
      'concrete Axis factories and .toAxisScale() produce typed layouts',
      () {
        final lin = Axis.linear(
          AxisOrientation.bottom,
          scaleLinear(domain: [0, 10], range: [0, 100]),
        );
        expect(lin, isA<Axis<num>>());
        final linLayout = lin.layout();
        expect(linLayout, isA<AxisLayout<num>>());
        expect(linLayout.ticks.first, isA<AxisTick<num>>());
        expect(linLayout.tickPositions, isA<Float64List>());
        expect(() => linLayout.tickPositions[0] = 999, throwsUnsupportedError);
        expect(
          () => linLayout.ticks.add(
            const AxisTick<num>(value: 0, position: 0, label: '0'),
          ),
          throwsUnsupportedError,
        );

        final timeAxis = Axis.time(
          AxisOrientation.top,
          scaleUtc(
            domain: [DateTime.utc(2024), DateTime.utc(2025)],
            range: [0, 365],
          ),
        ).ticksInterval(utcMonth.every(3)!, '%b');
        expect(timeAxis, isA<Axis<DateTime>>());
        final timeLayout = timeAxis.layout();
        expect(timeLayout, isA<AxisLayout<DateTime>>());
        expect(timeLayout.ticks.first.value, isA<DateTime>());

        final bandAxis = Axis.band<String>(
          AxisOrientation.left,
          scaleBand<String>(domain: ['A', 'B'], range: [0, 100]),
        );
        expect(bandAxis, isA<Axis<String>>());
        final bandLayout = bandAxis.layout();
        expect(bandLayout, isA<AxisLayout<String>>());
        expect(bandLayout.ticks.map((t) => t.value), ['A', 'B']);
      },
    );

    test(
      'named constructors and tickSize setter update both inner and outer',
      () {
        final s = scaleLinear(domain: [0, 10], range: [0, 200]).toAxisScale();
        final a = Axis<num>.top(s)..tickSize = 10;
        expect(a.orientation, AxisOrientation.top);
        expect(a.tickSize, 10);
        expect(a.tickSizeInner, 10);
        expect(a.tickSizeOuter, 10);

        expect(Axis<num>.right(s).orientation, AxisOrientation.right);
        expect(Axis<num>.bottom(s).orientation, AxisOrientation.bottom);
        expect(Axis<num>.left(s).orientation, AxisOrientation.left);

        a.tickFormat = (v) => '${v.toInt()}%';
        final layout = a();
        expect(layout.ticks.first.label, '0%');
      },
    );

    test('AxisScale.custom works cleanly with zero dynamic', () {
      final custom = AxisScale.custom<int>(
        project: (v) => v * 50.0,
        range: () => <double>[0, 100],
        domain: () => <int>[0, 1, 2],
        ticks: (_) => <int>[0, 1, 2],
        tickFormat: (_) =>
            (v) => '#$v',
      );
      final layout = axisBottom(custom).layout();
      expect(layout.ticks.map((t) => t.label), ['#0', '#1', '#2']);
      expect(layout.ticks.map((t) => t.position), [0.5, 50.5, 100.5]);
      expect(layout.domainPath(), 'M0.5,6V0.5H100.5V6');
    });

    test('AxisTickSpec, AxisTick, and AxisLayout equality and hashCode', () {
      const s1 = AxisTickCount(5, '.1f');
      const s2 = AxisTickCount(5, '.1f');
      const s3 = AxisTickCount(10, '.1f');
      expect(s1, s2);
      expect(s1.hashCode, s2.hashCode);
      expect(s1, isNot(s3));
      expect(s1.toString(), 'AxisTickCount(5, .1f)');

      const i1 = AxisTickInterval(utcDay, '%d');
      const i2 = AxisTickInterval(utcDay, '%d');
      expect(i1, i2);
      expect(i1.hashCode, i2.hashCode);

      const t1 = AxisTick<int>(value: 1, position: 10.5, label: '1');
      const t2 = AxisTick<int>(value: 1, position: 10.5, label: '1');
      expect(t1, t2);
      expect(t1.hashCode, t2.hashCode);
      expect(t1.toString(), 'AxisTick(value: 1, position: 10.5, label: 1)');

      final s = scaleLinear(domain: [0, 10], range: [0, 100]).toAxisScale();
      final l1 = axisBottom(s).layout();
      final l2 = axisBottom(s).layout();
      expect(l1, l2);
      expect(l1.hashCode, l2.hashCode);

      final p = path();
      l1.draw(p);
      expect(p.toString(), isNotEmpty);
    });
  });
}
