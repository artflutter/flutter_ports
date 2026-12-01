// Ported from d3-transition v3.0.1 test/transition/tween-test.js (ISC, Mike Bostock).

import 'package:flutter_d3_ease_port/d3_ease.dart';
import 'package:flutter_d3_timer_port/d3_timer.dart';
import 'package:flutter_d3_transition_port/d3_transition.dart';
import 'package:test/test.dart';

import '../support/clock_setup.dart';
import '../support/node.dart';

void main() {
  final clock = setUpFakeClock();

  /// Upstream compares the tween list with `[{name, value}]`.
  List<(String, Object)> named(List<TransitionTween<Node>> tween) => [
    for (final t in tween) (t.name, t.value),
  ];

  test('transition.tween(name, value) defines an tween using the interpolator '
      'returned by the specified function', () {
    final root = Node();
    double? value;
    void interpolate(double t) => value = t;
    transition([root]).tween('foo', (_, _, _) => interpolate);
    var resolved = false;
    timeout((elapsed) {
      expect(value, easeCubic(elapsed / 250));
      resolved = true;
    }, 125);
    clock().advance(150);
    expect(resolved, isTrue);
  });

  test('transition.tween(name, value) invokes the value function with the '
      'expected context and arguments', () {
    final one = Node();
    final two = Node();
    final result = <(Node, int, List<Node>)>[];
    transition([one, two]).tween('foo', (node, i, nodes) {
      result.add((node, i, nodes));
      return null;
    });
    clock().advance(34);
    expect(
      [for (final (node, i, _) in result) (node, i)],
      [(one, 0), (two, 1)],
    );
    for (final (_, _, nodes) in result) {
      expect(nodes, [one, two]);
    }
  });

  test('transition.tween(name, value) passes the eased time to the '
      'interpolator', () async {
    final root = Node();
    final then = now();
    const duration = 250;
    const ease = easeCubic;
    late TransitionSchedule<Node> schedule;
    var calls = 0;
    final t = transition([root]).tween(
      'foo',
      (_, _, _) => (t) {
        expect(
          t,
          schedule.state == TransitionState.ending
              ? 1
              : ease((now() - then) / duration),
        );
        ++calls;
      },
    );
    schedule = t.scheduleOf(root)!;
    final end = t.end();
    clock().advance(400);
    await end;
    expect(calls, greaterThan(1));
  });

  test('transition.tween(name, value) allows the specified function to return '
      'null for a noop', () {
    final root = Node();
    transition([root]).tween('foo', (_, _, _) => null);
    clock().advance(400);
    expect(transitionsOf(root), isNull);
  });

  test('transition.tween(name, value) uses copy-on-write to apply '
      'changes', () {
    final one = Node();
    final two = Node();
    TweenFunction? foo(Node _, int _, List<Node> _) => null;
    TweenFunction? bar(Node _, int _, List<Node> _) => null;
    final t = transition([one, two]);
    final schedule1 = t.scheduleOf(one)!;
    final schedule2 = t.scheduleOf(two)!;
    t.tween('foo', foo);
    expect(named(schedule1.tween), [('foo', foo)]);
    expect(schedule2.tween, same(schedule1.tween));
    t.tween('foo', bar);
    expect(named(schedule1.tween), [('foo', bar)]);
    expect(schedule2.tween, same(schedule1.tween));
    transitionFrom([two], t).tween('foo', foo);
    expect(named(schedule1.tween), [('foo', bar)]);
    expect(named(schedule2.tween), [('foo', foo)]);
  });

  test('transition.tween(name, value) uses copy-on-write to apply '
      'removals', () {
    final one = Node();
    final two = Node();
    TweenFunction? foo(Node _, int _, List<Node> _) => null;
    final t = transition([one, two]);
    final schedule1 = t.scheduleOf(one)!;
    final schedule2 = t.scheduleOf(two)!;
    t.tween('foo', foo);
    expect(named(schedule1.tween), [('foo', foo)]);
    expect(schedule2.tween, same(schedule1.tween));
    t.tween('bar', null);
    expect(named(schedule1.tween), [('foo', foo)]);
    expect(schedule2.tween, same(schedule1.tween));
    t.tween('foo', null);
    expect(named(schedule1.tween), isEmpty);
    expect(schedule2.tween, same(schedule1.tween));
    transitionFrom([two], t).tween('foo', foo);
    expect(named(schedule1.tween), isEmpty);
    expect(named(schedule2.tween), [('foo', foo)]);
  });

  test(
    'transition.tween(name, value) coerces the specified name to a string',
    () {},
    skip: 'diverges: adapt-transition-typed-api',
  );

  test(
    'transition.tween(name) coerces the specified name to a string',
    () {},
    skip: 'diverges: adapt-transition-typed-api',
  );

  test(
    'transition.tween(name, value) throws an error if value is not null and '
    'not a function',
    () {},
    skip: 'diverges: adapt-transition-typed-api',
  );

  test('transition.tween(name, null) removes the specified tween', () {
    final root = Node();
    var frames = 0;
    void interpolate(double _) => ++frames;
    final t = transition([root])
        .tween('foo', (_, _, _) => interpolate)
        .tween('foo', null);
    expect(t.tweenGet('foo'), isNull);
    var resolved = false;
    timeout((_) {
      expect(frames, 0);
      resolved = true;
    }, 125);
    clock().advance(150);
    expect(resolved, isTrue);
  });

  test('transition.tween(name) returns the tween with the specified '
      'name', () async {
    final root = Node();
    TweenFunction? tween(Node _, int _, List<Node> _) => null;
    late D3Transition<Node> t;
    var checks = 0;
    void started(TransitionEvent<Node> _) {
      expect(t.tweenGet('foo'), same(tween));
      ++checks;
    }

    void ended(TransitionEvent<Node> _) {
      expect(t.tweenGet('foo'), same(tween));
      ++checks;
    }

    t = transition([root])
        .tween('foo', tween)
        .on('start', started)
        .on('end', ended);
    expect(t.tweenGet('foo'), same(tween));
    expect(t.tweenGet('bar'), isNull);
    final end = t.end();
    clock().advance(400);
    await end;
    expect(checks, 2);
  });
}
