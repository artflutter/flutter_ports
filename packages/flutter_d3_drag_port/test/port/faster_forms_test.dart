// Original code, not ported from d3-drag: frozen baseline parity twins.

import 'dart:math';

import 'package:flutter_d3_drag_port/d3_drag.dart';
import 'package:test/test.dart';

import 'baseline/baseline.dart' as baseline;

void main() {
  for (final mapped in [false, true]) {
    test('random multi-pointer baseline twin, mapped=$mapped', () {
      final a = drag<int>(subjectPosition: (s) => (s * 2.0, s * 3.0));
      final b = baseline.drag<int>(subjectPosition: (s) => (s * 2.0, s * 3.0));
      final actual = <(String, int, int, double, double, double, double)>[];
      final expected = <(String, int, int, double, double, double, double)>[];
      a.on(
        'start drag end',
        (e) => actual.add((
          e.type.name,
          e.identifier,
          e.active,
          e.x,
          e.y,
          e.dx,
          e.dy,
        )),
      );
      b.on(
        'start drag end',
        (e) => expected.add((
          e.type.name,
          e.identifier,
          e.active,
          e.x,
          e.y,
          e.dx,
          e.dy,
        )),
      );
      if (mapped) {
        a.container = (x, y) => (x / 3 + 20, y * 2 - 30);
        b.container = (x, y) => (x / 3 + 20, y * 2 - 30);
      }
      a.clickDistance = b.clickDistance = 8;
      final random = Random(783);
      for (var i = 0; i < 5000; i++) {
        final id = random.nextInt(10);
        final x = random.nextDouble() * 100;
        final y = random.nextDouble() * 100;
        switch (random.nextInt(4)) {
          case 0:
            expect(
              a.handlePointerDown(identifier: id, x: x, y: y, datum: id),
              b.handlePointerDown(identifier: id, x: x, y: y, datum: id),
            );
          case 1:
            expect(
              a.handlePointerMove(identifier: id, x: x, y: y),
              b.handlePointerMove(identifier: id, x: x, y: y),
            );
          case 2:
            expect(
              a.handlePointerUp(identifier: id, x: x, y: y),
              b.handlePointerUp(identifier: id, x: x, y: y),
            );
          case 3:
            expect(
              a.handlePointerCancel(identifier: id),
              b.handlePointerCancel(identifier: id),
            );
        }
        expect(a.active, b.active);
        expect(a.clickSuppressed(id), b.clickSuppressed(id));
      }
      expect(actual, expected);
    });
  }
}
