// Original code, not ported from D3: brush paints, filter passes, hit bands.

import 'dart:ui' as ui;

import 'package:d3_demo/pages/brush_page.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_d3_brush_port/flutter_d3_brush_port.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _page(WidgetTester tester, Size size) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    const MaterialApp(home: Scaffold(body: BrushDemoPage())),
  );
  await tester.pump();
}

const ValueKey<String> _scatter = ValueKey('brush.scatter');
const ValueKey<String> _series = ValueKey('brush.series');

String _readout(WidgetTester tester, String key) =>
    tester.widget<Text>(find.byKey(ValueKey(key))).data!;

int _selected(WidgetTester tester, String key) =>
    int.parse(_readout(tester, key).split(' ').first);

D3BrushController _controller(WidgetTester tester, Key key) =>
    tester.widget<D3BrushView>(find.byKey(key)).controller;

Matcher _interval(double v0, double v1) => isA<BrushSelection1D>()
    .having((s) => s.v0, 'v0', v0)
    .having((s) => s.v1, 'v1', v1);

/// The points that a painter gives to `drawRawPoints` in one paint.
int _submittedPoints(RenderCustomPaint render) {
  final canvas = TestRecordingCanvas();
  render.painter!.paint(canvas, render.size);
  var points = 0;
  for (final call in canvas.invocations) {
    final invocation = call.invocation;
    if (invocation.memberName == #drawRawPoints &&
        invocation.positionalArguments[0] == ui.PointMode.points) {
      points += (invocation.positionalArguments[1] as List<double>).length ~/ 2;
    }
  }
  return points;
}

