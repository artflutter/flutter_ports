// Ported from d3-drag v3.0.0 test/export-test.js (ISC, Mike Bostock).

import 'package:flutter_d3_drag_port/d3_drag.dart';
import 'package:test/test.dart';

void main() {
  // DIVERGES(d3-drag): harness-drag-typed, static exports replace Object.keys.
  test('drag methods', () {
    expect(
      drag<DragSubject>(subjectPosition: (s) => (s.x, s.y)),
      isA<DragBehavior<DragSubject>>(),
    );
    final lock = DragLock();
    dragDisable(lock);
    expect(lock.disabled, isTrue);
    dragEnable(lock);
    expect(lock.disabled, isFalse);
  });
}
