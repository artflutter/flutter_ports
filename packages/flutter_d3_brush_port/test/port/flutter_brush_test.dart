// Original code, not ported from d3-brush: native Flutter input and lifecycle.
// Keep input steps separate so assertions and traces remain easy to compare.
// ignore_for_file: cascade_invocations

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_d3_brush_port/flutter_d3_brush_port.dart';
import 'package:flutter_d3_ease_port/d3_ease.dart';
import 'package:flutter_d3_timer_port/d3_timer.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_clock.dart';

void main() {
  testWidgets('removing an active view preserves external readout listeners', (
    tester,
  ) async {
    final controller = D3BrushController(
      behavior: brush()..extent = const BrushExtent(0, 0, 100, 100),
    );
    final shown = ValueNotifier(true);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Column(
          children: [
            ValueListenableBuilder<bool>(
              valueListenable: shown,
              builder: (_, visible, _) => visible
                  ? SizedBox(
                      width: 100,
                      height: 100,
                      child: D3BrushView(
                        controller: controller,
                        child: const SizedBox.expand(),
                      ),
                    )
                  : const SizedBox(),
            ),
            ValueListenableBuilder<BrushSelection?>(
              valueListenable: controller,
              builder: (_, value, _) =>
                  Text(value == null ? 'empty' : 'selected'),
            ),
          ],
        ),
      ),
    );
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(D3BrushView)),
    );
    await gesture.moveBy(const Offset(20, 20));
    await tester.pump();
    shown.value = false;
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(controller.behavior.isActive, isFalse);
    await gesture.up();
    await tester.pumpWidget(const SizedBox());
    controller.dispose();
    shown.dispose();
  });
  testWidgets('active brush modifiers do not reach parent shortcuts', (
    tester,
  ) async {
    final controller = D3BrushController(
      behavior: brush()..extent = const BrushExtent(0, 0, 100, 100),
    );
    var parentKeys = 0;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Focus(
          onKeyEvent: (_, _) {
            parentKeys++;
            return KeyEventResult.ignored;
          },
          child: Center(
            child: SizedBox(
              width: 100,
              height: 100,
              child: D3BrushView(
                controller: controller,
                child: const SizedBox.expand(),
              ),
            ),
          ),
        ),
      ),
    );
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(D3BrushView)),
    );
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.sendKeyEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.altLeft);
    expect(parentKeys, 0);
    await gesture.up();
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    expect(parentKeys, 2);
    await tester.pumpWidget(const SizedBox());
    controller.dispose();
  });
  for (final kind in [PointerDeviceKind.mouse, PointerDeviceKind.touch]) {
    testWidgets('$kind creates, moves, resizes and cancels', (tester) async {
      final controller = D3BrushController(
        behavior: brush()..extent = const BrushExtent(0, 0, 100, 100),
      );
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: SizedBox(
              width: 100,
              height: 100,
              child: D3BrushView(
                controller: controller,
                child: const SizedBox.expand(),
              ),
            ),
          ),
        ),
      );
      final origin = tester.getTopLeft(find.byType(D3BrushView));
      final gesture = await tester.startGesture(
        origin + const Offset(20, 20),
        kind: kind,
      );
      await gesture.moveTo(origin + const Offset(80, 80));
      await gesture.up();
      await tester.pump();
      expect((controller.value! as BrushSelection2D).x1, 80);
      final drag = await tester.startGesture(
        origin + const Offset(50, 50),
        kind: kind,
      );
      await drag.moveTo(origin + const Offset(60, 60));
      await drag.up();
      expect(controller.behavior.x0, 30);
      final resize = await tester.startGesture(
        origin + const Offset(90, 90),
        kind: kind,
      );
      await resize.moveTo(origin + const Offset(95, 95));
      await resize.cancel();
      await tester.pump();
      expect(controller.behavior.x1, 95);
      expect(controller.behavior.isActive, isFalse);
      await tester.pumpWidget(const SizedBox());
      controller.dispose();
    });
  }

  testWidgets('keyboard nudge and escape clear', (tester) async {
    final controller = D3BrushController(
      behavior: brushX()..extent = const BrushExtent(0, 0, 100, 100),
    );
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: SizedBox(
            width: 100,
            height: 100,
            child: D3BrushView(
              controller: controller,
              child: const SizedBox.expand(),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(D3BrushView));
    await tester.pump();
    controller.move(const BrushSelection1D(20, 80));
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    expect((controller.value! as BrushSelection1D).v0, 21);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    expect(controller.value, isNull);
    await tester.pumpWidget(const SizedBox());
    controller.dispose();
  });

  testWidgets('key-driven events carry the key input as sourceEvent', (
    tester,
  ) async {
    final controller = D3BrushController(
      behavior: brush()..extent = const BrushExtent(0, 0, 100, 100),
    );
    final events = <BrushEvent>[];
    controller.behavior.on('brush.test end.test', events.add);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: SizedBox(
            width: 100,
            height: 100,
            child: D3BrushView(
              controller: controller,
              child: const SizedBox.expand(),
            ),
          ),
        ),
      ),
    );
    controller.move(const BrushSelection2D(20, 20, 80, 80));
    final origin = tester.getTopLeft(find.byType(D3BrushView));
    final gesture = await tester.startGesture(origin + const Offset(80, 50));
    await gesture.moveTo(origin + const Offset(90, 50));
    await tester.sendKeyDownEvent(LogicalKeyboardKey.space);
    await gesture.moveTo(origin + const Offset(95, 50));
    // A pointer input reports the Space key.
    expect(events.last.gestureMode, BrushGestureMode.space);
    expect(events.last.sourceEvent?.space, isTrue);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.space);
    await gesture.moveTo(origin + const Offset(150, 50));
    expect(controller.behavior.x1, 100);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
    // Alt while the e edge is clamped moves the w edge: the event comes from
    // the key input, as from the keydown event upstream.
    expect(events.last.gestureMode, BrushGestureMode.center);
    final s = events.last.selection! as BrushSelection2D;
    expect([s.x0, s.y0, s.x1, s.y1], [0, 20, 100, 80]);
    expect(events.last.sourceEvent?.alt, isTrue);
    expect(events.last.sourceEvent?.x, 0);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
    await gesture.up();
    events.clear();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    expect(events.map((e) => e.sourceEvent), everyElement(isNotNull));
    events.clear();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    expect(controller.value, isNull);
    expect(events.map((e) => e.sourceEvent), everyElement(isNotNull));
    await tester.pumpWidget(const SizedBox());
    controller.dispose();
  });

  testWidgets('animated move and interruption settle', (tester) async {
    final clock = FakeClock();
    final previous = setTimerClock(clock);
    addTearDown(() => setTimerClock(previous));
    final controller = D3BrushController(
      behavior: brush()..extent = const BrushExtent(0, 0, 100, 100),
    );
    controller.move(const BrushSelection2D(10, 10, 30, 30));
    controller.move(const BrushSelection2D(30, 30, 80, 80), duration: 100);
    clock.advance(51);
    expect(controller.behavior.x0, closeTo(10 + 20 * easeCubic(0.51), 1e-12));
    controller.behavior.interrupt();
    controller.clear();
    expect(controller.value, isNull);
    controller.dispose();
  });
}
