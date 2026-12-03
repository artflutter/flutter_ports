// Original code, not ported from d3-brush: native Flutter input and lifecycle.
// Keep input steps separate so assertions and traces remain easy to compare.
// ignore_for_file: cascade_invocations

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_d3_brush_port/flutter_d3_brush_port.dart';
import 'package:flutter_d3_ease_port/d3_ease.dart';
import 'package:flutter_d3_timer_port/d3_timer.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_clock.dart';

/// A 300 x 300 view at the top of a vertical list that can scroll by 2000.
Widget _inList(D3BrushController controller, {GestureTapCallback? secondary}) {
  final Widget view = SizedBox(
    height: 300,
    child: D3BrushView(controller: controller, child: const SizedBox.expand()),
  );
  return Directionality(
    textDirection: TextDirection.ltr,
    child: ListView(
      children: [
        if (secondary == null)
          view
        else
          GestureDetector(onSecondaryTap: secondary, child: view),
        const SizedBox(height: 2000),
      ],
    ),
  );
}

double _scrolled(WidgetTester tester) =>
    tester.state<ScrollableState>(find.byType(Scrollable)).position.pixels;

/// A 100 x 100 view over a 100 x 100 extent.
Widget _square(D3BrushController controller, {Key? key}) => SizedBox(
  key: key,
  width: 100,
  height: 100,
  child: D3BrushView(controller: controller, child: const SizedBox.expand()),
);

D3BrushController _controller() => D3BrushController(
  behavior: brush()..extent = const BrushExtent(0, 0, 100, 100),
);

/// Records the key downs that reach a parent of [child].
Widget _keysOf(List<LogicalKeyboardKey> keys, Widget child) => Directionality(
  textDirection: TextDirection.ltr,
  child: Focus(
    onKeyEvent: (_, event) {
      if (event is KeyDownEvent) keys.add(event.logicalKey);
      return KeyEventResult.ignored;
    },
    child: child,
  ),
);

/// A view of [width] x [height] with [child] in a centered box.
Widget _sized(
  D3BrushController controller,
  double width,
  double height, {
  Widget child = const SizedBox.expand(),
}) => Directionality(
  textDirection: TextDirection.ltr,
  child: Center(
    child: SizedBox(
      width: width,
      height: height,
      child: D3BrushView(controller: controller, child: child),
    ),
  ),
);

/// The cursor that the mouse of the test shows.
MouseCursor? _activeCursor() =>
    RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1);

/// The cursor after [mouse] moves to [point] of the view and a frame.
Future<MouseCursor?> _cursorAt(
  WidgetTester tester,
  TestGesture mouse,
  Offset point,
) async {
  await mouse.moveTo(tester.getTopLeft(find.byType(D3BrushView)) + point);
  await tester.pump();
  return _activeCursor();
}

/// Counts its paints.
final class _CountingPainter() extends CustomPainter {
  int paints = 0;

  @override
  void paint(Canvas canvas, Size size) => paints++;

  @override
  bool shouldRepaint(_CountingPainter oldDelegate) => false;
}

/// The cursor region of the view.
MouseRegion _cursorRegion(WidgetTester tester) => tester.widget(
  find.descendant(
    of: find.byType(D3BrushView),
    matching: find.byType(MouseRegion),
  ),
);

