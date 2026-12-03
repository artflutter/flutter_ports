// Original code, not ported from d3-brush: native interaction coverage.
// Keep input steps separate so assertions and traces remain easy to compare.
// ignore_for_file: cascade_invocations

import 'dart:typed_data';

import 'package:flutter_d3_brush_port/d3_brush.dart';
import 'package:test/test.dart';

import '../support/coordinates.dart';
import 'reference_data.dart';

BrushBehavior configured([BrushMode mode = BrushMode.xy]) =>
    BrushBehavior(mode: mode, extent: const BrushExtent(0, 0, 100, 100));

void main() {
  test('Shift pressed mid-drag locks from the next pointer movement', () {
    final b = configured()..move(const BrushSelection2D(20, 20, 80, 80));
    b.handlePointerDown(50, 50);
    b.handlePointerMove(60, 50);
    b.handleModifiers(shift: true);
    expect(coordinates(b.selection), shiftMidDragReference[0]);
    b.handlePointerMove(61, 60);
    expect(coordinates(b.selection), shiftMidDragReference[1]);
    b.handleModifiers();
    expect(coordinates(b.selection), shiftMidDragReference[2]);
    b.handlePointerUp();
  });
  test('a programmatic start listener can replace the selection', () {
    final b = configured();
    final events = <BrushEventType>[];
    b.on('start brush end', (event) => events.add(event.type));
    b.on('start.clear', (_) => b.clear());
    b.move(const BrushSelection2D(10, 10, 90, 90));
    expect(b.selection, isNull);
    expect(events, [
      BrushEventType.start,
      BrushEventType.brush,
      BrushEventType.brush,
      BrushEventType.brush,
      BrushEventType.end,
    ]);
  });
  test('create, clamp, snapshot and lifecycle', () {
    final b = configured();
    final events = <BrushEvent>[];
    b.on('start brush end', events.add);
    expect(b.handlePointerDown(20, 30), isTrue);
    b.handlePointerMove(80, 90);
    final snapshot = b.selection;
    b.handlePointerMove(120, -20);
    b.handlePointerUp();
    expect(coordinates(snapshot), [20, 30, 80, 90]);
    expect(coordinates(b.selection), [20, 0, 100, 30]);
    expect(events.map((e) => e.type), [
      BrushEventType.start,
      BrushEventType.brush,
      BrushEventType.brush,
      BrushEventType.end,
    ]);
    expect(coordinates(events[1].selection), [20, 30, 80, 90]);
  });

  for (final (handle, x, y, expected)
      in <(BrushHandle, double, double, List<double>)>[
        (BrushHandle.n, 50, 20, [20, 30, 80, 80]),
        (BrushHandle.s, 50, 80, [20, 20, 80, 90]),
        (BrushHandle.w, 20, 50, [30, 20, 80, 80]),
        (BrushHandle.e, 80, 50, [20, 20, 90, 80]),
        (BrushHandle.nw, 20, 20, [30, 30, 80, 80]),
        (BrushHandle.ne, 80, 20, [20, 30, 90, 80]),
        (BrushHandle.sw, 20, 80, [30, 20, 80, 90]),
        (BrushHandle.se, 80, 80, [20, 20, 90, 90]),
      ]) {
    test('resize ${handle.name}', () {
      final b = configured()..move(const BrushSelection2D(20, 20, 80, 80));
      expect(b.hitTest(x, y), handle);
      b.handlePointerDown(x, y);
      b.handlePointerMove(x + 10, y + 10);
      b.handlePointerUp();
      expect(coordinates(b.selection), expected);
    });
  }

  // An SVG rect of zero width or height gets no pointer event, so brush.js
  // has no handle with a handleSize of 0, also on the edges themselves.
  test('a handleSize of 0 has no handle, also on an edge', () {
    final b = configured()
      ..handleSize = 0
      ..move(const BrushSelection2D(20, 20, 80, 80));
    for (final (x, y) in [(20.0, 50.0), (80.0, 50.0), (50.0, 20.0)]) {
      expect(b.hitTest(x, y), BrushHandle.selection, reason: '($x, $y)');
    }
    expect(b.hitTest(20, 20), BrushHandle.selection);
    expect(b.hitTest(19, 50), BrushHandle.overlay);
    b.handlePointerDown(80, 50);
    expect(b.activeHandle, BrushHandle.selection);
  });

  test('a rect of zero size gets no hit', () {
    final b = configured()
      ..handleSize = 0
      ..move(const BrushSelection2D(20, 20, 20, 80));
    expect(b.hitTest(20, 50), BrushHandle.overlay);
    final flat = BrushBehavior(extent: const BrushExtent(0, 0, 100, 0));
    expect(flat.hitTest(50, 0), BrushHandle.none);
    expect(flat.handlePointerDown(50, 0), isFalse);
  });

  test('a handle on the extent border keeps its outer half', () {
    final b = configured()..move(const BrushSelection2D(0, 0, 100, 100));
    expect(b.hitTest(102.9, 50), BrushHandle.e);
    expect(b.hitTest(103.1, 50), BrushHandle.none);
    expect(b.hitTest(-3, -3), BrushHandle.nw);
    b.handlePointerDown(102, 50);
    expect(b.activeHandle, BrushHandle.e);
    b.handlePointerMove(92, 50);
    b.handlePointerUp();
    expect(coordinates(b.selection), [0, 0, 90, 100]);
  });

  test('a selection outside the extent is hit there', () {
    final b = configured()..move(const BrushSelection2D(-40, 20, 50, 80));
    expect(b.hitTest(-20, 50), BrushHandle.selection);
    b.handlePointerDown(-20, 50);
    b.handlePointerMove(-10, 50);
    b.handlePointerUp();
    // The drag clamps its step as brush.js does: the lower bound wins, and
    // the selection jumps inside. Probe: [[0,20],[90,80]].
    expect(coordinates(b.selection), [0, 20, 90, 80]);
  });

  test('corner flips both axes repeatedly', () {
    final b = configured()..move(const BrushSelection2D(20, 20, 80, 80));
    b.handlePointerDown(20, 20);
    b.handlePointerMove(90, 95);
    expect(b.activeHandle, BrushHandle.se);
    expect(coordinates(b.selection), [80, 80, 90, 95]);
    b.handlePointerMove(10, 5);
    expect(b.activeHandle, BrushHandle.nw);
    expect(coordinates(b.selection), [10, 5, 80, 80]);
  });

  test('move preserves size at every boundary', () {
    final b = configured()..move(const BrushSelection2D(20, 30, 60, 70));
    b.handlePointerDown(40, 50);
    b.handlePointerMove(500, 500);
    expect(coordinates(b.selection), [60, 60, 100, 100]);
    b.handlePointerMove(-500, -500);
    expect(coordinates(b.selection), [0, 0, 40, 40]);
  });

  for (final mode in [BrushMode.x, BrushMode.y]) {
    test('$mode create, resize, move and inactive axis', () {
      final b = configured(mode);
      b.handlePointerDown(20, 20);
      b.handlePointerMove(80, 80);
      b.handlePointerUp();
      expect(coordinates(b.selection), [20, 80]);
      expect(b.hitTest(50, 50), BrushHandle.selection);
      expect(
        b.hitTest(50, 20),
        mode == BrushMode.x ? BrushHandle.selection : BrushHandle.n,
      );
      b.nudge(10, 10);
      expect(coordinates(b.selection), [30, 90]);
      expect(b.contains(50, 50), isTrue);
      expect(
        b.contains(
          mode == BrushMode.x ? 50 : -1000,
          mode == BrushMode.y ? 50 : -1000,
        ),
        isTrue,
      );
    });
  }

  test('programmatic moves are not clamped; clear always dispatches', () {
    final b = configured();
    final events = <BrushEventType>[];
    b.on('start brush end', (event) => events.add(event.type));
    b.move(const BrushSelection2D(-20, -30, 120, 130));
    expect(coordinates(b.selection), [-20, -30, 120, 130]);
    b.clear();
    expect(b.selection, isNull);
    expect(events, [
      BrushEventType.start,
      BrushEventType.brush,
      BrushEventType.end,
      BrushEventType.start,
      BrushEventType.brush,
      BrushEventType.end,
    ]);
  });

  test('nudge clamps a selection larger than the extent as a drag', () {
    // max(lo, min(hi, dx)) of brush.js:442: the lower bound wins.
    final b = configured()..move(const BrushSelection2D(-20, -30, 120, 130));
    b.nudge(30, 0);
    expect(coordinates(b.selection), [0, 0, 140, 160]);
  });

  test('keyModifiers is read at the start of a gesture', () {
    // brush.js:403-406 adds the key listeners at the start; they do not
    // read keys.
    final b = configured()..move(const BrushSelection2D(20, 20, 80, 80));
    b.handlePointerDown(80, 50);
    b.handlePointerMove(90, 50);
    b.keyModifiers = false;
    b.handleModifiers(alt: true);
    b.handlePointerMove(95, 50);
    expect(coordinates(b.selection), [15, 20, 95, 80]);
    b.handlePointerUp();
  });

  test('gestureKeyModifiers and gestureId follow each gesture', () {
    final b = configured();
    expect(b.gestureId, 0);
    expect(b.handlePointerDown(10, 10), isTrue);
    b.keyModifiers = false;
    expect(b.gestureKeyModifiers, isTrue, reason: 'read at the start');
    expect(b.gestureId, 1);
    expect(b.handlePointerDown(20, 20), isFalse);
    expect(b.gestureId, 1, reason: 'a refused pointer down takes no number');
    b.handlePointerCancel();
    expect(b.handlePointerDown(30, 30), isTrue);
    expect(b.gestureKeyModifiers, isFalse);
    expect(b.gestureId, 2);
    b.handlePointerUp();
  });

  test('null gesture and repeated movement emit only start/end', () {
    final b = configured();
    final events = <BrushEventType>[];
    b.on('start brush end', (event) => events.add(event.type));
    b.handlePointerDown(20, 20);
    b.handlePointerMove(20, 20);
    b.handlePointerUp();
    expect(b.selection, isNull);
    expect(events, [BrushEventType.start, BrushEventType.end]);
  });

  test('Alt creates symmetrically and Shift locks the weaker axis', () {
    final b = configured();
    b.handlePointerDown(50, 50, sourceEvent: const BrushInput(alt: true));
    b.handlePointerMove(70, 60);
    expect(coordinates(b.selection), [30, 40, 70, 60]);
    b.handlePointerUp();
    b.clear();
    b.handlePointerDown(10, 10, sourceEvent: const BrushInput(shift: true));
    b.handlePointerMove(80, 20);
    expect(coordinates(b.selection), [10, 10, 80, 10]);
    b.handleModifiers();
    expect(coordinates(b.selection), [10, 10, 80, 20]);
  });

  test('Space and Alt can change during resize without a jump', () {
    final b = configured()..move(const BrushSelection2D(20, 20, 60, 60));
    b.handlePointerDown(60, 60);
    b.handlePointerMove(70, 70);
    b.handleModifiers(space: true);
    b.handlePointerMove(80, 80);
    expect(coordinates(b.selection), [30, 30, 80, 80]);
    b.handleModifiers(alt: true);
    b.handlePointerMove(85, 85);
    expect(coordinates(b.selection), [25, 25, 85, 85]);
  });

  test('filter, meta and disabled modifiers', () {
    final b = configured()..move(const BrushSelection2D(20, 20, 80, 80));
    expect(
      b.handlePointerDown(50, 50, sourceEvent: const BrushInput(button: 2)),
      isFalse,
    );
    expect(
      b.handlePointerDown(50, 50, sourceEvent: const BrushInput(ctrl: true)),
      isFalse,
    );
    expect(b.handlePointerDown(-1, 50), isFalse);
    b.handlePointerDown(50, 50, sourceEvent: const BrushInput(meta: true));
    b.handlePointerMove(60, 60);
    b.handlePointerUp();
    expect(coordinates(b.selection), [50, 50, 60, 60]);
    b.keyModifiers = false;
    b.handlePointerDown(55, 55, sourceEvent: const BrushInput(meta: true));
    b.handlePointerMove(65, 65);
    expect(coordinates(b.selection), [60, 60, 70, 70]);
  });

  test('listener namespaces and reentrant move', () {
    final b = configured();
    final events = <BrushEventType>[];
    b.on(
      'start.recorder brush.recorder end.recorder',
      (event) => events.add(event.type),
    );
    b.on('start.move', (_) => b.move(const BrushSelection2D(10, 10, 90, 90)));
    b.handlePointerDown(30, 30);
    b.handleModifiers(shift: true);
    b.handlePointerUp();
    expect(coordinates(b.selection), [10, 10, 90, 90]);
    expect(events, [
      BrushEventType.start,
      BrushEventType.brush,
      BrushEventType.brush,
      BrushEventType.end,
    ]);
    b.onRemove('.move');
    b.onRemove('.recorder');
    expect(b.onGet('start.move'), isNull);
    b.clear();
    expect(events.length, 4);
  });

  test('batch filtering handles boundaries, NaN and dimensionality', () {
    final points = Float64List.fromList([
      20,
      20,
      50,
      50,
      80,
      80,
      81,
      50,
      double.nan,
      40,
    ]);
    final mask = Uint8List(5);
    final b = configured()..move(const BrushSelection2D(20, 20, 80, 80));
    expect(b.filterInto(points, mask), 3);
    expect(mask, [1, 1, 1, 0, 0]);
    b.clear();
    expect(b.filterInto(points, mask), 0);
    expect(() => b.filterInto(Float64List(3), mask), throwsArgumentError);
  });

  test('invalid geometry is rejected atomically', () {
    final b = configured()..move(const BrushSelection2D(20, 20, 80, 80));
    expect(() => b.move(const BrushSelection1D(0, 1)), throwsArgumentError);
    expect(
      () => b.move(const BrushSelection2D(80, 20, 20, 80)),
      throwsArgumentError,
    );
    expect(
      () => b.extent = const BrushExtent(0, 0, -1, 10),
      throwsArgumentError,
    );
    expect(() => b.handleSize = -1, throwsArgumentError);
    expect(coordinates(b.selection), [20, 20, 80, 80]);
  });

  group('default extent', () {
    test('the host size until an app sets an extent', () {
      final b = brush();
      expect(b.extent, const BrushExtent(0, 0, 1, 1));
      b.handleResize(300, 150);
      expect(b.extent, const BrushExtent(0, 0, 300, 150));
      expect(b.hitTest(250, 120), BrushHandle.overlay);
      b.handleResize(200, 100);
      expect(b.extent, const BrushExtent(0, 0, 200, 100));
      expect(() => b.handleResize(-1, 10), throwsArgumentError);
      expect(() => b.handleResize(double.nan, 10), throwsArgumentError);
      b.extent = const BrushExtent(10, 10, 50, 50);
      b.handleResize(400, 400);
      expect(b.extent, const BrushExtent(10, 10, 50, 50));
      final given = BrushBehavior(extent: const BrushExtent(0, 0, 60, 30));
      given.handleResize(400, 400);
      expect(given.extent, const BrushExtent(0, 0, 60, 30));
    });

    test('an axis brush spans a new size and emits nothing', () {
      final events = <BrushEventType>[];
      final x = brushX()..on('start brush end', (e) => events.add(e.type));
      x.move(const BrushSelection1D(20, 80));
      events.clear();
      // A move before any host size spans the 1 x 1 default extent.
      expect([x.y0, x.y1], [0, 1]);
      x.handleResize(300, 150);
      expect([x.x0, x.y0, x.x1, x.y1], [20, 0, 80, 150]);
      expect(x.selection, const BrushSelection1D(20, 80));
      expect(events, isEmpty);

      final y = brushY()..move(const BrushSelection1D(10, 40));
      y.handleResize(300, 150);
      expect([y.x0, y.y0, y.x1, y.y1], [0, 10, 300, 40]);

      final xy = brush()..move(const BrushSelection2D(10, 10, 40, 40));
      xy.handleResize(300, 150);
      expect(coordinates(xy.selection), [10, 10, 40, 40]);
    });

    test('a new size during an axis gesture spans its moves', () {
      final x = brushX()..handleResize(100, 100);
      x.move(const BrushSelection1D(20, 80));
      expect(x.handlePointerDown(50, 50), isTrue);
      x.handleResize(100, 160);
      x.handlePointerMove(60, 50);
      expect([x.x0, x.y0, x.x1, x.y1], [30, 0, 90, 160]);
      x.handlePointerUp();
      expect([x.y0, x.y1], [0, 160]);
    });
  });

  test('gestureMode follows Alt and Space as upstream mode', () {
    final b = configured()..move(const BrushSelection2D(20, 20, 80, 80));
    expect(b.handlePointerDown(80, 50), isTrue);
    expect(b.gestureMode, BrushGestureMode.handle);
    b.handleModifiers(space: true);
    expect(b.gestureMode, BrushGestureMode.space);
    b.handleModifiers(alt: true);
    expect(b.gestureMode, BrushGestureMode.center);
    b.handleModifiers();
    expect(b.gestureMode, BrushGestureMode.handle);
    b.handlePointerUp();
    expect(b.handlePointerDown(50, 50), isTrue);
    b.handleModifiers(space: true);
    expect(b.gestureMode, BrushGestureMode.drag);
    b.handlePointerUp();
  });
}
