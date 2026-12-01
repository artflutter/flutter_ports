// Original code, not ported from D3: tests of the d3-transition studio.

import 'package:d3_demo/pages/transition_page.dart';
import 'package:flutter_d3_timer_port/d3_timer.dart';
import 'package:flutter_d3_transition_port/d3_transition.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The time of the fake clock of the widget test, from 0 ms.
final class _TestTime(final WidgetTester tester) implements TimerClock {
  final AsyncTimerClock _async = AsyncTimerClock();
  late final double _start = _millis;

  double get _millis =>
      tester.binding.clock.now().microsecondsSinceEpoch / 1000;

  @override
  double now() => _millis - _start;

  @override
  TimerHandle requestFrame(void Function() callback) =>
      _async.requestFrame(callback);

  @override
  TimerHandle schedule(double delay, void Function() callback) =>
      _async.schedule(delay, callback);

  @override
  TimerHandle repeat(double delay, void Function() callback) =>
      _async.repeat(delay, callback);
}

Future<TransitionDemoController> _pumpPage(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(const Size(1200, 1100));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final model = TransitionDemoController();
  addTearDown(model.dispose);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: TransitionDemoPage(
          controller: model,
          timeSource: _TestTime(tester),
        ),
      ),
    ),
  );
  return model;
}

/// Pumps frames of 16 ms for [ms] milliseconds.
Future<void> _frames(WidgetTester tester, int ms) async {
  for (var t = 0; t < ms; t += 16) {
    await tester.pump(const Duration(milliseconds: 16));
  }
}

String _lifecycle(WidgetTester tester) => tester
    .widget<Text>(find.byKey(const ValueKey('transition.lifecycle')))
    .data!;

void main() {
  testWidgets('Morph Layout runs a staggered transition of each mark with no '
      'build of the controls', (tester) async {
    final model = await _pumpPage(tester);
    expect(find.text('Transition · a choreography studio'), findsOneWidget);
    final n = model.count.value;
    final x0 = model.x[3];
    final controls = debugTransitionControlsBuilds;
    final paints = debugTransitionScenePaints;

    await tester.tap(find.byKey(const ValueKey('transition.morph')));
    await tester.pump();
    expect(model.layout, TransitionLayout.grid);
    await _frames(tester, 300);
    expect(model.x[3], isNot(x0));
    expect(debugTransitionControlsBuilds, controls);
    expect(debugTransitionScenePaints - paints, greaterThan(10));

    // The geometry and the color channels end on each mark.
    await _frames(tester, 3000);
    expect(model.frame.live, 0);
    expect(model.starts, 2 * n);
    expect(model.ends, 2 * n);
    expect(
      _lifecycle(tester),
      'start ${2 * n} · end ${2 * n} · '
      'interrupt 0 · cancel 0 · running 0',
    );
    expect(debugTransitionControlsBuilds, controls);
  });

  testWidgets('Interrupt Mid-Flight stops each channel of each mark', (
    tester,
  ) async {
    final model = await _pumpPage(tester);
    final n = model.count.value;
    await tester.tap(find.byKey(const ValueKey('transition.morph')));
    await tester.pump();
    await _frames(tester, 200);
    final x = List.of(model.x);
    await tester.tap(find.byKey(const ValueKey('transition.interrupt')));
    await tester.pump();
    expect(model.interrupts + model.cancels, 2 * n);
    expect(model.interrupts, greaterThan(0));
    expect(model.cancels, greaterThan(0));
    for (final mark in model.marks) {
      expect(transitionsOf(mark), isNull);
    }
    await _frames(tester, 200);
    expect(model.x, x);
    expect(_lifecycle(tester), contains('interrupt ${model.interrupts}'));
  });

  testWidgets('Chain Sequence runs three chained transitions to their end', (
    tester,
  ) async {
    final model = await _pumpPage(tester);
    final n = model.count.value;
    await tester.tap(find.byKey(const ValueKey('transition.chain')));
    await tester.pump();
    await _frames(tester, 6000);
    expect(model.ends, 3 * n);
    expect(model.interrupts + model.cancels, 0);
    expect(model.frame.live, 0);
  });

  testWidgets('Shuffle, the count and the shape repaint the scene', (
    tester,
  ) async {
    final model = await _pumpPage(tester);
    await tester.tap(find.byKey(const ValueKey('transition.shuffle')));
    await tester.pump();
    await _frames(tester, 3000);
    await tester.tap(find.text('64'));
    await tester.pump();
    expect(model.count.value, 64);
    await _frames(tester, 3000);
    expect(model.r[63], greaterThan(0));
    final paints = debugTransitionScenePaints;
    await tester.tap(find.text('Circles'));
    await tester.pump();
    expect(model.shape.value, TransitionShape.circles);
    expect(debugTransitionScenePaints, greaterThan(paints));
  });

  testWidgets('the page interrupts its transitions when it goes', (
    tester,
  ) async {
    final model = await _pumpPage(tester);
    await tester.tap(find.byKey(const ValueKey('transition.morph')));
    await tester.pump();
    await _frames(tester, 100);
    await tester.pumpWidget(const SizedBox());
    for (final mark in model.marks) {
      expect(transitionsOf(mark), isNull);
    }
    expect(model.frame.live, 0);
  });
}
