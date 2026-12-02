// Original code, not ported from d3-brush: timed moves against Node traces.
import 'package:flutter_d3_brush_port/d3_brush.dart';
import 'package:flutter_d3_timer_port/d3_timer.dart';
import 'package:test/test.dart';

import '../support/fake_clock.dart';
import 'transition_reference.dart';

// Keep input steps separate so assertions and traces remain easy to compare.
// ignore_for_file: cascade_invocations

// The text of a number in the traces, as JavaScript writes it.
String _number(double v) =>
    v == v.truncateToDouble() && v.abs() < 1e21 ? '${v.toInt()}' : '$v';

String _selection(BrushSelection? s) => switch (s) {
  null => 'null',
  BrushSelection2D(:final x0, :final y0, :final x1, :final y1) =>
    '[${_number(x0)},${_number(y0)},${_number(x1)},${_number(y1)}]',
  BrushSelection1D(:final v0, :final v1) => '[${_number(v0)},${_number(v1)}]',
};

BrushSelection? _value(BrushMode mode, List<double>? flat) => flat == null
    ? null
    : mode == BrushMode.xy
    ? BrushSelection2D(flat[0], flat[1], flat[2], flat[3])
    : BrushSelection1D(flat[0], flat[1]);

// The cursor of the upstream overlay for the active handle of the port, out
// of the Space mode.
String _cursor(BrushBehavior b) => switch (b.activeHandle) {
  BrushHandle.none || BrushHandle.overlay => 'crosshair',
  BrushHandle.selection => 'move',
  BrushHandle.n || BrushHandle.s => 'ns-resize',
  BrushHandle.e || BrushHandle.w => 'ew-resize',
  BrushHandle.nw || BrushHandle.se => 'nwse-resize',
  BrushHandle.ne || BrushHandle.sw => 'nesw-resize',
};

final class const _HookError(final String message) implements Exception;

// One run of a reference on a new fake clock: the lines of its log, then the
// host jobs left after an interrupt and 5 s.
(List<String>, int) _replay(TransitionReference r) {
  final clock = FakeClock();
  final previous = setTimerClock(clock);
  try {
    final b = BrushBehavior(
      mode: r.mode,
      extent: const BrushExtent(0, 0, 100, 100),
    );
    if (r.initial case final initial?) b.move(_value(r.mode, initial));
    final log = <String>[];
    final counts = List.filled(BrushEventType.values.length, 0);
    void advance(double milliseconds) {
      final end = clock.time + milliseconds;
      for (;;) {
        try {
          clock.advance(end - clock.time);
          return;
        } on _HookError catch (error) {
          log.add('${_number(clock.time)} throw ${error.message}');
        }
      }
    }

    void perform(TransitionStep step) {
      final (kind, numbers, selection) = step;
      switch (kind.split(' ')) {
        case ['move']:
          b.move(_value(r.mode, selection), duration: numbers[0]);
        case ['advance']:
          advance(numbers[0]);
        case ['interrupt']:
          b.interrupt();
        case ['down']:
          b.handlePointerDown(numbers[0], numbers[1]);
        case ['pointer']:
          b.handlePointerMove(numbers[0], numbers[1]);
        case ['up']:
          b.handlePointerUp();
        case ['selection']:
          log.add(
            '${_number(clock.time)} selection ${_selection(b.selection)}',
          );
        case ['cursor']:
          log.add('${_number(clock.time)} cursor ${_cursor(b)}');
        case ['throw', final message]:
          throw _HookError(message);
      }
    }

    b.on('start.ref brush.ref end.ref', (e) {
      log.add(
        '${_number(clock.time)} ${e.type.name} ${_selection(e.selection)} '
        '${e.gestureMode?.name ?? '-'}',
      );
      final n = ++counts[e.type.index];
      for (final (type, nth, step) in r.hooks) {
        if (type == e.type.name && nth == n) perform(step);
      }
    });
    for (final step in r.steps) {
      log.add('${_number(clock.time)} > ${step.$1.split(' ').first}');
      perform(step);
    }
    b.onRemove('.ref');
    b.interrupt();
    clock.advance(5000);
    return (log, clock.pending);
  } finally {
    setTimerClock(previous);
  }
}

