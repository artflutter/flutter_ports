// Original code, not ported from d3-axis: Flutter Canvas rendering tests.

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart' hide Axis;
import 'package:flutter_d3_axis_port/flutter_d3_axis_port.dart';
import 'package:flutter_d3_scale_port/d3_scale.dart';
import 'package:flutter_test/flutter_test.dart';

void _recordPaint(void Function(Canvas canvas) draw) {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  draw(canvas);
  recorder.endRecording().dispose();
}

void main() {
  group('paintAxis and AxisPaintCache', () {
    test('paints all 4 orientations with cached TextPainters', () {
      final cache = AxisPaintCache();
      final scale = scaleLinear(domain: [0, 100], range: [0, 200]);

      for (final orientation in AxisOrientation.values) {
        final layout = Axis.linear(orientation, scale).ticksCount(5).layout();
        _recordPaint((canvas) {
          paintAxis(
            canvas,
            layout,
            origin: const Offset(40, 40),
            style: const AxisStyle(
              domainColor: Color(0xFF334155),
              gridColor: Color(0x22334155),
              gridLength: 160,
            ),
            cache: cache,
          );
        });
      }

      // The 6 labels (0, 20, 40, 60, 80, 100) are laid out once and reused
      // across all 4 orientations!
      final layoutsAfterFirstPass = cache.textLayoutCount;
      expect(layoutsAfterFirstPass, 6);
      expect(cache.cachedLabelCount, 6);

      // Re-painting the same labels performs zero additional TextPainter
      // layouts.
      final layout = Axis.linear(
        AxisOrientation.bottom,
        scale,
      ).ticksCount(5).layout();
      _recordPaint((canvas) {
        paintAxis(
          canvas,
          layout,
          style: const AxisStyle(domainColor: Color(0xFF334155)),
          cache: cache,
        );
      });
      expect(cache.textLayoutCount, layoutsAfterFirstPass);

      // Changing TextStyle invalidates the cache cleanly.
      _recordPaint((canvas) {
        paintAxis(
          canvas,
          layout,
          style: const AxisStyle(
            labelStyle: TextStyle(color: Color(0xFF111827), fontSize: 12),
          ),
          cache: cache,
        );
      });
      expect(cache.textLayoutCount, layoutsAfterFirstPass + 6);
    });

    test(
      'supports separate tick stroke styling, hidden elements, and rotation',
      () {
        final cache = AxisPaintCache();
        final layout = Axis.band<String>(
          AxisOrientation.bottom,
          scaleBand<String>(domain: ['A', 'B', 'C'], range: [0, 180]),
        ).layout();

        _recordPaint((canvas) {
          paintAxis(
            canvas,
            layout,
            style: const AxisStyle(
              tickColor: Color(0xFFFF0000),
              tickStrokeWidth: 2,
              labelRotation: -math.pi / 6,
            ),
            cache: cache,
          );
        });
        expect(cache.cachedLabelCount, 3);

        _recordPaint((canvas) {
          paintAxis(
            canvas,
            layout,
            style: const AxisStyle(
              showDomain: false,
              showTicks: false,
              showLabels: false,
            ),
            cache: cache,
          );
        });
      },
    );

    test('AxisStyle copyWith and value equality', () {
      const base = AxisStyle();
      final modified = base.copyWith(
        domainColor: const Color(0xFF1E293B),
        gridLength: 100,
      );
      expect(modified, isNot(base));
      expect(
        modified,
        const AxisStyle(domainColor: Color(0xFF1E293B), gridLength: 100),
      );
      expect(
        modified.hashCode,
        const AxisStyle(
          domainColor: Color(0xFF1E293B),
          gridLength: 100,
        ).hashCode,
      );
    });
  });

  group('D3AxisPainter widget rendering', () {
    testWidgets('renders inside CustomPaint and honors shouldRepaint', (
      tester,
    ) async {
      final scale = scaleLinear(domain: [0, 50], range: [0, 240]);
      final layout1 = axisBottom(scale.toAxisScale()).ticksCount(5).layout();
      final layout2 = axisBottom(scale.toAxisScale()).ticksCount(10).layout();

      final painter1 = D3AxisPainter<num>(
        layout: layout1,
        origin: const Offset(20, 20),
      );
      final painter1Copy = D3AxisPainter<num>(
        layout: layout1,
        origin: const Offset(20, 20),
      );
      final painter2 = D3AxisPainter<num>(
        layout: layout2,
        origin: const Offset(20, 20),
      );

      expect(painter1.shouldRepaint(painter1Copy), isFalse);
      expect(painter1.shouldRepaint(painter2), isTrue);

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: SizedBox(
            width: 300,
            height: 80,
            child: CustomPaint(painter: painter1),
          ),
        ),
      );
      expect(painter1.cache.cachedLabelCount, greaterThan(0));
    });
  });
}
