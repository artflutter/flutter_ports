// Original code, not ported from d3-brush: listener names and the event gate.
// Each step reads better as its own statement.
// ignore_for_file: cascade_invocations

import 'package:flutter_d3_brush_port/d3_brush.dart';
import 'package:test/test.dart';

BrushBehavior configured() =>
    BrushBehavior(extent: const BrushExtent(0, 0, 100, 100));

const BrushSelection2D target = BrushSelection2D(10, 10, 20, 20);

void main() {
  // The calls of the pinned d3-brush in jsdom (Node.js v24.22.1 arm64): a
  // listener is registered, a typename is removed, then `brush.move` runs.
  // d3-dispatch takes the name after the first dot, so '.b' removes only the
  // name 'b', and JavaScript trim keeps U+0085.
  for (final (registered, removed, calls)
      in <(List<String>, String, List<BrushEventType>)>[
        (['brush.a.b'], '.b', [BrushEventType.brush]),
        (['end.a.b'], '.b', [BrushEventType.end]),
        (['brush.x.y', 'start.y'], '.y', [BrushEventType.brush]),
        (['brush.\u0085'], 'brush.', [BrushEventType.brush]),
        (['brush'], '.', []),
        (['brush.'], 'brush', []),
        (['brush'], 'brush.', []),
      ]) {
    test('$registered, then onRemove(${removed.codeUnits}), as upstream', () {
      final b = configured();
      final events = <BrushEventType>[];
      for (final typename in registered) {
        b.on(typename, (event) => events.add(event.type));
      }
      b.onRemove(removed);
      b.move(target);
      expect(events, calls);
    });
  }

  // Whatever names Dispatch removes, the brush calls a listener exactly when
  // Dispatch still holds it.
  for (final registered in ['brush', 'brush.', 'brush.a', 'brush.a.b']) {
    for (final removed in ['', '  ', '.', '.a', '.b', '.a.b', 'brush.a']) {
      test(
        '$registered after onRemove(${removed.codeUnits}) follows Dispatch',
        () {
          final b = configured();
          var calls = 0;
          b.on(registered, (_) => calls++);
          b.onRemove(removed);
          final held = b.onGet(registered) != null;
          b.move(target);
          expect(calls, held ? 1 : 0);
        },
      );
    }
  }

  test('a start listener can add and remove listeners of later types', () {
    final b = configured();
    final events = <String>[];
    b.on('brush.early', (_) => events.add('early'));
    b.on('start.first', (_) {
      events.add('start');
      b.onRemove('brush.early');
      b.on('brush.late', (_) => events.add('late'));
    });
    b.move(target);
    expect(events, ['start', 'late']);
  });

  test('a listener of one type gets the events of all listeners', () {
    List<String> record(String typename) {
      final b = configured();
      final events = <String>[];
      b.on(typename, (event) {
        final selection = event.selection as BrushSelection2D?;
        events.add(
          selection == null
              ? '${event.type.name} null'
              : '${event.type.name} ${selection.x0} ${selection.y0} '
                    '${selection.x1} ${selection.y1}',
        );
      });
      b.move(const BrushSelection2D(20, 20, 80, 80));
      b.handlePointerDown(80, 80);
      for (var i = 0; i < 6; i++) {
        b.handlePointerMove(70.0 + i * 5, 90.0 - i * 5);
      }
      b.handlePointerUp();
      b.clear();
      return events;
    }

    final all = record('start brush end');
    expect(all, hasLength(14));
    for (final type in BrushEventType.values) {
      expect(
        record('${type.name}.only'),
        all.where((event) => event.startsWith('${type.name} ')).toList(),
        reason: type.name,
      );
    }
  });
}
