// Original code, not ported from D3: dispatch demo isolation and rebuild tests.

import 'package:d3_demo/pages/dispatch_page.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('burst capture retains the exact history of individual dispatches', () {
    final burst = DispatchDemoController();
    final individual = DispatchDemoController();
    addTearDown(burst.dispose);
    addTearDown(individual.dispose);
    for (final type in ['tick', 'end']) {
      burst.fire(type, 1000);
      for (var i = 0; i < 1000; i++) {
        individual.fire(type);
      }
      expect(burst.events, individual.events);
      expect(burst.deliveries, individual.deliveries);
      expect(burst.length, individual.length);
      for (var i = 0; i < burst.length; i++) {
        expect(burst.eventAt(i), individual.eventAt(i));
        expect(burst.rowAt(i), individual.rowAt(i));
      }
    }
  });

  testWidgets('bursts never rebuild the page or static controls', (
    tester,
  ) async {
    final model = DispatchDemoController();
    addTearDown(model.dispose);
    await tester.binding.setSurfaceSize(const Size(1000, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: DispatchDemoPage(controller: model)),
      ),
    );
    var staticBuilds = 0;
    final previous = debugOnRebuildDirtyWidget;
    debugOnRebuildDirtyWidget = (element, builtOnce) {
      if (element.widget is DispatchDemoPage ||
          element.widget.key == const ValueKey('dispatch.controls')) {
        staticBuilds++;
      }
      previous?.call(element, builtOnce);
    };
    addTearDown(() => debugOnRebuildDirtyWidget = previous);
    await tester.tap(find.byKey(const ValueKey('dispatch.burst')));
    for (var i = 0; i < 110; i++) {
      await tester.pump(const Duration(milliseconds: 8));
    }
    expect(staticBuilds, 0);
    expect(model.events, 1000);
    expect(model.deliveries, 2000);
    expect(model.length, DispatchDemoController.capacity);
    expect(find.textContaining('2000 deliveries'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test(
    'large bursts keep bounded storage and coalesce readout notifications',
    () {
      final model = DispatchDemoController();
      addTearDown(model.dispose);
      var notifications = 0;
      model.readout.addListener(() => notifications++);
      model.fire('tick', 100000);
      expect(model.length, 128);
      expect(model.deliveries, 200000);
      expect(model.eventAt(model.length - 1), 100000);
      expect(notifications, 0);
      model.frame(8);
      expect(notifications, 1);
      model.frame(16);
      expect(notifications, 1);
      model
        ..fire('tick')
        ..frame(24);
      expect(notifications, 1);
      model.frame(108);
      expect(notifications, 2);
    },
  );

  testWidgets('pulse frames do not invalidate static canvas labels', (
    tester,
  ) async {
    final model = DispatchDemoController();
    addTearDown(model.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: DispatchDemoPage(controller: model)),
      ),
    );
    final flow = tester.renderObject<RenderCustomPaint>(
      find.byKey(const ValueKey('dispatch.flow')),
    );
    final pulses = tester.renderObject<RenderCustomPaint>(
      find.byKey(const ValueKey('dispatch.pulses')),
    );
    model
      ..fire('tick', 1000)
      ..frame(8);
    expect(flow.debugNeedsPaint, isFalse);
    expect(pulses.debugNeedsPaint, isTrue);
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'editing and toggling a copy leaves original subscriptions intact',
    (tester) async {
      final model = DispatchDemoController();
      addTearDown(model.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: DispatchDemoPage(controller: model)),
        ),
      );
      await tester.tap(find.byKey(const ValueKey('dispatch.copy')));
      await tester.pump();
      expect(model.isolated, isTrue);
      await tester.tap(find.byKey(const ValueKey('dispatch.subscribe.0')));
      await tester.pump();
      expect(model.bus.onGet('tick.sim'), isNull);
      expect(model.original.onGet('tick.sim'), isNotNull);
      await tester.enterText(
        find.byKey(const ValueKey('dispatch.name.0')),
        'end.copy',
      );
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(model.names[0], 'end.copy');
      await tester.tap(find.byKey(const ValueKey('dispatch.copy')));
      await tester.pump();
      expect(model.names[0], 'tick.sim');
      expect(find.text('tick.sim'), findsOneWidget);
      expect(model.enabled[0], isTrue);
      model.rename(0, 'end.sim');
      expect(model.bus.onGet('tick.sim'), isNull);
      expect(model.bus.onGet('end.sim'), isNotNull);
      expect(() => model.rename(0, 'bad.name'), throwsArgumentError);
      expect(model.bus.onGet('end.sim'), isNotNull);
    },
  );
}
