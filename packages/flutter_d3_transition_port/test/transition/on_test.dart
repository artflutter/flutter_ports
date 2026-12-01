// Ported from d3-transition v3.0.1 test/transition/on-test.js (ISC, Mike Bostock).

import 'package:flutter_d3_timer_port/d3_timer.dart';
import 'package:flutter_d3_transition_port/d3_transition.dart';
import 'package:test/test.dart';

import '../support/clock_setup.dart';
import '../support/node.dart';

void main() {
  final clock = setUpFakeClock();

  test(
    'transition.on(type, listener) throws an error if listener is not a '
    'function',
    () {},
    skip: 'diverges: adapt-transition-typed-api',
  );

  test('transition.on(typename) returns the listener with the specified '
      'typename, if any', () {
    final root = Node();
    void foo(TransitionEvent<Node> _) {}
    void bar(TransitionEvent<Node> _) {}
    final t = transition([root]).on('start', foo).on('start.bar', bar);
    expect(t.onGet('start'), same(foo));
    expect(t.onGet('start.foo'), isNull);
    expect(t.onGet('start.bar'), same(bar));
    expect(t.onGet('end'), isNull);
  });

  test('transition.on(typename) throws an error if the specified type is not '
      'supported', () {
    final root = Node();
    final t = transition([root]);
    expect(() => t.onGet('foo'), throwsArgumentError);
  });

  test('transition.on(typename, listener) throws an error if the specified '
      'type is not supported', () {
    final root = Node();
    final t = transition([root]);
    expect(() => t.on('foo', (_) {}), throwsArgumentError);
  });

  test(
    'transition.on(typename, listener) throws an error if the specified '
    'listener is not a function',
    () {},
    skip: 'diverges: adapt-transition-typed-api',
  );

  test('transition.on(typename, null) removes the listener with the specified '
      'typename, if any', () {
    final root = Node();
    var starts = 0;
    final t = transition([root]).on('start.foo', (_) => ++starts);
    final schedule = t.scheduleOf(root)!;
    expect(t.on('start.foo', null), same(t));
    expect(t.onGet('start.foo'), isNull);
    expect(schedule.on!.onGet('start.foo'), isNull);
    clock().advance(34);
    expect(starts, 0);
  });

  test('transition.on("start", listener) registers a listener for the start '
      'event', () {
    final root = Node();
    final t = transition([root]);
    final schedule = t.scheduleOf(root)!;
    var resolved = false;
    t.on('start', (_) {
      expect(schedule.state, TransitionState.starting);
      resolved = true;
    });
    clock().advance(34);
    expect(resolved, isTrue);
  });

  test('transition.on("interrupt", listener) registers a listener for the '
      'interrupt event (during start)', () {
    final root = Node();
    final s = [root];
    final t = transition(s);
    final schedule = t.scheduleOf(root)!;
    timeout((_) => interruptAll(s));
    var resolved = false;
    t.on('interrupt', (_) {
      expect(schedule.state, TransitionState.ended);
      resolved = true;
    });
    clock().advance(34);
    expect(resolved, isTrue);
  });

  test('transition.on("interrupt", listener) registers a listener for the '
      'interrupt event (during run)', () {
    final root = Node();
    final s = [root];
    final t = transition(s);
    final schedule = t.scheduleOf(root)!;
    timeout((_) => interruptAll(s), 50);
    var resolved = false;
    t.on('interrupt', (_) {
      expect(schedule.state, TransitionState.ended);
      resolved = true;
    });
    clock().advance(100);
    expect(resolved, isTrue);
  });

  test('transition.on("end", listener) registers a listener for the end '
      'event', () {
    final root = Node();
    final t = transition([root]).duration(50);
    final schedule = t.scheduleOf(root)!;
    var resolved = false;
    t.on('end', (_) {
      expect(schedule.state, TransitionState.ending);
      resolved = true;
    });
    clock().advance(100);
    expect(resolved, isTrue);
  });

  test('transition.on(typename, listener) uses copy-on-write to apply '
      'changes', () {
    final one = Node();
    final two = Node();
    void foo(TransitionEvent<Node> _) {}
    void bar(TransitionEvent<Node> _) {}
    final t = transition([one, two]);
    final schedule1 = t.scheduleOf(one)!;
    final schedule2 = t.scheduleOf(two)!;
    t.on('start', foo);
    expect(schedule1.on!.onGet('start'), same(foo));
    expect(schedule2.on, same(schedule1.on));
    t.on('start', bar);
    expect(schedule1.on!.onGet('start'), same(bar));
    expect(schedule2.on, same(schedule1.on));
    transitionFrom([two], t).on('start', foo);
    expect(schedule1.on!.onGet('start'), same(bar));
    expect(schedule2.on!.onGet('start'), same(foo));
  });
}
