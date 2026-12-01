// Original code, not ported from D3: d3-axis studio rebuild and paint tests.

import 'package:d3_demo/pages/axis_page.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pumpPage(WidgetTester tester, AxisDemoController model) async {
  await tester.binding.setSurfaceSize(const Size(1000, 1200));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(body: AxisDemoPage(controller: model)),
    ),
  );
}

RenderRepaintBoundary _canvasBoundary(WidgetTester tester) =>
    tester.renderObject<RenderRepaintBoundary>(
      find.byKey(const ValueKey('axis.boundary')),
    );

extension on RenderRepaintBoundary {
  int get paints => debugSymmetricPaintCount + debugAsymmetricPaintCount;
}

void main() {
  testWidgets(
    'scrubbing domain pan and sliders rebuilds zero chips and zero page state',
    (tester) async {
      final model = AxisDemoController();
      addTearDown(model.dispose);
      await _pumpPage(tester, model);
      await tester.pump();

      final boundary = _canvasBoundary(tester);
      final initialPaints = boundary.paints;
      final initialLayouts = model.paintCache.textLayoutCount;
      expect(initialLayouts, greaterThan(0));

      var pageOrChipRebuilds = 0;
      var otherSliderRebuilds = 0;
      var zoomSliderRebuilds = 0;
      final previous = debugOnRebuildDirtyWidget;
      debugOnRebuildDirtyWidget = (element, builtOnce) {
        final w = element.widget;
        if (w is AxisDemoPage ||
            w.key == const ValueKey('axis.controls') ||
            w is ChoiceChip) {
          pageOrChipRebuilds++;
        }
        if (w is Slider) {
          if (w.key == const ValueKey('axis.slider.zoom')) {
            zoomSliderRebuilds++;
          } else {
            otherSliderRebuilds++;
          }
        }
        previous?.call(element, builtOnce);
      };
      addTearDown(() => debugOnRebuildDirtyWidget = previous);

      // 1. Scrub domain pan across 30 frames: 0 chips, 0 sliders, 0 page
      //    rebuilds; only RepaintBoundary canvas repaints!
      for (var i = 1; i <= 30; ++i) {
        model.setDomainPan(-0.5 + i * 0.03);
        await tester.pump();
      }
      expect(pageOrChipRebuilds, 0);
      expect(otherSliderRebuilds, 0);
      expect(zoomSliderRebuilds, 0);
      expect(boundary.paints, greaterThanOrEqualTo(initialPaints + 30));

      // 2. Scrub tick padding (unchanged labels) across 20 frames:
      //    TextPainter cache performs ZERO new text layouts!
      final layoutsBeforePadding = model.paintCache.textLayoutCount;
      for (var i = 1; i <= 20; ++i) {
        model.setTickPadding(i % 12 + 1.0);
        await tester.pump();
      }
      expect(pageOrChipRebuilds, 0);
      expect(model.paintCache.textLayoutCount, layoutsBeforePadding);

      // 3. Scrub domainZoom slider across 15 frames: 0 chips, 0 page rebuilds,
      //    only the zoom slider's scoped builder updates.
      for (var i = 1; i <= 15; ++i) {
        model.setDomainZoom(0.5 + i * 0.15);
        await tester.pump();
      }
      expect(pageOrChipRebuilds, 0);
      expect(zoomSliderRebuilds, 15);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('switches across all 6 scale types and toggles gridlines', (
    tester,
  ) async {
    final model = AxisDemoController();
    addTearDown(model.dispose);
    await _pumpPage(tester, model);
    await tester.pump();

    for (final kind in AxisScaleKind.values) {
      await tester.tap(find.byKey(ValueKey('axis.scale.${kind.name}')));
      await tester.pump();
      expect(model.scaleKind.value, kind);
    }

    expect(model.showGridlines.value, isTrue);
    await tester.tap(find.byKey(const ValueKey('axis.gridlines')));
    await tester.pump();
    expect(model.showGridlines.value, isFalse);

    expect(find.byKey(const ValueKey('axis.readout')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
