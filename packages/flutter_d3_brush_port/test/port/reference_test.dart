// Original code, not ported from d3-brush: Node trace parity tests.
// Keep input steps separate so assertions and traces remain easy to compare.
// ignore_for_file: cascade_invocations

import 'package:flutter_d3_brush_port/d3_brush.dart';
import 'package:test/test.dart';

import 'brush_test.dart' show coordinates;
import 'reference_data.dart';

BrushSelection _selection(BrushMode mode, List<double> v) =>
    mode == BrushMode.xy
    ? BrushSelection2D(v[0], v[1], v[2], v[3])
    : BrushSelection1D(v[0], v[1]);

// A record compares its lists by identity; a list of lists compares deeply.
List<Object?> _event(BrushTraceEvent e) => [e.$1, e.$2, e.$3, e.$4];

void main() {
  for (final (index, reference) in brushReferences.indexed) {
    test('Node v24.22.1 darwin-arm64 trace $index: ${reference.name}', () {
      final e = reference.extent;
      final b = BrushBehavior(
        mode: reference.mode,
        extent: BrushExtent(e[0], e[1], e[2], e[3]),
      )..keyModifiers = reference.keyModifiers;
      final initial = reference.initial;
      if (initial != null) b.move(_selection(reference.mode, initial));
      final inputs = <BrushInput>[];
      final events = <BrushTraceEvent>[];
      b.on('start.ref brush.ref end.ref', (event) {
        final source = inputs.indexWhere(
          (input) => identical(input, event.sourceEvent),
        );
        events.add((
          event.type.name,
          event.gestureMode?.name,
          coordinates(event.selection),
          source < 0 ? null : source,
        ));
      });
      if (reference.snap) {
        b.on('brush.snap', (event) {
          if (event.sourceEvent == null) return;
          final s = event.selection! as BrushSelection2D;
          double snap(double v) => (v / 10).floorToDouble() * 10;
          b.move(
            BrushSelection2D(snap(s.x0), snap(s.y0), snap(s.x1), snap(s.y1)),
          );
        });
      }
      for (final (step, (kind, x, y, keys, selection))
          in reference.steps.indexed) {
        final input = BrushInput(
          x: x,
          y: y,
          button: keys.contains('2') ? 2 : 0,
          ctrl: keys.contains('c'),
          meta: keys.contains('m'),
          alt: keys.contains('a'),
          shift: keys.contains('s'),
          space: keys.contains('_'),
        );
        inputs.add(input);
        switch (kind) {
          case 'down':
            expect(b.hitTest(x, y).name, reference.target);
            b.handlePointerDown(x, y, sourceEvent: input);
          case 'move':
            b.handlePointerMove(x, y, sourceEvent: input);
          case 'up':
            b.handlePointerUp(sourceEvent: input);
          case 'keydown' || 'keyup':
            b.handleModifiers(
              alt: input.alt,
              shift: input.shift,
              space: input.space,
              sourceEvent: input,
            );
        }
        expect(coordinates(b.selection), selection, reason: 'step $step');
      }
      expect(events.map(_event), reference.events.map(_event));
    });
  }

  for (final (index, reference) in brushHitReferences.indexed) {
    test('Node v24.22.1 darwin-arm64 hit regions $index: '
        '${reference.mode.name} handleSize ${reference.handleSize}', () {
      final b = BrushBehavior(
        mode: reference.mode,
        extent: const BrushExtent(0, 0, 100, 100),
      )..handleSize = reference.handleSize;
      b.move(_selection(reference.mode, reference.selection));
      // The topmost rectangle at a point, as the DOM hit test of upstream
      // picks it, also outside the extent. The points avoid the edges of the
      // rectangles.
      for (var i = -40; i < 140; i++) {
        for (var j = -40; j < 140; j++) {
          final x = i + 0.5;
          final y = j + 0.5;
          var expected = 'none';
          for (final (type, rx, ry, width, height) in reference.rects) {
            if (x > rx && x < rx + width && y > ry && y < ry + height) {
              expected = type;
            }
          }
          expect(b.hitTest(x, y).name, expected, reason: '($x, $y)');
        }
      }
    });
  }
}
