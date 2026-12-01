// Original code, not ported from D3: tests of the d3-force tab.

import 'package:d3_demo/main.dart';
import 'package:d3_demo/pages/force_page.dart';
import 'package:flutter_d3_timer_port/flutter_d3_timer_port.dart' as timer;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The clock that is installed now. The swap cancels the registrations of
/// the installed clock: call it only when no timer runs.
timer.TimerClock _installedClock() {
  final current = timer.setTimerClock(timer.AsyncTimerClock());
  timer.setTimerClock(current);
  return current;
}

Widget _page(ForceDemoController model, {bool enabled = true}) => MaterialApp(
  home: Scaffold(
    body: TickerMode(
      enabled: enabled,
      child: ForceDemoPage(controller: model),
    ),
  ),
);

Future<void> _phone(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(const Size(412, 915));
  addTearDown(() => tester.binding.setSurfaceSize(null));
}

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 10));
  expect(tester.binding.transientCallbackCount, 0);
  expect(tester.takeException(), isNull);
}

void main() {
  testWidgets('the tab shows the whole canvas at 412 x 915', (tester) async {
    await _phone(tester);
    // The page in the frame of the app: an app bar and a bottom navigation
    // bar of the phone layout.
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          appBar: AppBar(title: const Text('D3 for Flutter')),
          body: const ForceDemoPage(),
          bottomNavigationBar: NavigationBar(
            destinations: const [
              NavigationDestination(icon: Icon(Icons.bolt), label: 'Timer'),
              NavigationDestination(icon: Icon(Icons.timer), label: 'Ease'),
              NavigationDestination(
                icon: Icon(Icons.scatter_plot),
                label: 'Force',
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 17));
    expect(find.text('Force · a physics playground'), findsOneWidget);
    final canvas = tester.getRect(find.byKey(const ValueKey('force.canvas')));
    final bar = tester.getRect(find.byType(NavigationBar));
    expect(canvas.top, greaterThanOrEqualTo(0));
    expect(canvas.bottom, lessThanOrEqualTo(bar.top));
    expect(canvas.width, greaterThan(300));
    await _unmount(tester);
  });

  testWidgets('ticks repaint the canvas and rebuild no control', (
    tester,
  ) async {
    await _phone(tester);
    final model = ForceDemoController();
    addTearDown(model.dispose);
    await tester.pumpWidget(_page(model));
    await tester.pump(const Duration(milliseconds: 17));
    final ticks = model.ticks;
    var builds = 0;
    final previous = debugOnRebuildDirtyWidget;
    debugOnRebuildDirtyWidget = (element, builtOnce) {
      final widget = element.widget;
      if (widget is ForceDemoPage ||
          widget is Slider ||
          widget is SegmentedButton<ForcePreset> ||
          widget is FilledButton) {
        builds++;
      }
      previous?.call(element, builtOnce);
    };
    addTearDown(() => debugOnRebuildDirtyWidget = previous);
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(model.ticks, greaterThan(ticks + 50));
    expect(builds, 0);
    expect(find.textContaining('${model.nodes.length} nodes'), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('the presets switch the layout and its node count', (
    tester,
  ) async {
    await _phone(tester);
    final model = ForceDemoController();
    addTearDown(model.dispose);
    await tester.pumpWidget(_page(model));
    await tester.pump(const Duration(milliseconds: 17));
    expect(model.nodes, hasLength(120));
    expect(model.links, isNotEmpty);
    await tester.tap(find.byKey(const ValueKey('force.preset.bubbles')));
    await tester.pump(const Duration(milliseconds: 17));
    expect(model.preset, ForcePreset.bubbles);
    expect(model.nodes, hasLength(200));
    expect(model.links, isEmpty);
    expect(model.simulation!.nodes, same(model.nodes));
    await tester.tap(find.byKey(const ValueKey('force.preset.orbit')));
    await tester.pump(const Duration(milliseconds: 17));
    expect(model.nodes, hasLength(150));
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(find.textContaining('150 nodes'), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('the sliders change the forces and reheat', (tester) async {
    await _phone(tester);
    final model = ForceDemoController();
    addTearDown(model.dispose);
    await tester.pumpWidget(_page(model));
    for (var i = 0; i < 300; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(model.simulation!.alpha, lessThan(0.3));
    await tester.drag(
      find.byKey(const ValueKey('force.slider.charge')),
      const Offset(-60, 0),
    );
    expect(model.charge, lessThan(-40));
    expect(model.simulation!.alpha, greaterThanOrEqualTo(0.29));
    await tester.pump(const Duration(milliseconds: 17));
    await _unmount(tester);
  });

  testWidgets('reheat sets alpha to 1', (tester) async {
    await _phone(tester);
    final model = ForceDemoController();
    addTearDown(model.dispose);
    await tester.pumpWidget(_page(model));
    for (var i = 0; i < 100; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(model.simulation!.alpha, lessThan(0.5));
    await tester.ensureVisible(find.byKey(const ValueKey('force.reheat')));
    await tester.tap(find.byKey(const ValueKey('force.reheat')));
    expect(model.simulation!.alpha, 1);
    await tester.pump(const Duration(milliseconds: 17));
    expect(model.simulation!.alpha, lessThan(1));
    await _unmount(tester);
  });

  testWidgets('a drag pins a node and the release frees it', (tester) async {
    await _phone(tester);
    final model = ForceDemoController();
    addTearDown(model.dispose);
    await tester.pumpWidget(_page(model));
    for (var i = 0; i < 120; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    final canvas = find.byKey(const ValueKey('force.canvas'));
    final rect = tester.getRect(canvas);
    final node = model.nodes.first;
    final start = rect.topLeft + ForceDemoController.toCanvas(node, rect.size);
    final gesture = await tester.startGesture(start);
    await gesture.moveBy(const Offset(40, 0));
    await tester.pump(const Duration(milliseconds: 16));
    expect(model.pinned, hasLength(1));
    final pinned = model.pinned.single;
    expect(pinned.fx, isNotNull);
    expect(model.simulation!.alphaTarget, 0.3);
    await gesture.moveBy(const Offset(0, 40));
    await tester.pump(const Duration(milliseconds: 16));
    expect(pinned.x, pinned.fx);
    await gesture.up();
    await tester.pump(const Duration(milliseconds: 16));
    expect(model.pinned, isEmpty);
    expect(pinned.fx, isNull);
    expect(pinned.fy, isNull);
    expect(model.simulation!.alphaTarget, 0);
    await _unmount(tester);
  });

  testWidgets('a hidden tab stops the simulation and restores the clock', (
    tester,
  ) async {
    await _phone(tester);
    final model = ForceDemoController();
    addTearDown(model.dispose);
    final before = _installedClock();
    await tester.pumpWidget(_page(model));
    await tester.pump(const Duration(milliseconds: 17));
    expect(tester.binding.transientCallbackCount, greaterThan(0));
    await tester.pumpWidget(_page(model, enabled: false));
    await tester.pump(const Duration(seconds: 10));
    expect(tester.binding.transientCallbackCount, 0);
    final ticks = model.ticks;
    await tester.pump(const Duration(seconds: 1));
    expect(model.ticks, ticks);
    expect(_installedClock(), same(before));
    await tester.pumpWidget(_page(model));
    await tester.pump(const Duration(milliseconds: 17));
    await tester.pump(const Duration(milliseconds: 17));
    expect(model.ticks, greaterThan(ticks));
    await _unmount(tester);
    expect(_installedClock(), same(before));
  });

  testWidgets('the timer tab keeps its clock after the force tab', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1200, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    // The tab opens by its label: its index depends on the tabs before it.
    await tester.pumpWidget(const D3DemoApp());
    await tester.ensureVisible(find.text('Force'));
    await tester.tap(find.text('Force'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 17));
    await tester.ensureVisible(find.text('Timer'));
    await tester.tap(find.text('Timer'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    // The timer tab runs on its own Flutter clock: the force tab did not put
    // back the clock that was under its own (the clock of the force tab has
    // the epoch 1e12).
    expect(tester.binding.transientCallbackCount, greaterThan(0));
    expect(timer.now(), lessThan(1e11));
    expect(_installedClock(), isA<timer.FlutterTimerClock>());
    await _unmount(tester);
  });
}
