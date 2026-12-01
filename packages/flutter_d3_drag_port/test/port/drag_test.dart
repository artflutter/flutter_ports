// Original code, not ported from d3-drag: native validation.
// Keep explicit steps in the validation and frozen baseline.
// ignore_for_file: cascade_invocations

import 'package:flutter_d3_drag_port/d3_drag.dart';
import 'package:test/test.dart';

DragBehavior<DragSubject> points() => drag<DragSubject>(
  subjectPosition: (s) => (s.x, s.y),
  subject: (e, datum) => datum ?? DragSubject(e.x, e.y),
);

void main() {
  test('preserves offsets, deltas, source and immutable event snapshots', () {
    final b = points();
    final events = <DragEvent<DragSubject>>[];
    final source = Object();
    const subject = DragSubject(20, 40);
    b.on('start drag end', events.add);
    expect(
      b.handlePointerDown(
        identifier: 7,
        x: 10,
        y: 30,
        datum: subject,
        sourceEvent: source,
      ),
      isTrue,
    );
    b
      ..handlePointerMove(identifier: 7, x: 13, y: 35)
      ..handlePointerUp(identifier: 7, x: 15, y: 34);
    expect(events.map((e) => (e.x, e.y, e.dx, e.dy)), [
      (20, 40, 0, 0),
      (23, 45, 3, 5),
      (25, 44, 2, -1),
    ]);
    expect(events.map((e) => e.active), [0, 1, 0]);
    expect(events.first.sourceEvent, same(source));
    expect(events.every((e) => identical(e.subject, subject)), isTrue);
    expect(events.first.target, same(b));
    expect(events.first.x, 20);
  });

  test(
    'clickDistance is strict host-distance hysteresis, not a drag delay',
    () {
      final b = points()..clickDistance = 5;
      var moves = 0;
      b.on('drag', (_) => moves++);
      b
        ..handlePointerDown(identifier: 1, x: 10, y: 20)
        ..handlePointerMove(identifier: 1, x: 13, y: 24);
      expect(b.clickSuppressed(1), isFalse);
      expect(moves, 1);
      b.handlePointerMove(identifier: 1, x: 16, y: 20);
      expect(b.clickSuppressed(1), isTrue);
      b.handlePointerMove(identifier: 1, x: 10, y: 20);
      expect(b.handlePointerUp(identifier: 1, x: 10, y: 20), isTrue);
      expect(b.lock.disabled, isFalse);
      expect(b.lock.consumeClick(), isTrue);
      expect(b.lock.consumeClick(), isFalse);
      expect(() => b.clickDistance = -1, throwsArgumentError);
      expect(() => b.clickDistance = double.nan, throwsArgumentError);
    },
  );

  test('concurrent identifiers, cancellation and repeated IDs', () {
    final b = points();
    final log = <(DragEventType, int, int)>[];
    b.on('start drag end', (e) => log.add((e.type, e.identifier, e.active)));
    b
      ..handlePointerDown(identifier: 1, x: 0, y: 0)
      ..handlePointerDown(identifier: 2, x: 10, y: 10)
      ..handlePointerDown(identifier: 3, x: 20, y: 20);
    expect(b.handlePointerDown(identifier: 1, x: 30, y: 30), isFalse);
    b
      ..handlePointerCancel(identifier: 1)
      ..handlePointerDown(identifier: 4, x: 0, y: 0)
      ..handlePointerMove(identifier: 3, x: 22, y: 21)
      ..handlePointerUp(identifier: 2, x: 10, y: 10)
      ..handlePointerCancel(identifier: 3)
      ..handlePointerCancel(identifier: 4);
    expect(log.map((e) => e.$3), [0, 1, 2, 2, 2, 3, 2, 1, 0]);
    expect(b.active, 0);
    expect(b.handlePointerCancel(identifier: 99), isFalse);
    expect(b.handlePointerMove(identifier: 99, x: 0, y: 0), isFalse);
    expect(b.handlePointerUp(identifier: 99, x: 0, y: 0), isFalse);
  });

  test('per-gesture dispatcher copies isolate changes and namespaces', () {
    final b = points();
    final log = <String>[];
    b
      ..on('start', (e) {
        if (e.identifier == 1) {
          e.on('drag.local', (_) => log.add('local'));
          expect(e.onGet('drag.local'), isNotNull);
        }
      })
      ..on('drag.global', (_) => log.add('old'))
      ..handlePointerDown(identifier: 1, x: 0, y: 0)
      ..on('drag.global', (_) => log.add('new'))
      ..handlePointerDown(identifier: 2, x: 0, y: 0)
      ..handlePointerMove(identifier: 1, x: 1, y: 0)
      ..handlePointerMove(identifier: 2, x: 1, y: 0);
    expect(log, ['old', 'local', 'new']);
    expect(() => b.on('invalid', (_) {}), throwsArgumentError);
    b.on('.global');
    expect(b.onGet('drag.global'), isNull);
  });

  test(
    'filter gates resolution and null subjects decline without side effects',
    () {
      var resolutions = 0;
      final b = drag<int>(
        subjectPosition: (_) => (0, 0),
        subject: (_, datum) {
          resolutions++;
          return datum;
        },
      );
      expect(
        b.handlePointerDown(identifier: 1, x: 0, y: 0, button: 2),
        isFalse,
      );
      expect(
        b.handlePointerDown(identifier: 1, x: 0, y: 0, ctrlKey: true),
        isFalse,
      );
      expect(resolutions, 0);
      expect(b.handlePointerDown(identifier: 1, x: 0, y: 0), isFalse);
      expect(b.active, 0);
      expect(b.lock.disabled, isFalse);
      b.filter = (_) => true;
      expect(
        b.handlePointerDown(identifier: 1, x: 0, y: 0, datum: 8, button: 2),
        isTrue,
      );
      expect(resolutions, 2);
    },
  );

  test(
    'container is captured per gesture; threshold uses host coordinates',
    () {
      final b = points()
        ..container = ((x, y) => (x * 10, y * 10))
        ..clickDistance = 5;
      final log = <DragEvent<DragSubject>>[];
      b
        ..on('drag', log.add)
        ..handlePointerDown(identifier: 1, x: 1, y: 2)
        ..container = ((x, y) => (-x, -y))
        ..handlePointerMove(identifier: 1, x: 2, y: 3);
      expect(
        (log.single.x, log.single.y, log.single.dx, log.single.dy),
        (20, 30, 10, 10),
      );
      expect(b.clickSuppressed(1), isFalse);
    },
  );

  test('subject resolution can configure gesture dispatch before start', () {
    final log = <int>[];
    final b = drag<int>(
      subjectPosition: (_) => (0, 0),
      subject: (e, _) {
        e.on('start.local', (event) => log.add(event.subject));
        return 42;
      },
    );
    b.handlePointerDown(identifier: 1, x: 0, y: 0);
    expect(log, [42]);
  });

  test(
    'end removes state before reentrant starts, exceptions preserve state',
    () {
      final b = points();
      b
        ..handlePointerDown(identifier: 1, x: 0, y: 0)
        ..handlePointerCancel(identifier: 1)
        ..on('end', (_) => b.handlePointerDown(identifier: 1, x: 2, y: 3))
        ..handlePointerDown(identifier: 1, x: 0, y: 0)
        ..handlePointerUp(identifier: 1, x: 0, y: 0);
      expect(b.active, 1);
      expect(b.lock.disabled, isTrue);
      final throwing = points()
        ..on('start', (_) => throw StateError('listener'));
      expect(
        () => throwing.handlePointerDown(identifier: 1, x: 0, y: 0),
        throwsStateError,
      );
      expect(throwing.active, 1);
      throwing.handlePointerCancel(identifier: 1);
      expect(throwing.active, 0);
    },
  );

  test('constant and event-control adapters retain native contracts', () {
    expect(dragConstant(3)(), 3);
    final control = _Control();
    dragNoPropagation(control);
    expect(control.log, ['stop']);
    dragNoEvent(control);
    expect(control.log, ['stop', 'prevent', 'stop']);
    dragNoEvent(null);
    final b = points();
    control.log.clear();
    b
      ..handlePointerDown(identifier: 1, x: 0, y: 0, sourceEvent: control)
      ..handlePointerMove(identifier: 1, x: 2, y: 3, sourceEvent: control)
      ..handlePointerUp(identifier: 1, x: 2, y: 3, sourceEvent: control);
    expect(control.log, ['stop', 'prevent', 'stop', 'prevent', 'stop']);
  });
}

final class _Control() implements DragEventControl {
  final List<String> log = [];
  @override
  void preventDefault() => log.add('prevent');
  @override
  void stopImmediatePropagation() => log.add('stop');
}
