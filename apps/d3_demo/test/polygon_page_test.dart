// Original code, not ported from D3: polygon cache, input and rebuild tests.
import 'package:d3_demo/pages/polygon_page.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _page(WidgetTester tester, PolygonDemoController model) async {
  await tester.binding.setSurfaceSize(const Size(1000, 1000));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(body: PolygonDemoPage(controller: model)),
    ),
  );
}

void main() {
  testWidgets('hover and drag rebuild zero page, preset or toggle controls', (
    tester,
  ) async {
    final model = PolygonDemoController();
    addTearDown(model.dispose);
    await _page(tester, model);
    var staticBuilds = 0;
    var readoutBuilds = 0;
    final previous = debugOnRebuildDirtyWidget;
    debugOnRebuildDirtyWidget = (element, builtOnce) {
      final widget = element.widget;
      if (widget is PolygonDemoPage ||
          widget is OutlinedButton ||
          widget is FilterChip ||
          widget.key == const ValueKey('polygon.controls')) {
        staticBuilds++;
      }
      if (widget is ValueListenableBuilder<PolygonReadout>) readoutBuilds++;
      previous?.call(element, builtOnce);
    };
    addTearDown(() => debugOnRebuildDirtyWidget = previous);
    final canvas = find.byKey(const ValueKey('polygon.canvas'));
    final rect = tester.getRect(canvas);
    Offset position(double x, double y) =>
        rect.topLeft + Offset(x * rect.width / 600, y * rect.height / 400);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: position(10, 10));
    addTearDown(mouse.removePointer);
    final computations = model.geometryComputations;
    final polygonPath = model.polygonPath;
    final hullPath = model.hullPath;
    final hull = model.hull;
    final centroid = model.centroid;
    for (var i = 0; i < 120; i++) {
      await mouse.moveTo(position(i.isEven ? 100 : 580, 100));
      await tester.pump(const Duration(microseconds: 8333));
    }
    expect(model.geometryComputations, computations);
    expect(identical(model.hull, hull), isTrue);
    expect(model.centroid, centroid);
    expect(readoutBuilds, greaterThan(0));
    await mouse.down(position(80, 60));
    for (var i = 0; i < 120; i++) {
      await mouse.moveTo(position(80 + i / 2, 60 + i / 4));
      await tester.pump(const Duration(microseconds: 8333));
    }
    await mouse.up();
    expect(model.geometryComputations, computations + 120);
    expect(identical(model.polygonPath, polygonPath), isTrue);
    expect(identical(model.hullPath, hullPath), isTrue);
    expect(model.polygonPath.fillType, PathFillType.evenOdd);
    expect(staticBuilds, 0);
    final render = tester.renderObject(canvas);
    expect(render.parent, isA<RenderRepaintBoundary>());
    expect(tester.takeException(), isNull);
  });

  testWidgets('tap adds, presets replace, hull toggles and readout changes', (
    tester,
  ) async {
    final model = PolygonDemoController();
    addTearDown(model.dispose);
    await _page(tester, model);
    final count = model.vertices.length;
    await tester.tapAt(
      tester.getCenter(find.byKey(const ValueKey('polygon.canvas'))),
    );
    await tester.pump();
    expect(model.vertices, hasLength(count + 1));
    await tester.tap(find.byKey(const ValueKey('polygon.preset.Cloud')));
    await tester.pump();
    expect(model.vertices, hasLength(80));
    await tester.tap(find.byKey(const ValueKey('polygon.hull')));
    await tester.pump();
    expect(model.showHull.value, isFalse);
    await tester.tap(find.byKey(const ValueKey('polygon.preset.Ring')));
    await tester.pump();
    expect(model.vertices, hasLength(24));
    expect(find.textContaining('Signed area'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    expect(tester.takeException(), isNull);
  });
}
