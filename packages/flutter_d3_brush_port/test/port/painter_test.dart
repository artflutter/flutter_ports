// Original code, not ported from d3-brush: the overlay look of the painter.

import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_d3_brush_port/flutter_d3_brush_port.dart';
import 'package:flutter_test/flutter_test.dart';

const _black = 0x000000;
const _white = 0xFFFFFF;

/// #777 at opacity 0.3 over black.
const _fillOnBlack = 0x242424;

D3BrushController _controller(
  BrushSelection? selection, {
  BrushBehavior? behavior,
}) {
  final controller = D3BrushController(
    behavior: (behavior ?? brush())..extent = const BrushExtent(0, 0, 100, 100),
  );
  if (selection != null) controller.move(selection);
  return controller;
}

/// The RGB of each pixel of a 100 x 100 paint of [painter] over black.
Future<List<int>> _render(D3BrushPainter painter) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)
    ..drawColor(const Color(0xFF000000), BlendMode.src);
  painter.paint(canvas, const Size(100, 100));
  final picture = recorder.endRecording();
  final image = await picture.toImage(100, 100);
  final bytes = (await image.toByteData())!;
  image.dispose();
  picture.dispose();
  return [for (var i = 0; i < 100 * 100; i++) bytes.getUint32(i * 4) >> 8];
}

int _at(List<int> pixels, int x, int y) => pixels[y * 100 + x];

// A crisp 1 px stroke centred on a whole coordinate covers half of the
// pixels on each side of it, and the renderer picks one side: the test
// renderer of the VM the pixel after the edge, CanvasKit (a vertical edge) and
// Skwasm (both edges) the pixel before it.

/// The pixels before and after the horizontal edge at [y], in column [x].
List<int> _acrossRow(List<int> pixels, int x, int y) => [
  _at(pixels, x, y - 1),
  _at(pixels, x, y),
];

/// The pixels before and after the vertical edge at [x], in row [y].
List<int> _acrossColumn(List<int> pixels, int x, int y) => [
  _at(pixels, x - 1, y),
  _at(pixels, x, y),
];