// The log of the port for a run that diverges: the upstream lines before its
// gesture, with the end of the lifecycle, then a gesture with its own start
// and end. Upstream leaves its emitter open in these runs, so its next gesture
// emits brush for start and no end.
List<String> _ported(TransitionReference r) {
  final upstream = r.log.takeWhile((line) => line != '1200 > down').toList();
  List<String> endAt(int index, String end) => [
    ...upstream.take(index),
    end,
    ...upstream.skip(index),
    ..._gesture,
  ];
  return switch (r.name) {
    'start listener moves at once' => endAt(5, '1017 end [50,50,60,60] -'),
    'start listener interrupts' => endAt(3, '1017 end [0,0,20,20] -'),
    'start listener throws' => endAt(3, '1017 end [0,0,20,20] -'),
    'brush listener throws at the last tick' => endAt(
      9,
      '1102 end [20,20,40,40] -',
    ),
    'brush listener interrupts at the last tick' => endAt(
      9,
      '1102 end [20,20,40,40] -',
    ),
    'brush listener moves at once at the last tick' => endAt(
      11,
      '1102 end [50,50,60,60] -',
    ),
    // The end listener moves at once while a timed move starts: the move
    // cancels that timed move, which stays cancelled. Upstream runs it on
    // outside its schedules.
    'interrupt end listener moves at once' => upstream.take(13).toList(),
    _ => throw StateError('No port log for ${r.name}'),
  };
}

const _gesture = [
  '1200 > down',
  '1200 start [90,10,90,10] handle',
  '1200 > pointer',
  '1200 brush [90,10,95,30] handle',
  '1200 > up',
  '1200 end [90,10,95,30] handle',
];

