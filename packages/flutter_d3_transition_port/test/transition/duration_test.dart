// Ported from d3-transition v3.0.1 test/transition/duration-test.js (ISC, Mike Bostock).

import 'package:flutter_d3_transition_port/d3_transition.dart';
import 'package:test/test.dart';

import '../support/clock_setup.dart';
import '../support/node.dart';

void main() {
  setUpFakeClock();

  test(
    'transition.duration() returns the duration for the first non-null node',
    () {
      final one = Node();
      final two = Node();
      final t1 = transition([one]);
      final t2 = transition([two]).duration(50);
      expect(t1.scheduleOf(one)!.duration, 250);
      expect(t2.scheduleOf(two)!.duration, 50);
      expect(t1.durationGet(), 250);
      expect(t2.durationGet(), 50);
      expect(transitionFrom([one], t1).durationGet(), 250);
      expect(transitionFrom([two], t2).durationGet(), 50);
      final t1b = transitionFrom(<Node?>[null, one], t1);
      expect(t1b.durationGet(), 250);
      expect(transitionFrom(<Node?>[null, two], t2).durationGet(), 50);
    },
  );

  test('transition.duration(number) sets the duration for each selected '
      'element to the specified number', () {
    final one = Node();
    final two = Node();
    final t = transition([one, two]).duration(50);
    expect(t.scheduleOf(one)!.duration, 50);
    expect(t.scheduleOf(two)!.duration, 50);
  });

  test(
    'transition.duration(value) coerces the specified value to a number',
    () {},
    skip: 'diverges: adapt-transition-typed-api',
  );

  test(
    'transition.duration(function) passes the expected arguments and context '
    'to the function',
    () {
      final one = Node();
      final two = Node();
      final result = <(Node, int, List<Node>)>[];
      final t = transition([one, two]).durationBy((node, i, nodes) {
        result.add((node, i, nodes));
        return 0;
      });
      expect(result, [(one, 0, t.targets), (two, 1, t.targets)]);
      expect(result[0].$3, same(t.targets));
    },
  );

  test(
    'transition.duration(function) sets the duration for each selected element '
    'to the number returned by the specified function',
    () {
      final one = Node();
      final two = Node();
      final t = transition([one, two]).durationBy((_, i, _) => i * 20);
      expect(t.scheduleOf(one)!.duration, 0);
      expect(t.scheduleOf(two)!.duration, 20);
    },
  );

  test(
    'transition.duration(function) coerces the value returned by the specified '
    'function to a number',
    () {},
    skip: 'diverges: adapt-transition-typed-api',
  );
}
