// Ported from d3-transition v3.0.1 test/selection/interrupt-test.js (ISC, Mike Bostock).

import 'package:flutter_d3_timer_port/d3_timer.dart';
import 'package:flutter_d3_transition_port/d3_transition.dart';
import 'package:test/test.dart';

import '../support/clock_setup.dart';
import '../support/node.dart';

void main() {
  final clock = setUpFakeClock();

  /// `await new Promise(resolve => timeout(check, delay))`.
  void after(void Function() check, [double delay = 0]) {
    var ran = false;
    timeout((_) {
      check();
      ran = true;
    }, delay);
    clock().advance(delay + 34);
    expect(ran, isTrue);
  }

  test('selection.interrupt() returns the selection', () {
    final s = [Node()];
    expect(interruptAll(s), same(s));
  });

  test('selection.interrupt() cancels any pending transitions on the '
      'selected elements', () {
    final root = Node();
    final s = [root];
    final t1 = transition(s);
    final t2 = t1.transition();
    expect(t1.scheduleOf(root), isNotNull);
    expect(t2.scheduleOf(root), isNotNull);
    expect(interruptAll(s), same(s));
    expect(transitionsOf(root), isNull);
  });

  for (final (label, name) in <(String, String?)>[
    ('selection.interrupt()', null),
    ('selection.interrupt(null)', null),
    ('selection.interrupt(undefined)', null),
  ]) {
    test('$label only cancels pending transitions with the null name', () {
      final root = Node();
      final s = [root];
      final t1 = transition(s, name: 'foo');
      final t2 = transition(s);
      expect(t1.scheduleOf(root), isNotNull);
      expect(t2.scheduleOf(root), isNotNull);
      expect(interruptAll(s, name), same(s));
      expect(t1.scheduleOf(root), isNotNull);
      expect(t2.scheduleOf(root), isNull);
    });
  }

  test('selection.interrupt(name) only cancels pending transitions with the '
      'specified name', () {
    final root = Node();
    final s = [root];
    final t1 = transition(s, name: 'foo');
    final t2 = transition(s);
    expect(t1.scheduleOf(root), isNotNull);
    expect(t2.scheduleOf(root), isNotNull);
    expect(interruptAll(s, 'foo'), same(s));
    expect(t1.scheduleOf(root), isNull);
    expect(t2.scheduleOf(root), isNotNull);
  });

  test(
    'selection.interrupt(name) coerces the name to a string',
    () {},
    skip: 'diverges: adapt-transition-typed-api',
  );

  test('selection.interrupt() does nothing if there is no transition on the '
      'selected elements', () {
    final root = Node();
    final s = [root];
    expect(transitionsOf(root), isNull);
    expect(interruptAll(s), same(s));
    expect(transitionsOf(root), isNull);
  });

  test('selection.interrupt() dispatches an interrupt event to the started '
      'transition on the selected elements', () {
    final root = Node();
    var interrupts = 0;
    final s = [root];
    final t = transition(s).on('interrupt', (_) => ++interrupts);
    after(() {
      final schedule = t.scheduleOf(root)!;
      expect(schedule.state, TransitionState.started);
      interruptAll(s);
      expect(schedule.timerActive, isFalse);
      expect(schedule.state, TransitionState.ended);
      expect(transitionsOf(root), isNull);
      expect(interrupts, 1);
    });
  });

  test('selection.interrupt() destroys the schedule after dispatching the '
      'interrupt event', () {
    final root = Node();
    final s = [root];
    late D3Transition<Node> t;
    var checked = false;
    void interrupted(TransitionEvent<Node> event) {
      expect(t.delayGet(), 0);
      expect(t.durationGet(), 250);
      expect(t.onGet('interrupt'), same(interrupted));
      checked = true;
    }

    t = transition(s).on('interrupt', interrupted);
    after(() => interruptAll(s));
    expect(checked, isTrue);
  });

  test('selection.interrupt() does not dispatch an interrupt event to a '
      'starting transition', () {
    final root = Node();
    var interrupts = 0;
    var resolved = false;
    final s = [root];
    final t = transition(s).on('interrupt', (_) => ++interrupts);
    t.on('start', (_) {
      final schedule = t.scheduleOf(root)!;
      expect(schedule.state, TransitionState.starting);
      interruptAll(s);
      expect(schedule.timerActive, isFalse);
      expect(schedule.state, TransitionState.ended);
      expect(transitionsOf(root), isNull);
      expect(interrupts, 0);
      resolved = true;
    });
    clock().advance(34);
    expect(resolved, isTrue);
  });

  test('selection.interrupt() prevents a created transition from '
      'starting', () {
    final root = Node();
    var starts = 0;
    final s = [root];
    final t = transition(s).on('start', (_) => ++starts);
    final schedule = t.scheduleOf(root)!;
    expect(schedule.state, TransitionState.created);
    interruptAll(s);
    expect(schedule.timerActive, isFalse);
    expect(schedule.state, TransitionState.ended);
    expect(transitionsOf(root), isNull);
    after(() {}, 10);
    expect(starts, 0);
  });

  test('selection.interrupt() prevents a scheduled transition from '
      'starting', () {
    final root = Node();
    var starts = 0;
    final s = [root];
    final t = transition(s).delay(50).on('start', (_) => ++starts);
    final schedule = t.scheduleOf(root)!;
    after(() {});
    expect(schedule.state, TransitionState.scheduled);
    interruptAll(s);
    expect(schedule.timerActive, isFalse);
    expect(schedule.state, TransitionState.ended);
    expect(transitionsOf(root), isNull);
    after(() {}, 60);
    expect(starts, 0);
  });

  test('selection.interrupt() prevents a starting transition from '
      'initializing tweens', () {
    final root = Node();
    var tweens = 0;
    var resolved = false;
    final s = [root];
    final t = transition(s).tween('tween', (_, _, _) {
      ++tweens;
      return null;
    });
    final schedule = t.scheduleOf(root)!;
    t.on('start', (_) {
      expect(schedule.state, TransitionState.starting);
      interruptAll(s);
      expect(schedule.timerActive, isFalse);
      expect(schedule.state, TransitionState.ended);
      expect(transitionsOf(root), isNull);
      resolved = true;
    });
    clock().advance(34);
    expect(resolved, isTrue);
    after(() {}, 10);
    expect(tweens, 0);
  });

  test('selection.interrupt() during tween initialization prevents an '
      'active transition from continuing', () {
    final root = Node();
    var tweens = 0;
    final s = [root];
    final t = transition(s).tween('tween', (_, _, _) {
      interruptAll(s);
      return (_) => ++tweens;
    });
    final schedule = t.scheduleOf(root)!;
    after(() {}, 10);
    expect(schedule.timerActive, isFalse);
    expect(schedule.state, TransitionState.ended);
    expect(transitionsOf(root), isNull);
    expect(tweens, 0);
  });

  test('selection.interrupt() prevents an active transition from '
      'continuing', () {
    final root = Node();
    var interrupted = false;
    var tweens = 0;
    final s = [root];
    final t = transition(s).tween(
      'tween',
      (_, _, _) => (_) {
        if (interrupted) ++tweens;
      },
    );
    final schedule = t.scheduleOf(root)!;
    after(() {
      interrupted = true;
      expect(schedule.state, TransitionState.started);
      interruptAll(s);
      expect(schedule.timerActive, isFalse);
      expect(schedule.state, TransitionState.ended);
      expect(transitionsOf(root), isNull);
    }, 10);
    after(() {}, 50);
    expect(tweens, 0);
  });

  test('selection.interrupt() during the final tween invocation prevents the '
      'end event from being dispatched', () {
    final root = Node();
    var ends = 0;
    final s = [root];
    late TransitionSchedule<Node> schedule;
    final t = transition(s)
        .duration(50)
        .tween(
          'tween',
          (_, _, _) => (t) {
            if (t >= 1) {
              expect(schedule.state, TransitionState.ending);
              interruptAll(s);
            }
          },
        )
        .on('end', (_) => ++ends);
    schedule = t.scheduleOf(root)!;
    after(() {
      expect(schedule.timerActive, isFalse);
      expect(schedule.state, TransitionState.ended);
      expect(transitionsOf(root), isNull);
      expect(ends, 0);
    }, 60);
  });

  test('selection.interrupt() has no effect on an ended transition', () async {
    final root = Node();
    final s = [root];
    final t = transition(s).duration(50);
    final schedule = t.scheduleOf(root)!;
    final end = t.end();
    clock().advance(100);
    await end;
    expect(schedule.state, TransitionState.ended);
    expect(schedule.timerActive, isFalse);
    interruptAll(s);
    expect(schedule.state, TransitionState.ended);
    expect(schedule.timerActive, isFalse);
    expect(transitionsOf(root), isNull);
  });

  test('selection.interrupt() has no effect on an interrupting '
      'transition', () {
    final root = Node();
    var interrupts = 0;
    final s = [root];
    final t = transition(s).duration(50).on('interrupt', (_) {
      ++interrupts;
      interruptAll(s);
    });
    final schedule = t.scheduleOf(root)!;
    after(() {
      expect(schedule.state, TransitionState.started);
      interruptAll(s);
      expect(schedule.state, TransitionState.ended);
      expect(schedule.timerActive, isFalse);
      expect(interrupts, 1);
    });
  });
}
