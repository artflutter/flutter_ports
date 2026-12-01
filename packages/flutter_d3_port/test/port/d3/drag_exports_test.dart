// Original code, not ported from D3: drag bundle export contracts.

import 'package:flutter_d3_port/d3.dart' as core;
import 'package:flutter_d3_port/flutter_d3_port.dart' as flutter;
import 'package:test/test.dart';

void main() {
  test('pure and Flutter bundle exports share typed drag events', () {
    final behavior = core.drag<core.DragSubject>(
      subjectPosition: (subject) => (subject.x, subject.y),
    );
    final controller = flutter.D3DragController(behavior);
    final events = <core.DragEvent<core.DragSubject>>[];
    controller.addListener(() => events.add(controller.value!));
    behavior
      ..handlePointerDown(
        identifier: 7,
        x: 10,
        y: 20,
        datum: const core.DragSubject(15, 25),
      )
      ..handlePointerMove(identifier: 7, x: 20, y: 30)
      ..handlePointerUp(identifier: 7, x: 20, y: 30);
    expect(core.d3DragVersion, '3.0.0');
    expect(events.map((e) => e.type), core.DragEventType.values);
    expect((events[1].x, events[1].y), (25, 35));
    controller.dispose();
  });
}
