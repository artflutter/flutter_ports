// Original code, not ported from D3: rebuild-count & lifecycle tests for
// ZoomDemoPage.

import 'package:d3_demo/main.dart';
import 'package:d3_demo/pages/zoom_page.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_d3_timer_port/flutter_d3_timer_port.dart' as d3timer;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'wheel, drag pan, and interpolateZoom flight rebuild 0 buttons or chips',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1200, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final timeSource = _TestClock(
        () => tester.binding.clock.now().millisecondsSinceEpoch.toDouble(),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: ZoomDemoPage(timeSource: timeSource)),
        ),
      );
      await tester.pump();

      expect(find.text('Pan, Zoom & Smooth Flights'), findsOneWidget);
      expect(find.byKey(const ValueKey('zoom.readout')), findsOneWidget);
      expect(find.textContaining('k = 1.00×'), findsOneWidget);

      var pageAndControlRebuilds = 0;
      final previous = debugOnRebuildDirtyWidget;
      debugOnRebuildDirtyWidget = (element, builtOnce) {
        final w = element.widget;
        if (w is ZoomDemoPage ||
            w is FilledButton ||
            w is OutlinedButton ||
            w is FilterChip) {
          pageAndControlRebuilds++;
        }
        previous?.call(element, builtOnce);
      };
      addTearDown(() => debugOnRebuildDirtyWidget = previous);

      // 1. Continuous mouse wheel zooming over the viewport.
      final center = tester.getCenter(
        find.byKey(const ValueKey('zoom.viewport')),
      );
      final mouse = TestPointer(1, PointerDeviceKind.mouse);
      await tester.sendEventToBinding(mouse.hover(center));
      for (var i = 0; i < 6; i++) {
        await tester.sendEventToBinding(mouse.scroll(const Offset(0, -120)));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.textContaining('k = 1.00×'), findsNothing);
      expect(pageAndControlRebuilds, 0);

      // 2. Drag pan across the viewport.
      await tester.drag(
        find.byKey(const ValueKey('zoom.viewport')),
        const Offset(80, -40),
      );
      await tester.pump(const Duration(milliseconds: 500));
      expect(pageAndControlRebuilds, 0);

      // 3. Smooth interpolateZoom flight to Alpha cluster over 120 Hz frames.
      await tester.tap(find.byKey(const ValueKey('zoom.fly.alpha')));
      await tester.pump(const Duration(microseconds: 8333));
      // Ignore the button's press-state transition; count flight frames only.
      pageAndControlRebuilds = 0;
      for (var i = 0; i < 90; i++) {
        await tester.pump(const Duration(microseconds: 8333));
      }
      expect(find.textContaining('k = 4.50×'), findsOneWidget);
      expect(pageAndControlRebuilds, 0);

      // 4. Smooth Reset back to identity.
      await tester.tap(find.byKey(const ValueKey('zoom.reset')));
      await tester.pump(const Duration(microseconds: 8333));
      pageAndControlRebuilds = 0;
      for (var i = 0; i < 80; i++) {
        await tester.pump(const Duration(microseconds: 8333));
      }
      expect(find.textContaining('k = 1.00×'), findsOneWidget);
      expect(pageAndControlRebuilds, 0);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 2));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'tab deactivation cancels active interpolateZoom flight cleanly',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1200, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(const D3DemoApp(initialTab: 24));
      await tester.pump();
      expect(find.text('Pan, Zoom & Smooth Flights'), findsOneWidget);

      // Start a smooth flight, then immediately switch away to Color tab.
      await tester.tap(find.byKey(const ValueKey('zoom.fly.beta')));
      await tester.pump(const Duration(milliseconds: 32));

      await tester.ensureVisible(find.text('Color'));
      await tester.tap(find.text('Color'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('scaleExtent and translateExtent lock toggles work', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1200, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: ZoomDemoPage())),
    );
    await tester.pump();

    await tester.tap(find.byKey(const ValueKey('zoom.lockTranslate')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('zoom.lockScale')));
    await tester.pump();
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
  });
}

final class _TestClock(final double Function() readNow)
    implements d3timer.TimerClock {
  final _alarms = d3timer.AsyncTimerClock();

  @override
  double now() => readNow();

  @override
  d3timer.TimerHandle requestFrame(void Function() callback) =>
      _alarms.requestFrame(callback);

  @override
  d3timer.TimerHandle schedule(double delay, void Function() callback) =>
      _alarms.schedule(delay, callback);

  @override
  d3timer.TimerHandle repeat(double delay, void Function() callback) =>
      _alarms.repeat(delay, callback);
}