void main() {
  group('the pinned d3-brush and d3-transition', () {
    for (final r in transitionReferences) {
      test(r.name, () {
        final (log, pending) = _replay(r);
        if (r.diverges == null) {
          expect(log, r.log);
        } else {
          // The row of the port: each lifecycle that starts also ends.
          expect(r.diverges, 'adapt-brush-transition');
          expect(log, _ported(r));
        }
        expect(pending, 0, reason: 'a timer outlived the run');
      });
    }
  });

  test('an end listener that starts a timed move leaves no timer', () {
    final clock = FakeClock();
    final previous = setTimerClock(clock);
    addTearDown(() => setTimerClock(previous));
    final b = brush()..move(const BrushSelection2D(0, 0, 20, 20));
    final events = <BrushEventType>[];
    b.on('start brush end', (e) => events.add(e.type));
    b.move(const BrushSelection2D(20, 20, 40, 40), duration: 100);
    clock.advance(51);
    var once = true;
    b.on('end.re', (_) {
      if (!once) return;
      once = false;
      b.move(const BrushSelection2D(70, 70, 80, 80), duration: 100);
    });
    b.move(const BrushSelection2D(50, 50, 60, 60), duration: 100);
    clock.advance(2000);
    final ends = events.where((e) => e == BrushEventType.end).length;
    clock.advance(2000);
    expect(events.where((e) => e == BrushEventType.end).length, ends);
    expect(events.where((e) => e == BrushEventType.start).length, ends);
    expect([b.x0, b.y0, b.x1, b.y1], [70, 70, 80, 80]);
    expect(clock.pending, 0);
  });

  // Upstream stops the move of `one` at the next frame with no end event, so
  // its next gesture emits brush for start and no end. Probe:
  // one start at 1017, then the gesture emits brush [90,10,90,10] only.
  test('a throw before the first tick of a move ends it at the next frame', () {
    final clock = FakeClock();
    final previous = setTimerClock(clock);
    addTearDown(() => setTimerClock(previous));
    final one = brush()
      ..extent = const BrushExtent(0, 0, 100, 100)
      ..move(const BrushSelection2D(0, 0, 20, 20));
    final two = brush()..move(const BrushSelection2D(0, 0, 20, 20));
    final log = <String>[];
    one.on(
      'start brush end',
      (e) => log.add('${_number(clock.time)} ${e.type.name}'),
    );
    two.on('start', (_) => throw const _HookError('two'));
    one.move(const BrushSelection2D(20, 20, 40, 40), duration: 100);
    two.move(const BrushSelection2D(20, 20, 40, 40), duration: 100);
    expect(() => clock.advance(17), throwsA(isA<_HookError>()));
    clock.advance(283);
    expect([one.x0, one.y0, one.x1, one.y1], [0, 0, 20, 20]);
    one
      ..handlePointerDown(90, 10)
      ..handlePointerUp();
    expect(log, ['1017 start', '1034 end', '1300 start', '1300 end']);
    expect(clock.pending, 0);
  });

  test('a clock switch stops the move; the next interrupt ends it', () {
    final clock = FakeClock();
    final previous = setTimerClock(clock);
    addTearDown(() => setTimerClock(previous));
    final b = brush()..move(const BrushSelection2D(0, 0, 20, 20));
    final events = <BrushEventType>[];
    b.on('start brush end', (e) => events.add(e.type));
    b.move(const BrushSelection2D(20, 20, 40, 40), duration: 100);
    clock.advance(40);
    final other = FakeClock(time: 5000);
    setTimerClock(other);
    clock.advance(200);
    other.advance(200);
    expect(events, [
      BrushEventType.start,
      BrushEventType.brush,
      BrushEventType.brush,
    ]);
    // The lifecycle of the stopped move goes on until an interrupt, as the
    // one of a running move: an immediate move closes it with one end.
    b.move(const BrushSelection2D(50, 50, 60, 60));
    expect(events.skip(3), [
      BrushEventType.brush,
      BrushEventType.brush,
      BrushEventType.end,
    ]);
    other.advance(200);
    expect(other.pending, 0);
    expect(clock.pending, 0);
  });

  test('dispose ends a move that a clock switch stopped', () {
    final clock = FakeClock();
    final previous = setTimerClock(clock);
    addTearDown(() => setTimerClock(previous));
    final b = brush()..move(const BrushSelection2D(0, 0, 20, 20));
    final events = <BrushEventType>[];
    b.on('start brush end', (e) => events.add(e.type));
    b.move(const BrushSelection2D(20, 20, 40, 40), duration: 100);
    clock.advance(40);
    setTimerClock(FakeClock());
    b.dispose();
    expect(events.last, BrushEventType.end);
    expect(events.where((e) => e == BrushEventType.end).length, 1);
  });

  test('a custom ease shapes the move', () {
    final clock = FakeClock();
    final previous = setTimerClock(clock);
    addTearDown(() => setTimerClock(previous));
    final b = brush()..move(const BrushSelection2D(0, 0, 20, 20));
    b.move(
      const BrushSelection2D(20, 20, 40, 40),
      duration: 100,
      ease: (t) => t,
    );
    clock.advance(51);
    expect(b.x0, closeTo(10.2, 1e-12));
    clock.advance(100);
    expect(b.x0, 20);
  });

  test('an invalid selection throws before the running move changes', () {
    final clock = FakeClock();
    final previous = setTimerClock(clock);
    addTearDown(() => setTimerClock(previous));
    final b = brush()..move(const BrushSelection2D(0, 0, 20, 20));
    final events = <BrushEventType>[];
    b.on('start brush end', (e) => events.add(e.type));
    b.move(const BrushSelection2D(20, 20, 40, 40), duration: 100);
    clock.advance(40);
    final count = events.length;
    expect(
      () => b.move(const BrushSelection2D(10, 0, 0, 10)),
      throwsArgumentError,
    );
    expect(
      () => b.move(const BrushSelection1D(0, 10), duration: 100),
      throwsArgumentError,
    );
    expect(events.length, count);
    clock.advance(200);
    expect(events.last, BrushEventType.end);
    expect([b.x0, b.y0, b.x1, b.y1], [20, 20, 40, 40]);
  });
}
