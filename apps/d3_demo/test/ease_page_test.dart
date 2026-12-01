// Original code, not ported from D3: ease lab model, rebuild and paint tests.

import 'package:d3_demo/pages/ease_page.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_d3_ease_port/flutter_d3_ease_port.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pumpPage(
  WidgetTester tester,
  EaseDemoController model, {
  ValueNotifier<bool>? visible,
}) async {
  await tester.binding.setSurfaceSize(const Size(1000, 1200));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final page = EaseDemoPage(controller: model);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: visible == null
            ? page
            : ValueListenableBuilder<bool>(
                valueListenable: visible,
                builder: (context, enabled, child) =>
                    TickerMode(enabled: enabled, child: child!),
                child: page,
              ),
      ),
    ),
  );
}

RenderRepaintBoundary _boundaryOf(WidgetTester tester, String key) {
  final paint = tester.renderObject(find.byKey(ValueKey(key)));
  return paint.parent! as RenderRepaintBoundary;
}

/// The paints of a boundary, with and without its parent.
extension on RenderRepaintBoundary {
  int get paints => debugSymmetricPaintCount + debugAsymmetricPaintCount;
}

String _readout(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const ValueKey('ease.readout'))).data!;

void main() {
  test('each family and form gives the typed easing of the library', () {
    final model = EaseDemoController();
    addTearDown(model.dispose);
    for (final family in EaseFamily.values) {
      model.selectFamily(family);
      for (final mode in EaseMode.values) {
        final ease = model.easeFor(mode);
        expect(ease(0), closeTo(0, 1e-12), reason: '$family $mode');
        expect(ease(1), 1, reason: '$family $mode');
      }
    }
    model
      ..selectFamily(EaseFamily.poly)
      ..selectMode(EaseMode.easeIn)
      ..setExponent(4);
    expect(model.ease(0.5), easePolyIn.exponent(4)(0.5));
    expect(model.expression, 'easePolyIn.exponent(4.00)');
    model
      ..selectFamily(EaseFamily.elastic)
      ..selectMode(EaseMode.easeOut)
      ..setAmplitude(1.2)
      ..setPeriod(0.4);
    expect(model.ease(0.3), easeElasticOut.amplitude(1.2).period(0.4)(0.3));
    expect(model.valueRange.$2, greaterThan(1));
    model
      ..selectFamily(EaseFamily.back)
      ..setOvershoot(2.5);
    expect(model.ease(0.7), easeBackOut.overshoot(2.5)(0.7));
    expect(model.values.first, closeTo(0, 1e-12));
    expect(model.values.last, 1);
  });

  testWidgets('animation frames rebuild no static widget and build no path', (
    tester,
  ) async {
    final model = EaseDemoController();
    addTearDown(model.dispose);
    await _pumpPage(tester, model);
    await tester.pump(const Duration(milliseconds: 8));
    final paths = debugEaseCurvePathBuilds;
    final curve = _boundaryOf(tester, 'ease.curve');
    final lanes = _boundaryOf(tester, 'ease.lanes');
    final cursor = _boundaryOf(tester, 'ease.cursor');
    final motion = _boundaryOf(tester, 'ease.motion');
    final curvePaints = curve.paints;
    final lanePaints = lanes.paints;
    final cursorPaints = cursor.paints;
    final motionPaints = motion.paints;
    var staticBuilds = 0;
    var readoutBuilds = 0;
    final previous = debugOnRebuildDirtyWidget;
    debugOnRebuildDirtyWidget = (element, builtOnce) {
      final widget = element.widget;
      if (widget is EaseDemoPage ||
          widget.key == const ValueKey('ease.controls') ||
          widget is Slider ||
          widget is ChoiceChip) {
        staticBuilds++;
      }
      if (widget is ValueListenableBuilder<double>) readoutBuilds++;
      previous?.call(element, builtOnce);
    };
    addTearDown(() => debugOnRebuildDirtyWidget = previous);
    final before = _readout(tester);
    for (var i = 0; i < 120; i++) {
      await tester.pump(const Duration(milliseconds: 8));
    }
    expect(staticBuilds, 0);
    expect(readoutBuilds, 120);
    expect(_readout(tester), isNot(before));
    expect(debugEaseCurvePathBuilds, paths);
    expect(curve.paints, curvePaints);
    expect(lanes.paints, lanePaints);
    expect(cursor.paints, cursorPaints + 120);
    expect(motion.paints, motionPaints + 120);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a parameter change builds the curve path once', (tester) async {
    final model = EaseDemoController();
    addTearDown(model.dispose);
    await _pumpPage(tester, model);
    await tester.tap(find.byKey(const ValueKey('ease.family.poly')));
    await tester.pump();
    expect(model.family, EaseFamily.poly);
    expect(find.byKey(const ValueKey('ease.slider.exponent')), findsOneWidget);
    final paths = debugEaseCurvePathBuilds;
    await tester.tap(find.byKey(const ValueKey('ease.slider.exponent')));
    await tester.pump();
    expect(model.exponent, isNot(3));
    expect(debugEaseCurvePathBuilds, paths + 1);
    await tester.pump(const Duration(milliseconds: 100));
    expect(debugEaseCurvePathBuilds, paths + 1);
    await tester.tap(find.byKey(const ValueKey('ease.mode.easeOut')));
    await tester.pump();
    expect(model.mode, EaseMode.easeOut);
    expect(debugEaseCurvePathBuilds, paths + 2);
    await tester.tap(find.byKey(const ValueKey('ease.family.elastic')));
    await tester.pump();
    expect(find.byKey(const ValueKey('ease.slider.amplitude')), findsOneWidget);
    expect(find.byKey(const ValueKey('ease.slider.period')), findsOneWidget);
    expect(find.byKey(const ValueKey('ease.slider.exponent')), findsNothing);
    expect(
      find.text('easeElasticOut.amplitude(1.00).period(0.30)'),
      findsOneWidget,
    );
  });

  testWidgets('a hidden tab stops the clock and a shown tab restarts it', (
    tester,
  ) async {
    final model = EaseDemoController();
    addTearDown(model.dispose);
    final visible = ValueNotifier<bool>(true);
    addTearDown(visible.dispose);
    await _pumpPage(tester, model, visible: visible);
    await tester.pump(const Duration(milliseconds: 200));
    visible.value = false;
    await tester.pump();
    final hidden = _readout(tester);
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(_readout(tester), hidden);
    expect(tester.binding.hasScheduledFrame, isFalse);
    visible.value = true;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(_readout(tester), isNot(hidden));
  });

  testWidgets('pause holds t, replay starts at 0, unmount disposes cleanly', (
    tester,
  ) async {
    final model = EaseDemoController();
    addTearDown(model.dispose);
    await _pumpPage(tester, model);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byKey(const ValueKey('ease.play')));
    await tester.pump();
    final paused = _readout(tester);
    await tester.pump(const Duration(milliseconds: 300));
    expect(_readout(tester), paused);
    await tester.tap(find.byKey(const ValueKey('ease.replay')));
    await tester.pump();
    expect(_readout(tester), startsWith('t = 0.000'));
    await tester.tap(find.byKey(const ValueKey('ease.play')));
    // The first tick of a started ticker has the elapsed time 0.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(_readout(tester), isNot(startsWith('t = 0.000')));
    await tester.pumpWidget(const SizedBox());
    expect(tester.takeException(), isNull);
  });
}
