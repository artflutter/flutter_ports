// Ported from d3-transition v3.0.1 test/transition/ease-test.js (ISC, Mike Bostock).

import 'dart:math' as math;

import 'package:flutter_d3_ease_port/d3_ease.dart';
import 'package:flutter_d3_timer_port/d3_timer.dart';
import 'package:flutter_d3_transition_port/d3_transition.dart';
import 'package:test/test.dart';

import '../support/clock_setup.dart';
import '../support/node.dart';

void main() {
  final clock = setUpFakeClock();

  test('transition.ease() returns the easing function for the first non-null '
      'node', () {
    final one = Node();
    final two = Node();
    final t1 = transition([one]);
    final t2 = transition([two]).ease(easeBounce);
    expect(t1.scheduleOf(one)!.ease, same(easeCubic));
    expect(t2.scheduleOf(two)!.ease, same(easeBounce));
    expect(t1.easeGet(), same(easeCubic));
    expect(t2.easeGet(), same(easeBounce));
    expect(transitionFrom([one], t1).easeGet(), same(easeCubic));
    expect(transitionFrom([two], t2).easeGet(), same(easeBounce));
    expect(transitionFrom(<Node?>[null, one], t1).easeGet(), same(easeCubic));
    expect(transitionFrom(<Node?>[null, two], t2).easeGet(), same(easeBounce));
  });

  test(
    'transition.ease(ease) throws an error if ease is not a function',
    () {},
    skip: 'diverges: adapt-transition-typed-api',
  );

  test('transition.ease(ease) sets the easing function for each selected '
      'element to the specified function', () {
    final one = Node();
    final two = Node();
    final t = transition([one, two]).ease(easeBounce);
    expect(t.scheduleOf(one)!.ease, same(easeBounce));
    expect(t.scheduleOf(two)!.ease, same(easeBounce));
  });

  test('transition.ease(ease) passes the easing function the normalized time '
      'in [0, 1]', () {
    double? actual;
    final root = Node();
    transition([root]).ease((t) => actual = t);
    var resolved = false;
    timeout((elapsed) {
      expect(actual, elapsed / 250);
      resolved = true;
    }, 100);
    clock().advance(150);
    expect(resolved, isTrue);
  });

  test('transition.ease(ease) does not invoke the easing function on the last '
      'frame', () async {
    final root = Node();
    late TransitionSchedule<Node> schedule;
    var calls = 0;
    final t = transition([root]).ease((t) {
      expect(schedule.state, TransitionState.running);
      ++calls;
      return t;
    });
    schedule = t.scheduleOf(root)!;
    final end = t.end();
    clock().advance(400);
    await end;
    expect(calls, greaterThan(0));
  });

  test('transition.ease(ease) observes the eased time returned by the easing '
      'function', () async {
    final root = Node();
    final random = math.Random(42);
    double? expected;
    late TransitionSchedule<Node> schedule;
    var checks = 0;
    final t = transition([root])
        .ease((_) => expected = random.nextDouble() * 2 - 0.5)
        .tween(
          'tween',
          (_, _, _) => (t) {
            expect(t, schedule.state == TransitionState.ending ? 1 : expected);
            ++checks;
          },
        );
    schedule = t.scheduleOf(root)!;
    final end = t.end();
    clock().advance(400);
    await end;
    expect(checks, greaterThan(1));
  });
}
