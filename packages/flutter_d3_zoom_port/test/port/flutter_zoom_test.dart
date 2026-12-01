// Original code, not ported from d3-zoom: Flutter Matrix4 and gesture tests.

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_d3_zoom_port/flutter_d3_zoom_port.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ZoomTransform.toMatrix4 and writeToMatrix4 match apply()', () {
    const t = ZoomTransform(2.5, -120, 45);
    final m = t.toMatrix4();
    final mapped = MatrixUtils.transformPoint(m, const Offset(40, -10));
    final (ax, ay) = t.apply((40, -10));
    expect(mapped.dx, closeTo(ax, 1e-12));
    expect(mapped.dy, closeTo(ay, 1e-12));

    final reused = Matrix4.diagonal3Values(9, 9, 9);
    t.writeToMatrix4(reused);
    expect(reused, m);
  });

  testWidgets('D3ZoomView supports drag pan with zero child rebuilds', (
    tester,
  ) async {
    final controller = D3ZoomController()..duration = 0;
    addTearDown(controller.dispose);
    var childBuilds = 0;

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: SizedBox(
            width: 400,
            height: 300,
            child: D3ZoomView(
              controller: controller,
              child: Builder(
                builder: (_) {
                  childBuilds++;
                  return const SizedBox.expand();
                },
              ),
            ),
          ),
        ),
      ),
    );

    expect(controller.extent, const ((0.0, 0.0), (400.0, 300.0)));
    expect(childBuilds, 1);

    // Drag with default touch slop: proportional remainder is (40, -26.667).
    await tester.drag(find.byType(D3ZoomView), const Offset(60, -40));
    await tester.pump(const Duration(milliseconds: 500));

    expect(controller.value.k, closeTo(1.0, 1e-9));
    expect(controller.value.x, closeTo(40.0, 1e-6));
    expect(controller.value.y, closeTo(-80.0 / 3.0, 1e-6));
    expect(childBuilds, 1);
  });

  testWidgets(
    'D3ZoomView handles mouse wheel without scrolling enclosing ScrollView',
    (tester) async {
      final controller = D3ZoomController()
        ..duration = 0
        ..behavior.wheelDelay = 0;
      final scrollController = ScrollController();
      addTearDown(() {
        controller.dispose();
        scrollController.dispose();
      });

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: SingleChildScrollView(
            controller: scrollController,
            child: Column(
              children: [
                SizedBox(
                  width: 400,
                  height: 300,
                  child: D3ZoomView(
                    controller: controller,
                    child: const SizedBox.expand(),
                  ),
                ),
                const SizedBox(height: 1200),
              ],
            ),
          ),
        ),
      );

      final center = tester.getCenter(find.byType(D3ZoomView));
      final mouse = TestPointer(1, PointerDeviceKind.mouse);
      await tester.sendEventToBinding(mouse.hover(center));
      await tester.sendEventToBinding(mouse.scroll(const Offset(0, -250)));
      await tester.pump();

      expect(controller.value.k, greaterThan(1.3));
      expect(scrollController.offset, 0.0);
    },
  );

  testWidgets('D3ZoomView handles two-finger touch pinch and pan', (
    tester,
  ) async {
    final controller = D3ZoomController()..duration = 0;
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: SizedBox(
          width: 400,
          height: 300,
          child: D3ZoomView(
            controller: controller,
            child: const SizedBox.expand(),
          ),
        ),
      ),
    );

    final g1 = await tester.startGesture(const Offset(150, 150));
    final g2 = await tester.startGesture(const Offset(250, 150));
    await tester.pump();

    // Move symmetrically in small steps so focal point stays at (200, 150).
    for (var step = 1; step <= 10; step++) {
      await g1.moveTo(Offset(150 - step * 6.0, 150));
      await g2.moveTo(Offset(250 + step * 6.0, 150));
    }
    await tester.pump();

    await g1.up();
    await g2.up();
    await tester.pump(const Duration(milliseconds: 500));

    expect(controller.value.k, greaterThan(1.5));
    final (ax, ay) = controller.value.apply((200, 150));
    expect(ax, closeTo(200.0, 10.0));
    expect(ay, closeTo(150.0, 10.0));
  });

  testWidgets('D3ZoomView handles trackpad pan/zoom and double-tap zoom', (
    tester,
  ) async {
    final controller = D3ZoomController()..duration = 0;
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: SizedBox(
          width: 400,
          height: 300,
          child: D3ZoomView(
            controller: controller,
            child: const SizedBox.expand(),
          ),
        ),
      ),
    );

    // Trackpad pinch + pan
    final trackpad = TestPointer(2, PointerDeviceKind.trackpad);
    await tester.sendEventToBinding(
      trackpad.panZoomStart(const Offset(200, 150)),
    );
    await tester.sendEventToBinding(
      trackpad.panZoomUpdate(
        const Offset(200, 150),
        pan: const Offset(20, -10),
        scale: 1.5,
      ),
    );
    await tester.sendEventToBinding(trackpad.panZoomEnd());
    await tester.pump();

    expect(controller.value.k, closeTo(1.5, 1e-6));

    // Reset and double-tap at (100, 100)
    controller.reset(animate: false);
    await tester.tapAt(const Offset(100, 100));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tapAt(const Offset(100, 100));
    await tester.pump(const Duration(milliseconds: 300));

    expect(controller.value.k, closeTo(2.0, 1e-6));
    expect(controller.value.apply((100, 100)), (100.0, 100.0));
  });

  testWidgets(
    'D3ZoomView applyTransformToChild updates Transform without rebuilding '
    'child',
    (tester) async {
      final controller = D3ZoomController()..duration = 0;
      addTearDown(controller.dispose);
      var builds = 0;

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: SizedBox(
            width: 400,
            height: 300,
            child: D3ZoomView(
              controller: controller,
              applyTransformToChild: true,
              child: Builder(
                builder: (_) {
                  builds++;
                  return const SizedBox.expand();
                },
              ),
            ),
          ),
        ),
      );

      expect(builds, 1);
      controller.scaleBy(2, point: const (200, 150));
      await tester.pump();
      expect(builds, 1);
      final transformWidget = tester.widget<Transform>(find.byType(Transform));
      expect(transformWidget.transform, controller.toMatrix4());
    },
  );
}