/// The 1 px outline at an edge between the colors [before] and [after].
Matcher _outline(int before, int after) =>
    anyOf(equals([before, _white]), equals([_white, after]));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('default look, as upstream brush.js:182-203', () {
    test('a #777 fill at 0.3, a white crisp outline, invisible handles', () {
      const style = BrushStyle();
      expect(style.fill, const Color.fromRGBO(0x77, 0x77, 0x77, 0.3));
      expect(style.border, const Color(0xFFFFFFFF));
      expect(style.handle.a, 0);
      expect(style.borderWidth, 1);
      expect(style.crispEdges, isTrue);
    });

    test('the white outline is on top and the handles are not drawn', () async {
      final pixels = await _render(
        D3BrushPainter(
          controller: _controller(const BrushSelection2D(20, 30, 80, 90)),
        ),
      );
      // The 1 px outline at y = 30 and x = 20 is white, with crisp edges.
      expect(_acrossRow(pixels, 50, 30), _outline(_black, _fillOnBlack));
      expect(_at(pixels, 50, 28), _black);
      expect(_at(pixels, 50, 31), _fillOnBlack);
      expect(_acrossColumn(pixels, 20, 60), _outline(_black, _fillOnBlack));
      expect(_at(pixels, 50, 60), _fillOnBlack);
      // The handles reach 3 px out of the selection; they paint nothing.
      expect(_at(pixels, 50, 27), _black);
      expect(_at(pixels, 17, 60), _black);
    });
  });

  test('the outline has square corners and paints each pixel once', () async {
    final pixels = await _render(
      D3BrushPainter(
        controller: _controller(const BrushSelection2D(20, 30, 80, 90)),
        style: const BrushStyle(
          fill: Color(0x00000000),
          border: Color(0x80FFFFFF),
          borderWidth: 4,
        ),
      ),
    );
    // Outer corner: no notch.
    expect(_at(pixels, 18, 28), _at(pixels, 50, 28));
    expect(_at(pixels, 18, 28), isNot(_black));
    // Inner corner: one coat of the translucent outline, as an edge.
    expect(_at(pixels, 21, 31), _at(pixels, 50, 31));
  });

  test('a selection of zero width or height draws nothing', () async {
    for (final selection in const [
      BrushSelection2D(40, 30, 40, 90),
      BrushSelection2D(20, 50, 80, 50),
    ]) {
      final pixels = await _render(
        D3BrushPainter(controller: _controller(selection)),
      );
      expect(pixels.where((p) => p != _black), isEmpty, reason: '$selection');
    }
    // A creation gesture of an x brush starts with a zero-width selection.
    final controller = _controller(null, behavior: brushX());
    expect(controller.behavior.handlePointerDown(40, 50), isTrue);
    expect(controller.value, const BrushSelection1D(40, 40));
    final pixels = await _render(D3BrushPainter(controller: controller));
    expect(pixels.where((p) => p != _black), isEmpty);
  });

  test('visible handles paint their union once, under the outline', () async {
    const style = BrushStyle(
      fill: Color(0x00000000),
      handle: Color(0x80FF0000),
    );
    final pixels = await _render(
      D3BrushPainter(
        controller: _controller(const BrushSelection2D(20, 30, 80, 90)),
        style: style,
      ),
    );
    const handle = 0x800000;
    // The handles cover 3 px on each side of the edges.
    expect(_at(pixels, 50, 27), handle);
    expect(_at(pixels, 50, 32), handle);
    expect(_at(pixels, 50, 26), _black);
    expect(_at(pixels, 50, 33), _black);
    // A corner, where upstream stacks three handles, has one coat.
    expect(_at(pixels, 18, 28), handle);
    expect(_at(pixels, 22, 32), handle);
    // The outline stays on top.
    expect(_acrossRow(pixels, 50, 30), _outline(handle, handle));
    expect(_acrossColumn(pixels, 20, 60), _outline(handle, handle));

    // An x brush: two separate bars over the extent height, plus 3 px.
    final x = await _render(
      D3BrushPainter(
        controller: _controller(
          const BrushSelection1D(20, 80),
          behavior: brushX(),
        ),
        style: style,
      ),
    );
    expect(_at(x, 18, 1), handle);
    expect(_at(x, 82, 98), handle);
    expect(_at(x, 50, 50), _black);
    expect(_at(x, 24, 50), _black);

    // Handles that overlap paint the grown rect once.
    final small = await _render(
      D3BrushPainter(
        controller: _controller(const BrushSelection2D(40, 40, 44, 44)),
        style: const BrushStyle(
          fill: Color(0x00000000),
          border: Color(0x00000000),
          handle: Color(0x80FF0000),
        ),
      ),
    );
    final lit = {
      for (var y = 0; y < 100; y++)
        for (var x = 0; x < 100; x++)
          if (_at(small, x, y) != _black) (x, y),
    };
    expect(lit, {
      for (var y = 37; y < 47; y++)
        for (var x = 37; x < 47; x++) (x, y),
    });
    expect(lit.map((p) => _at(small, p.$1, p.$2)).toSet(), {handle});
  });

  test('borderWidth 0 draws no outline', () async {
    final pixels = await _render(
      D3BrushPainter(
        controller: _controller(const BrushSelection2D(20, 30, 80, 90)),
        style: const BrushStyle(borderWidth: 0),
      ),
    );
    expect(_at(pixels, 50, 30), _fillOnBlack);
    expect(_at(pixels, 50, 29), _black);
  });

  test('crispEdges false anti-aliases the selection', () async {
    Future<int> edge({required bool crisp}) async => _at(
      await _render(
        D3BrushPainter(
          controller: _controller(const BrushSelection2D(20.5, 30, 80, 90)),
          style: BrushStyle(borderWidth: 0, crispEdges: crisp),
        ),
      ),
      20,
      60,
    );
    expect(await edge(crisp: true), anyOf(_black, _fillOnBlack));
    final blended = await edge(crisp: false) & 0xFF;
    expect(blended, inExclusiveRange(4, 0x20));
  });

  group('value equality', () {
    test('BrushStyle', () {
      // Not const: separate instances, as a style made in a build method.
      final width = double.parse('2');
      final a = BrushStyle(fill: const Color(0x224F46E5), borderWidth: width);
      final b = BrushStyle(fill: const Color(0x224F46E5), borderWidth: width);
      expect(identical(a, b), isFalse);
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(BrushStyle(borderWidth: width)));
      expect(a, isNot(BrushStyle(fill: a.fill, borderWidth: width + 1)));
      expect(a, isNot(BrushStyle(fill: a.fill, crispEdges: false)));
      expect(
        a.toString(),
        allOf(
          startsWith('BrushStyle(fill: Color('),
          endsWith('borderWidth: 2, crispEdges: true)'),
        ),
      );
    });

    test('shouldRepaint compares the style by value', () {
      final controller = _controller(null);
      D3BrushPainter painter(double width) => D3BrushPainter(
        controller: controller,
        style: BrushStyle(borderWidth: width),
      );
      expect(painter(2).shouldRepaint(painter(2)), isFalse);
      expect(painter(2).shouldRepaint(painter(3)), isTrue);
      expect(
        painter(2).shouldRepaint(
          D3BrushPainter(
            controller: _controller(null),
            style: const BrushStyle(borderWidth: 2),
          ),
        ),
        isTrue,
      );
    });

    testWidgets('a view rebuilt with an equal style does not repaint', (
      tester,
    ) async {
      final controller = _controller(const BrushSelection2D(20, 30, 80, 90));
      Widget view(Color fill) => Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: SizedBox(
            width: 100,
            height: 100,
            child: D3BrushView(
              controller: controller,
              style: BrushStyle(fill: fill),
              child: const SizedBox.expand(),
            ),
          ),
        ),
      );
      RenderCustomPaint overlay() => tester.renderObject(
        find.descendant(
          of: find.byType(D3BrushView),
          matching: find.byType(CustomPaint),
        ),
      );
      const fill = Color(0x224F46E5);
      await tester.pumpWidget(view(fill));
      await tester.pumpWidget(
        view(Color(fill.toARGB32())),
        phase: EnginePhase.layout,
      );
      expect(overlay().debugNeedsPaint, isFalse);
      await tester.pump();
      await tester.pumpWidget(
        view(const Color(0x334F46E5)),
        phase: EnginePhase.layout,
      );
      expect(overlay().debugNeedsPaint, isTrue);
      await tester.pump();
      await tester.pumpWidget(const SizedBox());
      controller.dispose();
    });
  });
}