void main() {
  testWidgets('a drag paints only the selected points, the brush and the '
      'readout, with one filter pass for each move', (tester) async {
    await _page(tester, const Size(1000, 1000));
    var rebuilds = 0;
    final previous = debugOnRebuildDirtyWidget;
    debugOnRebuildDirtyWidget = (element, builtOnce) {
      if (element.widget is BrushDemoPage ||
          element.widget is ChoiceChip ||
          element.widget is FilledButton ||
          element.widget is OutlinedButton) {
        rebuilds++;
      }
      previous?.call(element, builtOnce);
    };
    addTearDown(() => debugOnRebuildDirtyWidget = previous);
    final paints = <String, int>{};
    final painted = <RenderCustomPaint>[];
    debugOnProfilePaint = (render) {
      final name = render is RenderCustomPaint
          ? '${render.painter.runtimeType}'
          : '${render.runtimeType}';
      paints[name] = (paints[name] ?? 0) + 1;
      if (render is RenderCustomPaint) painted.add(render);
    };
    addTearDown(() => debugOnProfilePaint = null);
    final plot = find.byKey(_scatter);
    final origin = tester.getTopLeft(plot);
    final gesture = await tester.startGesture(origin + const Offset(100, 80));
    await tester.pump();
    paints.clear();
    final passes = debugBrushFilterPasses;
    const moves = 30;
    for (var i = 0; i < moves; i++) {
      painted.clear();
      await gesture.moveTo(origin + Offset(150 + i * 5, 120 + i * 2));
      await tester.pump(const Duration(microseconds: 8333));
      // Only the selected points of the scatter reach drawRawPoints: no
      // parked points, no unselected points, nothing of the overview.
      expect(
        painted.map(_submittedPoints).fold(0, (a, b) => a + b),
        _selected(tester, 'brush.readout'),
      );
    }
    expect(debugBrushFilterPasses - passes, moves);
    // The page, the Scaffold, the controls, the base layers and the overview
    // paint nothing; before, each move painted 120 render objects. The cursor
    // region of the brush view and its IgnorePointer share the repaint
    // boundary of the overlay; they pass the paint through.
    expect(paints, {
      'D3BrushPainter': moves,
      'RenderMouseRegion': moves,
      'RenderIgnorePointer': moves,
      '_SelectedPainter': moves,
      'RenderConstrainedBox': moves,
      'RenderParagraph': moves,
    });
    await gesture.up();
    await tester.pump();
    // The end event leaves the selection in place: no pass.
    expect(debugBrushFilterPasses - passes, moves);
    expect(rebuilds, 0);
    final b = _controller(tester, _scatter).behavior;
    final resize = await tester.startGesture(origin + Offset(b.x1, b.y1));
    await resize.moveBy(const Offset(20, 20));
    await tester.pump();
    await resize.up();
    await tester.pump();
    expect(rebuilds, 0);
    expect(_readout(tester, 'brush.readout'), isNot(startsWith('0 / 2400')));
    expect(paints['_BasePainter'], isNull);
    await tester.pumpWidget(const SizedBox());
    expect(tester.takeException(), isNull);
  });

  testWidgets('at phone width the plots keep their aspect, a finger gets a '
      '24-pixel edge band and a mouse a 6-pixel one', (tester) async {
    await _page(tester, const Size(412, 915));
    final scatter = tester.getRect(find.byKey(_scatter));
    final scale = scatter.width / 600;
    expect(scale, lessThan(1));
    expect(scatter.height / 300, closeTo(scale, 1e-9));
    await tester.tap(find.byKey(const ValueKey('brush.center')));
    await tester.pump();
    final east = scatter.topLeft + Offset(450 * scale, 150 * scale);
    final b = _controller(tester, _scatter).behavior;
    // A touch, the default kind of a test gesture.
    final finger = await tester.startGesture(east + const Offset(9, 0));
    await finger.moveBy(const Offset(30, 0));
    await finger.up();
    await tester.pump();
    expect([b.x0, b.y0, b.y1], [150, 75, 225]);
    // A handle adds the pointer delta, as upstream; it does not jump.
    expect(b.x1, closeTo(450 + 30 / scale, 1e-9));
    await tester.tap(find.byKey(const ValueKey('brush.center')));
    await tester.pump();
    final mouse = await tester.startGesture(
      east + const Offset(9, 0),
      kind: PointerDeviceKind.mouse,
    );
    await mouse.moveBy(const Offset(30, 0));
    await mouse.up();
    await tester.pump();
    // Outside the 6-pixel band, the mouse starts a new selection.
    expect(b.x0, closeTo(450 + 9 / scale, 1e-9));
    final series = tester.getRect(find.byKey(_series));
    expect(series.width / 600, closeTo(scale, 1e-9));
    expect(series.height / 140, closeTo(scale, 1e-9));
    final o = _controller(tester, _series).behavior;
    final west = series.topLeft + Offset(150 * scale, 70 * scale);
    final touch = await tester.startGesture(west - const Offset(9, 0));
    await touch.moveBy(const Offset(-30, 0));
    await touch.up();
    await tester.pump();
    expect([o.x0, o.x1], [closeTo(150 - 30 / scale, 1e-9), 450]);
    await tester.pumpWidget(const SizedBox());
    expect(tester.takeException(), isNull);
  });

  testWidgets('the overview has its own x brush; clear and center act on both '
      'brushes, the mode chips on the scatter', (tester) async {
    await _page(tester, const Size(1000, 1000));
    var basePaints = 0;
    debugOnProfilePaint = (render) {
      if (render is RenderCustomPaint &&
          '${render.painter.runtimeType}' == '_BasePainter') {
        basePaints++;
      }
    };
    addTearDown(() => debugOnProfilePaint = null);
    final origin = tester.getTopLeft(find.byKey(_series));
    final drag = await tester.startGesture(origin + const Offset(100, 70));
    await drag.moveTo(origin + const Offset(300, 70));
    await drag.up();
    await tester.pump();
    expect(_controller(tester, _series).value, _interval(100, 300));
    expect(_selected(tester, 'brush.series.readout'), greaterThan(0));
    expect(_readout(tester, 'brush.readout'), startsWith('0 / 2400 selected'));
    await tester.tap(find.byKey(const ValueKey('brush.clear')));
    await tester.pump();
    expect(_selected(tester, 'brush.series.readout'), 0);
    await tester.tap(find.byKey(const ValueKey('brush.mode.x')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('brush.center')));
    await tester.pumpAndSettle();
    expect(_controller(tester, _scatter).value, _interval(150, 450));
    expect(_controller(tester, _series).value, _interval(150, 450));
    expect(_selected(tester, 'brush.readout'), greaterThan(0));
    expect(_selected(tester, 'brush.series.readout'), greaterThan(0));
    // A new brush mode rebuilds the page, but the base layers keep their
    // recorded pictures.
    expect(basePaints, 0);
    await tester.pumpWidget(const SizedBox());
    expect(tester.takeException(), isNull);
  });
}
