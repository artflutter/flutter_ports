// Original code, not ported from D3: timer frame rebuild and lifecycle checks.

import 'package:d3_demo/main.dart';
import 'package:d3_demo/pages/timer_page.dart';
import 'package:flutter_d3_timer_port/flutter_d3_timer_port.dart' as d3;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('changing the period never replays missed intervals', (
    tester,
  ) async {
    final previous = d3.setTimerClock(
      _Clock(
        () => tester.binding.clock.now().millisecondsSinceEpoch.toDouble(),
      ),
    );
    final model = TimerDemoController();
    try {
      model.restart();
      await tester.pump(const Duration(minutes: 1));
      final lastPulse = model.pulseTime;
      model.changePeriod(100);
      await tester.pump(const Duration(milliseconds: 50));
      expect(model.pulseTime, lastPulse);
      await tester.pump(const Duration(milliseconds: 70));
      expect(model.pulseTime, greaterThanOrEqualTo(60100));
      expect(model.pulseTime, lessThanOrEqualTo(model.elapsed[0]));
    } finally {
      model.dispose();
      d3.setTimerClock(previous);
    }
  });
  testWidgets('timer tab opens and suspends in the combined app', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1200, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const D3DemoApp(initialTab: 19));
    expect(find.text('Time, together'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('timer.flush')));
    await tester.pump(const Duration(milliseconds: 17));
    await tester.ensureVisible(find.text('Color'));
    await tester.tap(find.text('Color'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 10));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
  testWidgets('120 Hz frames rebuild no page, slider or button', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1000, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: TimerDemoPage())),
    );
    await tester.pump(const Duration(milliseconds: 17));
    var builds = 0;
    final previous = debugOnRebuildDirtyWidget;
    debugOnRebuildDirtyWidget = (element, builtOnce) {
      if (element.widget is TimerDemoPage ||
          element.widget is Slider ||
          element.widget is FilledButton ||
          element.widget is OutlinedButton) {
        builds++;
      }
      previous?.call(element, builtOnce);
    };
    addTearDown(() => debugOnRebuildDirtyWidget = previous);
    for (var i = 0; i < 240; i++) {
      await tester.pump(const Duration(microseconds: 8333));
    }
    expect(builds, 0);
    expect(tester.takeException(), isNull);
    await tester.tap(find.byKey(const ValueKey('timer.pause')));
    await tester.pump();
    expect(find.text('Start'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('timer.restart')));
    await tester.pump();
    expect(find.text('Pause'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 10));
    expect(tester.binding.transientCallbackCount, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tab deactivation cancels frames and all alarms', (tester) async {
    Widget page(bool enabled) => MaterialApp(
      home: Scaffold(
        body: TickerMode(enabled: enabled, child: const TimerDemoPage()),
      ),
    );
    await tester.pumpWidget(page(true));
    await tester.pump(const Duration(milliseconds: 17));
    await tester.pumpWidget(page(false));
    await tester.pump(const Duration(seconds: 10));
    expect(tester.binding.transientCallbackCount, 0);
    await tester.pumpWidget(page(true));
    await tester.pump(const Duration(milliseconds: 17));
    expect(tester.binding.transientCallbackCount, greaterThan(0));
    await tester.pumpWidget(const SizedBox.shrink());
    expect(tester.takeException(), isNull);
  });
}

final class _Clock(final double Function() readNow) implements d3.TimerClock {
  final _alarms = d3.AsyncTimerClock();
  @override
  double now() => readNow();
  @override
  d3.TimerHandle requestFrame(void Function() callback) =>
      _alarms.requestFrame(callback);
  @override
  d3.TimerHandle schedule(double delay, void Function() callback) =>
      _alarms.schedule(delay, callback);
  @override
  d3.TimerHandle repeat(double delay, void Function() callback) =>
      _alarms.repeat(delay, callback);
}
