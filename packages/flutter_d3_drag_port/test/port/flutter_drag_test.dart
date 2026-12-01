// Original code, not ported from d3-drag: Flutter multi-pointer integration.

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_d3_drag_port/flutter_d3_drag_port.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('offstage cancellation can update a sibling readout', (
    tester,
  ) async {
    final behavior = drag<int>(subjectPosition: (_) => (0, 0));
    final controller = D3DragController(behavior);
    addTearDown(controller.dispose);
    final child = Column(
      children: [
        D3DragGestureDetector(
          controller: controller,
          datum: 1,
          key: const ValueKey('drag'),
          child: const SizedBox(width: 200, height: 200),
        ),
        ValueListenableBuilder<DragEvent<int>?>(
          valueListenable: controller,
          builder: (_, e, _) => Text(e?.type.name ?? '-'),
        ),
      ],
    );
    Widget host(bool enabled) => Directionality(
      textDirection: TextDirection.ltr,
      child: TickerMode(enabled: enabled, child: child),
    );
    await tester.pumpWidget(host(true));
    final gesture = await tester.startGesture(
      tester.getCenter(find.byKey(const ValueKey('drag'))),
    );
    await tester.pump();
    expect(behavior.active, 1);
    await tester.pumpWidget(host(false));
    expect(behavior.active, 0);
    expect(tester.takeException(), isNull);
    await gesture.up();
    await tester.pumpWidget(const SizedBox.shrink());
  });
  testWidgets('programmatic cancellation never produces an associated click', (
    tester,
  ) async {
    final behavior = drag<int>(subjectPosition: (_) => (0, 0));
    final controller = D3DragController(behavior);
    addTearDown(controller.dispose);
    var clicks = 0;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: D3DragGestureDetector(
          controller: controller,
          datum: 1,
          onClick: (_) => clicks++,
          child: const SizedBox.expand(),
        ),
      ),
    );
    final a = await tester.startGesture(const Offset(20, 20), pointer: 1);
    expect(behavior.hasPointer(1), isTrue);
    behavior.handlePointerCancel(identifier: 1);
    await a.up();
    expect(clicks, 0);
    // The controller observes start before this cancellation listener.
    behavior.on(
      'start.cancel',
      (e) => behavior.handlePointerCancel(identifier: e.identifier),
    );
    final b = await tester.startGesture(const Offset(20, 20), pointer: 2);
    expect(behavior.hasPointer(2), isFalse);
    await b.up();
    expect(clicks, 0);
  });

  testWidgets('multi-touch preserves IDs and emits immediate start', (
    tester,
  ) async {
    final behavior = drag<DragSubject>(
      subjectPosition: (s) => (s.x, s.y),
      subject: (e, _) => DragSubject(e.x, e.y),
    );
    final events = <DragEvent<DragSubject>>[];
    behavior.on('start drag end', events.add);
    final controller = D3DragController(behavior);
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: D3DragGestureDetector(
          controller: controller,
          child: const SizedBox.expand(),
        ),
      ),
    );
    final a = await tester.startGesture(const Offset(20, 30), pointer: 1);
    final b = await tester.startGesture(const Offset(60, 70), pointer: 2);
    expect(behavior.active, 2);
    await a.moveBy(const Offset(10, 5));
    await b.moveBy(const Offset(-10, 7));
    await a.up();
    await b.cancel();
    expect(events.map((e) => e.active), [0, 1, 2, 2, 1, 0]);
    expect(events.map((e) => e.identifier), [1, 2, 1, 2, 1, 2]);
    expect(events[2].sourceEvent, isA<PointerMoveEvent>());
    expect(controller.value, same(events.last));
    await tester.pumpWidget(const SizedBox.shrink());
    expect(behavior.active, 0);
  });

  testWidgets('mouse clicks below threshold and suppression after returning', (
    tester,
  ) async {
    final behavior = drag<int>(subjectPosition: (_) => (0, 0))
      ..clickDistance = 5;
    final controller = D3DragController(behavior);
    addTearDown(controller.dispose);
    var clicks = 0;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: D3DragGestureDetector(
          controller: controller,
          datum: 1,
          onClick: (_) => clicks++,
          child: const SizedBox.expand(),
        ),
      ),
    );
    final a = await tester.startGesture(
      const Offset(20, 20),
      kind: PointerDeviceKind.mouse,
    );
    await a.moveBy(const Offset(3, 4));
    await a.up();
    expect(clicks, 1);
    final b = await tester.startGesture(
      const Offset(20, 20),
      kind: PointerDeviceKind.mouse,
    );
    await b.moveBy(const Offset(10, 0));
    await b.moveBy(const Offset(-10, 0));
    await b.up();
    expect(clicks, 1);
  });

  testWidgets(
    'accepted subjects win scrolling; rejected subjects leave it free',
    (tester) async {
      final behavior = drag<int>(
        subjectPosition: (_) => (0, 0),
        subject: (e, _) => e.x < 100 ? 1 : null,
      );
      final controller = D3DragController(behavior);
      final scroll = ScrollController();
      addTearDown(controller.dispose);
      addTearDown(scroll.dispose);
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: SingleChildScrollView(
            controller: scroll,
            child: D3DragGestureDetector(
              controller: controller,
              child: const SizedBox(width: 800, height: 2000),
            ),
          ),
        ),
      );
      final a = await tester.startGesture(const Offset(50, 300));
      await a.moveBy(const Offset(0, -100));
      await a.up();
      await tester.pumpAndSettle();
      expect(scroll.offset, 0);
      final b = await tester.startGesture(const Offset(200, 300));
      await b.moveBy(const Offset(0, -100));
      await b.moveBy(const Offset(0, -100));
      await b.up();
      await tester.pumpAndSettle();
      expect(scroll.offset, greaterThan(0));
    },
  );

  testWidgets('disable, controller replacement and removal cancel gestures', (
    tester,
  ) async {
    final behavior = drag<int>(subjectPosition: (_) => (0, 0));
    final controller = D3DragController(behavior);
    final second = D3DragController(drag<int>(subjectPosition: (_) => (0, 0)));
    addTearDown(controller.dispose);
    addTearDown(second.dispose);
    Widget host(D3DragController<int> c, {bool enabled = true}) =>
        Directionality(
          textDirection: TextDirection.ltr,
          child: D3DragGestureDetector(
            controller: c,
            datum: 1,
            enabled: enabled,
            child: const SizedBox.expand(),
          ),
        );
    await tester.pumpWidget(host(controller));
    final a = await tester.startGesture(const Offset(20, 20));
    await tester.pumpWidget(host(controller, enabled: false));
    expect(behavior.active, 0);
    await a.up();
    await tester.pumpWidget(host(controller));
    final b = await tester.startGesture(const Offset(20, 20));
    await tester.pumpWidget(host(second));
    expect(behavior.active, 0);
    await b.up();
    final c = await tester.startGesture(const Offset(20, 20));
    await tester.pumpWidget(const SizedBox.shrink());
    expect(second.behavior.active, 0);
    await c.up();
    expect(tester.takeException(), isNull);
  });
}
