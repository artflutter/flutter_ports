// Original code, not ported from d3-drag: Node.js parity replay.
// Keep explicit steps in the validation and frozen baseline.
// ignore_for_file: cascade_invocations

import 'package:flutter_d3_drag_port/d3_drag.dart';
import 'package:test/test.dart';

import 'reference_data.dart';

void main() {
  test('actual upstream multi-touch trace and per-gesture event.on', () {
    final log = <(String, int, int, double, double, double, double)>[];
    void record(String name, DragEvent<DragSubject> e) =>
        log.add((name, e.identifier, e.active, e.x, e.y, e.dx, e.dy));
    final b =
        drag<DragSubject>(
          subjectPosition: (s) => (s.x, s.y),
          subject: (e, _) => DragSubject(e.x + 3, e.y + 5),
        )..on('start drag end', (e) {
          record(e.type.name, e);
          if (e.type == DragEventType.start) {
            e.on('drag.local', (e) => record('local', e));
          }
        });
    b
      ..handlePointerDown(identifier: 1, x: 10, y: 20)
      ..handlePointerDown(identifier: 2, x: 30, y: 40)
      ..handlePointerMove(identifier: 1, x: 13, y: 24)
      ..handlePointerMove(identifier: 2, x: 20, y: 60)
      ..handlePointerUp(identifier: 1, x: 15, y: 25)
      ..handlePointerUp(identifier: 2, x: 20, y: 60);
    expect(log, touchReference);
  });

  test(
    'actual upstream mouse trace and returned-to-origin click suppression',
    () {
      final log = <(String, int, int, double, double, double, double)>[];
      final b =
          drag<DragSubject>(
              subjectPosition: (s) => (s.x, s.y),
              subject: (e, _) => DragSubject(e.x + 3, e.y + 5),
            )
            ..clickDistance = 5
            ..on(
              'start drag end',
              (e) => log.add((
                e.type.name,
                e.identifier,
                e.active,
                e.x,
                e.y,
                e.dx,
                e.dy,
              )),
            );
      b
        ..handlePointerDown(identifier: 0, x: 10, y: 20)
        ..handlePointerMove(identifier: 0, x: 13, y: 24);
      expect(b.clickSuppressed(0), boundarySuppressed);
      b
        ..handlePointerMove(identifier: 0, x: 16, y: 20)
        ..handlePointerMove(identifier: 0, x: 10, y: 20);
      expect(b.handlePointerUp(identifier: 0, x: 10, y: 20), mouseSuppressed);
      expect(log, mouseReference);
    },
  );
}
