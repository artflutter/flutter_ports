// Original code, not ported from d3-brush: Node trace parity tests.
// Keep input steps separate so assertions and traces remain easy to compare.
// ignore_for_file: cascade_invocations

import 'package:flutter_d3_brush_port/d3_brush.dart';
import 'package:test/test.dart';

import 'brush_test.dart' show coordinates;
import 'reference_data.dart';

void main() {
  for (final (index, reference) in brushReferences.indexed) {
    test('Node v24.22.1 darwin-arm64 trace $index ${reference.mode}', () {
      final b = BrushBehavior(
        mode: reference.mode,
        extent: const BrushExtent(0, 0, 100, 100),
      );
      final initial = reference.initial;
      if (initial != null) {
        b.move(
          reference.mode == BrushMode.xy
              ? BrushSelection2D(initial[0], initial[1], initial[2], initial[3])
              : BrushSelection1D(initial[0], initial[1]),
        );
      }
      final events = <String>[];
      b.on('start brush end', (event) => events.add(event.type.name));
      b.handlePointerDown(reference.down[0], reference.down[1]);
      for (final (step, point) in reference.moves.indexed) {
        b.handlePointerMove(point[0], point[1]);
        expect(coordinates(b.selection), reference.selections[step]);
      }
      b.handlePointerUp();
      expect(coordinates(b.selection), reference.selections.last);
      expect(events, reference.events);
    });
  }
}
