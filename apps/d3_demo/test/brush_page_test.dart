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

/// The number of points of each `drawRawPoints` call of the painters of
/// [renders], in paint order.
List<int> _submittedPoints(Iterable<RenderCustomPaint> renders) {
  final counts = <int>[];
  for (final render in renders) {
    final canvas = TestRecordingCanvas();
    render.painter!.paint(canvas, render.size);
    for (final call in canvas.invocations) {
      final invocation = call.invocation;
      if (invocation.memberName == #drawRawPoints &&
          invocation.positionalArguments[0] == ui.PointMode.points) {
        counts.add(
          (invocation.positionalArguments[1] as List<double>).length ~/ 2,
        );
      }
    }
  }
  return counts;
}

/// Whether [render] is the point layer of the overview (140 high; the
/// scatter is 300 high).
bool _overviewPoints(RenderObject render) =>
    render is RenderCustomPaint &&
    '${render.painter.runtimeType}' == '_PointsPainter' &&
    render.size.height == 140;

void main() {
  testWidgets('a drag paints each scatter point once, the brush and the '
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
    var overviewPaints = 0;
    debugOnProfilePaint = (render) {
      final name = render is RenderCustomPaint
          ? '${render.painter.runtimeType}'
          : '${render.runtimeType}';
      paints[name] = (paints[name] ?? 0) + 1;
      if (render is RenderCustomPaint) painted.add(render);
      if (_overviewPoints(render)) overviewPaints++;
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
      // Each point of the scatter reaches drawRawPoints once, the
      // unselected points and then the selected ones: no parked points, no
      // point twice, nothing of the overview.
      final selected = _selected(tester, 'brush.readout');
      expect(selected, greaterThan(0));
      expect(_submittedPoints(painted), [2400 - selected, selected]);
    }
    expect(debugBrushFilterPasses - passes, moves);
    // The page, the Scaffold, the controls and the overview paint nothing;
    // before, each move painted 120 render objects. The cursor region of the
    // brush view and its IgnorePointer share the repaint boundary of the
    // overlay; they pass the paint through.
    expect(paints, {
      'D3BrushPainter': moves,
      'RenderMouseRegion': moves,
      'RenderIgnorePointer': moves,
      '_PointsPainter': moves,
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
    expect(overviewPaints, 0);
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
    var overviewPaints = 0;
    debugOnProfilePaint = (render) {
      if (_overviewPoints(render)) overviewPaints++;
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
    overviewPaints = 0;
    await tester.tap(find.byKey(const ValueKey('brush.mode.x')));
    await tester.pumpAndSettle();
    // A new brush mode rebuilds the page, but the overview keeps its
    // recorded points.
    expect(overviewPaints, 0);
    await tester.tap(find.byKey(const ValueKey('brush.center')));
    await tester.pumpAndSettle();
    expect(_controller(tester, _scatter).value, _interval(150, 450));
    expect(_controller(tester, _series).value, _interval(150, 450));
    expect(_selected(tester, 'brush.readout'), greaterThan(0));
    expect(_selected(tester, 'brush.series.readout'), greaterThan(0));
    await tester.pumpWidget(const SizedBox());
    expect(tester.takeException(), isNull);
  });

  testWidgets('several pointer moves before one pump '
      'run a single filter pass', (tester) async {
    await _page(tester, const Size(1000, 1000));
    final origin = tester.getTopLeft(find.byKey(_scatter));
    final gesture = await tester.startGesture(origin + const Offset(100, 80));
    await tester.pump();

    final passes = debugBrushFilterPasses;
    const movesBeforePump = 5;
    for (var i = 1; i <= movesBeforePump; i++) {
      await gesture.moveTo(origin + Offset(140 + i * 30, 110 + i * 20));
    }
    await tester.pump();

    // All moves within one frame coalesce into one lazy filter pass.
    expect(debugBrushFilterPasses - passes, 1);
    expect(_selected(tester, 'brush.readout'), greaterThan(0));
    expect(_readout(tester, 'brush.readout'), contains('x 100.0–290.0'));
    expect(_readout(tester, 'brush.readout'), contains('y 80.0–210.0'));

    // Moving away and back to the same bounds before pump runs no filter pass.
    await gesture.moveTo(origin + const Offset(350, 240));
    await gesture.moveTo(origin + const Offset(290, 210));
    await tester.pump();
    expect(debugBrushFilterPasses - passes, 1);

    await gesture.up();
    await tester.pump();
    expect(debugBrushFilterPasses - passes, 1);
    await tester.pumpWidget(const SizedBox());
    expect(tester.takeException(), isNull);
  });
}