void main() {
  group('cursors', () {
    // brush.js:46-57 by the region under the mouse, at the points of the
    // reference traces (tool/reference/generate_reference.mjs).
    testWidgets('each region shows the cursor of upstream', (tester) async {
      final controller = _controller()
        ..move(const BrushSelection2D(20, 20, 80, 80));
      await tester.pumpWidget(_sized(controller, 100, 100));
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(
        location:
            tester.getTopLeft(find.byType(D3BrushView)) + const Offset(5, 5),
      );
      await tester.pump();
      expect(_activeCursor(), SystemMouseCursors.precise, reason: 'at rest');
      const expected = {
        'overlay': (Offset(5, 95), SystemMouseCursors.precise),
        'selection': (Offset(50, 50), SystemMouseCursors.move),
        'n': (Offset(50, 20), SystemMouseCursors.resizeUpDown),
        's': (Offset(50, 80), SystemMouseCursors.resizeUpDown),
        'e': (Offset(80, 50), SystemMouseCursors.resizeLeftRight),
        'w': (Offset(20, 50), SystemMouseCursors.resizeLeftRight),
        'nw': (Offset(20, 20), SystemMouseCursors.resizeUpLeftDownRight),
        'se': (Offset(80, 80), SystemMouseCursors.resizeUpLeftDownRight),
        'ne': (Offset(80, 20), SystemMouseCursors.resizeUpRightDownLeft),
        'sw': (Offset(20, 80), SystemMouseCursors.resizeUpRightDownLeft),
      };
      for (final MapEntry(key: name, value: (point, cursor))
          in expected.entries) {
        expect(await _cursorAt(tester, mouse, point), cursor, reason: name);
      }
      await mouse.removePointer();
      await tester.pumpWidget(const SizedBox());
      controller.dispose();
    });

    testWidgets('an x brush has two handles; outside the extent the child '
        'cursor shows', (tester) async {
      final controller = D3BrushController(
        behavior: brushX()..extent = const BrushExtent(0, 0, 100, 100),
      )..move(const BrushSelection1D(20, 80));
      await tester.pumpWidget(
        _sized(
          controller,
          200,
          100,
          child: const MouseRegion(
            cursor: SystemMouseCursors.text,
            child: SizedBox.expand(),
          ),
        ),
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      expect(
        await _cursorAt(tester, mouse, const Offset(80, 20)),
        SystemMouseCursors.resizeLeftRight,
      );
      expect(
        await _cursorAt(tester, mouse, const Offset(50, 3)),
        SystemMouseCursors.move,
      );
      expect(
        await _cursorAt(tester, mouse, const Offset(150, 50)),
        SystemMouseCursors.text,
        reason: 'outside the overlay rect, the content under it',
      );
      expect(
        await _cursorAt(tester, mouse, const Offset(95, 50)),
        SystemMouseCursors.precise,
        reason: 'the brush is over the content',
      );
      await mouse.removePointer();
      await tester.pumpWidget(const SizedBox());
      controller.dispose();
    });

    // The overlay cursor of each gesture, from the pinned d3-brush in
    // Node.js (.handover probe upstream_cursors.mjs): it follows flips
    // (brush.js:469, 476) and Space (530, 569), and at the end the region
    // under the mouse shows its own cursor again.
    testWidgets('a gesture shows its handle, with flips and Space', (
      tester,
    ) async {
      final controller = _controller();
      await tester.pumpWidget(_sized(controller, 100, 100));
      final origin = tester.getTopLeft(find.byType(D3BrushView));
      Future<List<MouseCursor?>> gesture(
        Offset down,
        List<Object> steps, {
        bool meta = false,
      }) async {
        controller.move(const BrushSelection2D(20, 20, 80, 80));
        if (meta) await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
        final mouse = await tester.startGesture(
          origin + down,
          kind: PointerDeviceKind.mouse,
        );
        await tester.pump();
        final seen = [_activeCursor()];
        for (final step in steps) {
          if (step is Offset) {
            await mouse.moveTo(origin + step);
          } else if (step == 'space down') {
            await tester.sendKeyDownEvent(LogicalKeyboardKey.space);
          } else {
            await tester.sendKeyUpEvent(LogicalKeyboardKey.space);
          }
          await tester.pump();
          seen.add(_activeCursor());
        }
        await mouse.up();
        if (meta) await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
        await tester.pump();
        seen.add(_activeCursor());
        await mouse.removePointer();
        return seen;
      }

      const ns = SystemMouseCursors.resizeUpDown;
      const ew = SystemMouseCursors.resizeLeftRight;
      const nwse = SystemMouseCursors.resizeUpLeftDownRight;
      const nesw = SystemMouseCursors.resizeUpRightDownLeft;
      const move = SystemMouseCursors.move;
      const crosshair = SystemMouseCursors.precise;
      expect(
        await gesture(const Offset(80, 80), const [
          Offset(10, 80),
          Offset(10, 10),
        ]),
        // Then the nw corner of [[10, 10], [20, 20]] is under the mouse.
        [nwse, nesw, nwse, nwse],
        reason: 'se flips x then y',
      );
      expect(
        await gesture(const Offset(50, 20), const [Offset(50, 95)]),
        // Then the s edge of [[20, 80], [80, 95]] is under the mouse.
        [ns, ns, ns],
        reason: 'n flips to s',
      );
      expect(
        await gesture(const Offset(80, 50), const [
          Offset(85, 50),
          'space down',
          'space up',
        ]),
        [ew, ew, move, ew, ew],
        reason: 'Space shows move, then the handle again',
      );
      expect(
        await gesture(const Offset(50, 50), const [
          Offset(60, 60),
          'space down',
          'space up',
        ]),
        [move, move, move, move, move],
        reason: 'a selection drag stays move',
      );
      expect(
        await gesture(const Offset(80, 50), const [Offset(90, 50)], meta: true),
        // Meta makes a new selection from the overlay; its zero height
        // clears it at the end.
        [crosshair, crosshair, crosshair],
        reason: 'Meta starts from the overlay',
      );
      await tester.pumpWidget(const SizedBox());
      controller.dispose();
    });

    testWidgets('during a gesture, a handle past the extent has no cursor', (
      tester,
    ) async {
      // brush.js:390-391: during a gesture only the overlay of the extent
      // takes the pointer, so the outer half of a handle shows the content.
      final controller = _controller()
        ..move(const BrushSelection2D(20, 20, 100, 80));
      await tester.pumpWidget(
        _sized(
          controller,
          200,
          100,
          child: const MouseRegion(
            cursor: SystemMouseCursors.text,
            child: SizedBox.expand(),
          ),
        ),
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      expect(
        await _cursorAt(tester, mouse, const Offset(102, 50)),
        SystemMouseCursors.resizeLeftRight,
        reason: 'at rest, the handle rect has its cursor',
      );
      await mouse.down(
        tester.getTopLeft(find.byType(D3BrushView)) + const Offset(102, 50),
      );
      expect(controller.behavior.activeHandle, BrushHandle.e);
      expect(
        await _cursorAt(tester, mouse, const Offset(98, 50)),
        SystemMouseCursors.resizeLeftRight,
      );
      expect(
        await _cursorAt(tester, mouse, const Offset(102, 50)),
        SystemMouseCursors.text,
      );
      await mouse.up();
      await tester.pump();
      expect(_activeCursor(), SystemMouseCursors.resizeLeftRight);
      await mouse.removePointer();
      await tester.pumpWidget(const SizedBox());
      controller.dispose();
    });

    testWidgets('a selection that moves under a mouse at rest updates it', (
      tester,
    ) async {
      final controller = _controller();
      await tester.pumpWidget(_sized(controller, 100, 100));
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      expect(
        await _cursorAt(tester, mouse, const Offset(50, 50)),
        SystemMouseCursors.precise,
      );
      controller.move(const BrushSelection2D(20, 20, 80, 80));
      await tester.pump();
      expect(_activeCursor(), SystemMouseCursors.move);
      controller.clear();
      await tester.pump();
      expect(_activeCursor(), SystemMouseCursors.precise);
      await mouse.removePointer();
      await tester.pumpWidget(const SizedBox());
      controller.dispose();
    });

    testWidgets('moves inside one region rebuild nothing', (tester) async {
      final controller = _controller()
        ..move(const BrushSelection2D(20, 20, 80, 80));
      var builds = 0;
      final content = _CountingPainter();
      await tester.pumpWidget(
        _sized(
          controller,
          100,
          100,
          child: Builder(
            builder: (context) {
              builds++;
              return CustomPaint(painter: content, size: Size.infinite);
            },
          ),
        ),
      );
      final paints = content.paints;
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      await _cursorAt(tester, mouse, const Offset(40, 40));
      final region = _cursorRegion(tester);
      for (var i = 0; i < 20; i++) {
        expect(
          await _cursorAt(tester, mouse, Offset(41.0 + i, 42)),
          SystemMouseCursors.move,
        );
      }
      expect(_cursorRegion(tester), same(region), reason: 'no rebuild');
      await _cursorAt(tester, mouse, const Offset(80, 50));
      expect(_activeCursor(), SystemMouseCursors.resizeLeftRight);
      expect(_cursorRegion(tester), isNot(same(region)));
      expect(builds, 1, reason: 'a new cursor rebuilds no content');
      expect(content.paints, paints, reason: 'and repaints no content');
      await mouse.removePointer();
      await tester.pumpWidget(const SizedBox());
      controller.dispose();
    });
  });

  group('extent from the view size', () {
    testWidgets('with no extent, the view size and its resizes', (
      tester,
    ) async {
      final controller = D3BrushController();
      await tester.pumpWidget(_sized(controller, 300, 100));
      expect(controller.behavior.extent, const BrushExtent(0, 0, 300, 100));
      final drag = await tester.startGesture(
        tester.getTopLeft(find.byType(D3BrushView)) + const Offset(50, 20),
        kind: PointerDeviceKind.mouse,
      );
      await drag.moveTo(
        tester.getTopLeft(find.byType(D3BrushView)) + const Offset(290, 90),
      );
      await drag.up();
      expect(controller.value, const BrushSelection2D(50, 20, 290, 90));
      await tester.pumpWidget(_sized(controller, 200, 150));
      expect(controller.behavior.extent, const BrushExtent(0, 0, 200, 150));
      expect(
        controller.value,
        const BrushSelection2D(50, 20, 290, 90),
        reason: 'a new size moves no 2D selection',
      );
      await tester.pumpWidget(const SizedBox());
      controller.dispose();
    });

    testWidgets('an extent that the app sets stays', (tester) async {
      final given = D3BrushController(
        behavior: BrushBehavior(extent: const BrushExtent(0, 0, 50, 50)),
      );
      await tester.pumpWidget(_sized(given, 300, 100));
      expect(given.behavior.extent, const BrushExtent(0, 0, 50, 50));
      final set = D3BrushController();
      await tester.pumpWidget(_sized(set, 300, 100));
      set.behavior.extent = const BrushExtent(10, 10, 60, 60);
      await tester.pumpWidget(_sized(set, 200, 200));
      expect(set.behavior.extent, const BrushExtent(10, 10, 60, 60));
      await tester.pumpWidget(const SizedBox());
      given.dispose();
      set.dispose();
    });

    testWidgets('an x brush moved before layout spans the view height', (
      tester,
    ) async {
      final controller = D3BrushController(behavior: brushX())
        ..move(const BrushSelection1D(20, 80));
      var notified = 0;
      controller.addListener(() => notified++);
      await tester.pumpWidget(_sized(controller, 100, 60));
      final b = controller.behavior;
      expect([b.x0, b.y0, b.x1, b.y1], [20, 0, 80, 60]);
      await tester.pumpWidget(_sized(controller, 100, 90));
      expect([b.x0, b.y0, b.x1, b.y1], [20, 0, 80, 90]);
      expect(controller.value, const BrushSelection1D(20, 80));
      expect(notified, 0, reason: 'a new size emits no event');
      await tester.pumpWidget(const SizedBox());
      controller.dispose();
    });

    testWidgets('a new controller gets the size at once', (tester) async {
      final first = D3BrushController();
      final second = D3BrushController();
      await tester.pumpWidget(_sized(first, 120, 80));
      await tester.pumpWidget(_sized(second, 120, 80));
      expect(second.behavior.extent, const BrushExtent(0, 0, 120, 80));
      await tester.pumpWidget(const SizedBox());
      first.dispose();
      second.dispose();
    });
  });

  group('gesture arena', () {
    testWidgets('a touch outside the extent scrolls the parent list', (
      tester,
    ) async {
      final controller = D3BrushController(
        behavior: brush()..extent = const BrushExtent(0, 0, 300, 100),
      );
      await tester.pumpWidget(_inList(controller));
      final origin = tester.getTopLeft(find.byType(D3BrushView));
      await tester.dragFrom(
        origin + const Offset(150, 250),
        const Offset(0, -200),
      );
      await tester.pumpAndSettle();
      expect(_scrolled(tester), 200);
      expect(controller.value, isNull);
      await tester.pumpWidget(const SizedBox());
      controller.dispose();
    });

    testWidgets('an accepted touch brushes and does not scroll', (
      tester,
    ) async {
      final controller = D3BrushController(
        behavior: brush()..extent = const BrushExtent(0, 0, 300, 300),
      );
      await tester.pumpWidget(_inList(controller));
      final origin = tester.getTopLeft(find.byType(D3BrushView));
      await tester.dragFrom(
        origin + const Offset(150, 250),
        const Offset(-100, -200),
      );
      await tester.pumpAndSettle();
      expect(_scrolled(tester), 0);
      final selection = controller.value! as BrushSelection2D;
      expect(
        [selection.x0, selection.y0, selection.x1, selection.y1],
        [50, 50, 150, 250],
      );
      await tester.pumpWidget(const SizedBox());
      controller.dispose();
    });

    testWidgets('a touch that the filter rejects scrolls the parent list', (
      tester,
    ) async {
      final controller = D3BrushController(
        behavior: brush()
          ..extent = const BrushExtent(0, 0, 300, 300)
          ..filter = (_) => false,
      );
      await tester.pumpWidget(_inList(controller));
      final origin = tester.getTopLeft(find.byType(D3BrushView));
      await tester.dragFrom(
        origin + const Offset(150, 250),
        const Offset(0, -200),
      );
      await tester.pumpAndSettle();
      expect(_scrolled(tester), 200);
      expect(controller.value, isNull);
      await tester.pumpWidget(const SizedBox());
      controller.dispose();
    });

    testWidgets('touchable false leaves touch to the list, mouse brushes', (
      tester,
    ) async {
      final kinds = <BrushPointerKind>[];
      final controller = D3BrushController(
        behavior: brush()
          ..extent = const BrushExtent(0, 0, 300, 300)
          ..touchable = false
          ..filter = (event) {
            kinds.add(event.kind);
            return true;
          },
      );
      await tester.pumpWidget(_inList(controller));
      final origin = tester.getTopLeft(find.byType(D3BrushView));
      await tester.dragFrom(
        origin + const Offset(150, 250),
        const Offset(0, -200),
      );
      await tester.pumpAndSettle();
      expect(_scrolled(tester), 200);
      expect(controller.value, isNull);
      await tester.drag(find.byType(Scrollable), const Offset(0, 200));
      await tester.pumpAndSettle();
      expect(_scrolled(tester), 0);
      for (final kind in [
        PointerDeviceKind.mouse,
        PointerDeviceKind.stylus,
        PointerDeviceKind.invertedStylus,
      ]) {
        controller.clear();
        final gesture = await tester.startGesture(
          origin + const Offset(20, 20),
          kind: kind,
        );
        await gesture.moveTo(origin + const Offset(80, 90));
        await gesture.up();
      }
      await tester.pump();
      expect(_scrolled(tester), 0);
      expect(kinds, [
        BrushPointerKind.mouse,
        BrushPointerKind.stylus,
        BrushPointerKind.invertedStylus,
      ]);
      expect((controller.value! as BrushSelection2D).y1, 90);
      await tester.pumpWidget(const SizedBox());
      controller.dispose();
    });

    testWidgets('a rejected right click reaches a parent secondary tap', (
      tester,
    ) async {
      final buttons = <int>[];
      var secondaryTaps = 0;
      final controller = D3BrushController(
        behavior: brush()..extent = const BrushExtent(0, 0, 300, 300),
      );
      final defaultFilter = controller.behavior.filter;
      controller.behavior.filter = (event) {
        buttons.add(event.button);
        return defaultFilter(event);
      };
      await tester.pumpWidget(
        _inList(controller, secondary: () => secondaryTaps++),
      );
      final origin = tester.getTopLeft(find.byType(D3BrushView));
      for (final button in [
        kPrimaryMouseButton,
        kMiddleMouseButton,
        kSecondaryMouseButton,
        kBackMouseButton,
        kForwardMouseButton,
      ]) {
        final gesture = await tester.startGesture(
          origin + const Offset(150, 150),
          kind: PointerDeviceKind.mouse,
          buttons: button,
        );
        await gesture.up();
        await tester.pump();
      }
      expect(buttons, [0, 1, 2, 3, 4], reason: 'upstream event.button');
      expect(secondaryTaps, 1);
      await tester.pumpWidget(const SizedBox());
      controller.dispose();
    });
  });

  testWidgets('source input of a gesture: kind, button and live modifiers', (
    tester,
  ) async {
    final events = <BrushEvent>[];
    final controller = D3BrushController(
      behavior: brush()
        ..extent = const BrushExtent(0, 0, 100, 100)
        ..filter = (_) => true,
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
    controller.behavior.on('start.test brush.test end.test', events.add);
    final gesture = await tester.startGesture(
      origin + const Offset(10, 10),
      kind: PointerDeviceKind.mouse,
      buttons: kSecondaryMouseButton,
    );
    await gesture.moveTo(origin + const Offset(20, 30));
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await gesture.moveTo(origin + const Offset(50, 40));
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await gesture.moveTo(origin + const Offset(60, 70));
    await gesture.up();
    final inputs = [for (final event in events) event.sourceEvent!];
    expect(
      [for (final event in events) event.type],
      [
        BrushEventType.start,
        BrushEventType.brush,
        BrushEventType.brush,
        BrushEventType.brush,
        BrushEventType.end,
      ],
    );
    expect([for (final input in inputs) input.button], [2, 0, 0, 0, 2]);
    expect(
      [for (final input in inputs) input.ctrl],
      [false, false, true, false, false],
    );
    expect(inputs.every((input) => input.kind == BrushPointerKind.mouse), true);
    expect([inputs[3].x, inputs[3].y], [60, 70]);
    await tester.pumpWidget(const SizedBox());
    controller.dispose();
  });

  testWidgets('the controller repaints with no event listener', (tester) async {
    final controller = D3BrushController(
      behavior: brush()..extent = const BrushExtent(0, 0, 100, 100),
    );
    var notified = 0;
    controller.addListener(() => notified++);
    expect(controller.behavior.hasListeners, isFalse);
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
    final gesture = await tester.startGesture(origin + const Offset(10, 10));
    await gesture.moveTo(origin + const Offset(40, 40));
    await gesture.moveTo(origin + const Offset(60, 60));
    await gesture.up();
    expect(notified, 4, reason: 'start, two brush events and end');
    expect(controller.behavior.hasListeners, isFalse);
    await tester.pumpWidget(const SizedBox());
    controller.dispose();
  });

  test('change listeners run at each event and can leave during a call', () {
    final behavior = brush()..extent = const BrushExtent(0, 0, 100, 100);
    final calls = <String>[];
    void second() => calls.add('second');
    void first() {
      calls.add('first');
      behavior.removeChangeListener(second);
    }

    behavior
      ..addChangeListener(first)
      ..addChangeListener(second)
      ..move(const BrushSelection2D(10, 10, 20, 20));
    expect(calls, ['first', 'second', 'first', 'first']);
    calls.clear();
    behavior.removeChangeListener(first);
    behavior.clear();
    expect(calls, isEmpty);
    expect(behavior.hasListeners, isFalse);
  });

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

  group('views that share a controller', () {
    testWidgets('removing an idle view keeps the gesture of another view', (
      tester,
    ) async {
      final controller = _controller();
      final ends = <BrushEvent>[];
      controller.behavior.on('end.test', ends.add);
      final showSecond = ValueNotifier(true);
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: ValueListenableBuilder<bool>(
            valueListenable: showSecond,
            builder: (_, show, _) => Row(
              children: [
                _square(controller, key: const ValueKey('a')),
                if (show) _square(controller, key: const ValueKey('b')),
              ],
            ),
          ),
        ),
      );
      final origin = tester.getTopLeft(find.byKey(const ValueKey('a')));
      final gesture = await tester.startGesture(origin + const Offset(10, 10));
      await gesture.moveTo(origin + const Offset(40, 40));
      showSecond.value = false;
      await tester.pump();
      expect(controller.behavior.isActive, isTrue);
      expect(ends, isEmpty);
      await gesture.moveTo(origin + const Offset(80, 80));
      expect(controller.behavior.x1, 80);
      await gesture.up();
      expect(ends, hasLength(1));
      await tester.pumpWidget(const SizedBox());
      controller.dispose();
      showSecond.dispose();
    });

    testWidgets('a new controller on an idle view keeps the other gesture', (
      tester,
    ) async {
      final controller = _controller();
      final other = _controller();
      final swapped = ValueNotifier(false);
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: ValueListenableBuilder<bool>(
            valueListenable: swapped,
            builder: (_, swap, _) => Row(
              children: [
                _square(controller, key: const ValueKey('a')),
                _square(swap ? other : controller, key: const ValueKey('b')),
              ],
            ),
          ),
        ),
      );
      final origin = tester.getTopLeft(find.byKey(const ValueKey('a')));
      final gesture = await tester.startGesture(origin + const Offset(10, 10));
      await gesture.moveTo(origin + const Offset(40, 40));
      swapped.value = true;
      await tester.pump();
      expect(controller.behavior.isActive, isTrue);
      await gesture.moveTo(origin + const Offset(70, 70));
      expect(controller.behavior.x1, 70);
      await gesture.up();
      await tester.pumpWidget(const SizedBox());
      controller.dispose();
      other.dispose();
      swapped.dispose();
    });

    testWidgets('a view whose gesture the app ends drives no other gesture', (
      tester,
    ) async {
      final controller = _controller();
      final ends = <BrushEvent>[];
      controller.behavior.on('end.test', ends.add);
      final showFirst = ValueNotifier(true);
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: ValueListenableBuilder<bool>(
            valueListenable: showFirst,
            builder: (_, show, _) => Row(
              children: [
                if (show) _square(controller, key: const ValueKey('a')),
                _square(controller, key: const ValueKey('b')),
              ],
            ),
          ),
        ),
      );
      final a = tester.getTopLeft(find.byKey(const ValueKey('a')));
      final b = tester.getTopLeft(find.byKey(const ValueKey('b')));
      final first = await tester.startGesture(
        a + const Offset(10, 10),
        pointer: 7,
      );
      await first.moveTo(a + const Offset(40, 40));
      controller.behavior.handlePointerCancel();
      expect(ends, hasLength(1));
      final second = await tester.startGesture(
        b + const Offset(60, 60),
        pointer: 8,
      );
      await second.moveTo(b + const Offset(70, 80));
      await first.moveTo(a + const Offset(90, 10));
      await first.up();
      showFirst.value = false;
      await tester.pump();
      expect(controller.behavior.isActive, isTrue);
      expect(ends, hasLength(1), reason: 'the first pointer ends nothing');
      final selection = controller.value! as BrushSelection2D;
      expect(
        [selection.x0, selection.y0, selection.x1, selection.y1],
        [60, 60, 70, 80],
      );
      await second.up();
      expect(ends, hasLength(2));
      await tester.pumpWidget(const SizedBox());
      controller.dispose();
      showFirst.dispose();
    });
  });

  for (final animated in [false, true]) {
    testWidgets('a gesture that the app ends frees the pointer of the view'
        '${animated ? ' during an animated move' : ''}', (tester) async {
      final clock = FakeClock();
      final previous = setTimerClock(clock);
      addTearDown(() => setTimerClock(previous));
      final controller = _controller();
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(child: _square(controller)),
        ),
      );
      final origin = tester.getTopLeft(find.byType(D3BrushView));
      final first = await tester.startGesture(
        origin + const Offset(10, 10),
        pointer: 7,
      );
      await first.moveTo(origin + const Offset(40, 40));
      if (animated) {
        // The move starts in the lifecycle of the gesture, so the cancel
        // below ends the gesture with no end event.
        controller.move(const BrushSelection2D(5, 5, 30, 30), duration: 1000);
        clock.advance(17);
      }
      controller.behavior.handlePointerCancel();
      expect(controller.behavior.isActive, isFalse);
      final second = await tester.startGesture(
        origin + const Offset(60, 60),
        pointer: 8,
      );
      expect(
        controller.behavior.isActive,
        isTrue,
        reason: 'the view takes the next pointer',
      );
      await first.moveTo(origin + const Offset(90, 10));
      await second.moveTo(origin + const Offset(70, 80));
      await first.up();
      expect(controller.behavior.isActive, isTrue);
      final selection = controller.value! as BrushSelection2D;
      expect(
        [selection.x0, selection.y0, selection.x1, selection.y1],
        [60, 60, 70, 80],
      );
      await second.up();
      expect(controller.behavior.isActive, isFalse);
      await tester.pumpWidget(const SizedBox());
      controller.dispose();
    });
  }

  group('keyModifiers of a gesture', () {
    // brush.js:403-405 adds the key listeners at the start of a gesture when
    // keyModifiers is true then: a later change does not reach the gesture.
    testWidgets('keys act when the app turns keyModifiers off', (tester) async {
      final controller = _controller()
        ..move(const BrushSelection2D(20, 20, 80, 80));
      final parentKeys = <LogicalKeyboardKey>[];
      await tester.pumpWidget(
        _keysOf(parentKeys, Center(child: _square(controller))),
      );
      final origin = tester.getTopLeft(find.byType(D3BrushView));
      final gesture = await tester.startGesture(
        origin + const Offset(80, 50),
        kind: PointerDeviceKind.mouse,
      );
      await gesture.moveTo(origin + const Offset(90, 50));
      controller.behavior.keyModifiers = false;
      await tester.sendKeyDownEvent(LogicalKeyboardKey.space);
      expect(controller.behavior.gestureMode, BrushGestureMode.space);
      await gesture.moveTo(origin + const Offset(95, 50));
      await tester.sendKeyUpEvent(LogicalKeyboardKey.space);
      await gesture.up();
      expect([controller.behavior.x0, controller.behavior.x1], [25, 95]);
      expect(parentKeys, isEmpty);
      await tester.pumpWidget(const SizedBox());
      controller.dispose();
    });

    testWidgets('keys pass on when the app turns keyModifiers on', (
      tester,
    ) async {
      final controller = _controller()
        ..move(const BrushSelection2D(20, 20, 80, 80))
        ..behavior.keyModifiers = false;
      final parentKeys = <LogicalKeyboardKey>[];
      await tester.pumpWidget(
        _keysOf(parentKeys, Center(child: _square(controller))),
      );
      final origin = tester.getTopLeft(find.byType(D3BrushView));
      final gesture = await tester.startGesture(
        origin + const Offset(80, 50),
        kind: PointerDeviceKind.mouse,
      );
      await gesture.moveTo(origin + const Offset(90, 50));
      controller.behavior.keyModifiers = true;
      final handled = await tester.sendKeyDownEvent(LogicalKeyboardKey.space);
      expect(controller.behavior.gestureMode, BrushGestureMode.handle);
      await gesture.moveTo(origin + const Offset(95, 50));
      await tester.sendKeyUpEvent(LogicalKeyboardKey.space);
      await gesture.up();
      expect(handled, isFalse);
      expect([controller.behavior.x0, controller.behavior.x1], [20, 95]);
      expect(parentKeys, [LogicalKeyboardKey.space]);
      await tester.pumpWidget(const SizedBox());
      controller.dispose();
    });
  });

  testWidgets('keys during a gesture change only the modifiers', (
    tester,
  ) async {
    final controller = _controller();
    final parentKeys = <LogicalKeyboardKey>[];
    await tester.pumpWidget(
      _keysOf(parentKeys, Center(child: _square(controller))),
    );
    final origin = tester.getTopLeft(find.byType(D3BrushView));
    final gesture = await tester.startGesture(
      origin + const Offset(10, 10),
      kind: PointerDeviceKind.mouse,
    );
    await gesture.moveTo(origin + const Offset(50, 50));
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.sendKeyEvent(LogicalKeyboardKey.delete);
    expect(controller.behavior.isActive, isTrue);
    expect(
      [controller.behavior.x0, controller.behavior.x1],
      [10, 50],
      reason: 'no clear and no nudge during a gesture',
    );
    expect(parentKeys, [
      LogicalKeyboardKey.escape,
      LogicalKeyboardKey.arrowRight,
      LogicalKeyboardKey.delete,
    ]);
    await gesture.moveTo(origin + const Offset(60, 60));
    await gesture.up();
    final selection = controller.value! as BrushSelection2D;
    expect(
      [selection.x0, selection.y0, selection.x1, selection.y1],
      [10, 10, 60, 60],
    );
    await tester.pumpWidget(const SizedBox());
    controller.dispose();
  });

  testWidgets('with no selection the keys pass on; Backspace clears', (
    tester,
  ) async {
    final controller = _controller();
    final parentKeys = <LogicalKeyboardKey>[];
    await tester.pumpWidget(
      _keysOf(parentKeys, Center(child: _square(controller))),
    );
    await tester.tap(find.byType(D3BrushView));
    await tester.pump();
    expect(controller.value, isNull);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    expect(parentKeys, [
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.escape,
    ]);
    controller.move(const BrushSelection2D(10, 10, 50, 50));
    await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
    expect(controller.value, isNull);
    expect(parentKeys, hasLength(2));
    await tester.pumpWidget(const SizedBox());
    controller.dispose();
  });

  testWidgets('modifiers act during a gesture with no focus', (tester) async {
    final controller = _controller();
    final events = <BrushEvent>[];
    controller.behavior.on('brush.test', events.add);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(child: ExcludeFocus(child: _square(controller))),
      ),
    );
    final origin = tester.getTopLeft(find.byType(D3BrushView));
    final gesture = await tester.startGesture(
      origin + const Offset(10, 10),
      kind: PointerDeviceKind.mouse,
    );
    await gesture.moveTo(origin + const Offset(50, 50));
    final handled = await tester.sendKeyDownEvent(LogicalKeyboardKey.space);
    await gesture.moveTo(origin + const Offset(60, 60));
    await tester.sendKeyUpEvent(LogicalKeyboardKey.space);
    await gesture.up();
    expect(handled, isTrue, reason: 'as upstream noevent');
    expect([controller.behavior.x0, controller.behavior.x1], [20, 60]);
    expect(
      [for (final event in events) event.gestureMode],
      [BrushGestureMode.handle, BrushGestureMode.space],
    );
    expect(
      [for (final event in events) event.sourceEvent!.space],
      [false, true],
    );
    await tester.pumpWidget(const SizedBox());
    controller.dispose();
  });

  testWidgets('a touch keeps the focus of another widget, a mouse takes it', (
    tester,
  ) async {
    final controller = _controller();
    final field = FocusNode(debugLabel: 'field');
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Column(
          children: [
            Focus(focusNode: field, child: const SizedBox(height: 20)),
            _square(controller),
          ],
        ),
      ),
    );
    field.requestFocus();
    await tester.pump();
    final origin = tester.getTopLeft(find.byType(D3BrushView));
    final touch = await tester.startGesture(origin + const Offset(10, 10));
    await touch.moveTo(origin + const Offset(40, 40));
    await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
    await touch.moveTo(origin + const Offset(50, 50));
    await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
    await touch.up();
    await tester.pump();
    expect(field.hasFocus, isTrue);
    expect(
      [controller.behavior.x0, controller.behavior.x1],
      [0, 50],
      reason: 'Alt still resizes about the center',
    );
    final mouse = await tester.startGesture(
      origin + const Offset(90, 90),
      kind: PointerDeviceKind.mouse,
    );
    await mouse.up();
    await tester.pump();
    expect(field.hasFocus, isFalse);
    await tester.pumpWidget(const SizedBox());
    controller.dispose();
    field.dispose();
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

  test('an animated controller move takes the ease of the behavior move', () {
    final clock = FakeClock();
    final previous = setTimerClock(clock);
    addTearDown(() => setTimerClock(previous));
    final controller = _controller()
      ..move(const BrushSelection2D(10, 10, 30, 30))
      ..move(
        const BrushSelection2D(30, 30, 80, 80),
        duration: 100,
        ease: easeLinear,
      );
    clock.advance(51);
    expect(controller.behavior.x0, closeTo(10 + 20 * 0.51, 1e-12));
    controller.dispose();
  });
}
