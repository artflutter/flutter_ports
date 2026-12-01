// Ported from d3-transition v3.0.1 test/transition/delay-test.js (ISC, Mike Bostock).

import 'package:flutter_d3_transition_port/d3_transition.dart';
import 'package:test/test.dart';

import '../support/clock_setup.dart';
import '../support/node.dart';

void main() {
  setUpFakeClock();

  test('transition.delay() returns the delay for the first non-null node', () {
    final one = Node();
    final two = Node();
    final t1 = transition([one]);
    final t2 = transition([two]).delay(50);
    expect(t1.scheduleOf(one)!.delay, 0);
    expect(t2.scheduleOf(two)!.delay, 50);
    expect(t1.delayGet(), 0);
    expect(t2.delayGet(), 50);
    expect(transitionFrom([one], t1).delayGet(), 0);
    expect(transitionFrom([two], t2).delayGet(), 50);
    expect(transitionFrom(<Node?>[null, one], t1).delayGet(), 0);
    expect(transitionFrom(<Node?>[null, two], t2).delayGet(), 50);
  });

  test('transition.delay(number) sets the delay for each selected element to '
      'the specified number', () {
    final one = Node();
    final two = Node();
    final t = transition([one, two]).delay(50);
    expect(t.scheduleOf(one)!.delay, 50);
    expect(t.scheduleOf(two)!.delay, 50);
  });

  test(
    'transition.delay(value) coerces the specified value to a number',
    () {},
    skip: 'diverges: adapt-transition-typed-api',
  );

  test('transition.delay(function) passes the expected arguments and context '
      'to the function', () {
    final one = Node();
    final two = Node();
    final result = <(Node, int, List<Node>)>[];
    final t = transition([one, two]).delayBy((node, i, nodes) {
      result.add((node, i, nodes));
      return 0;
    });
    expect(result, [(one, 0, t.targets), (two, 1, t.targets)]);
    expect(result[0].$3, same(t.targets));
  });

  test('transition.delay(function) sets the delay for each selected element '
      'to the number returned by the specified function', () {
    final one = Node();
    final two = Node();
    final t = transition([one, two]).delayBy((_, i, _) => i * 20);
    expect(t.scheduleOf(one)!.delay, 0);
    expect(t.scheduleOf(two)!.delay, 20);
  });

  test(
    'transition.delay(function) coerces the value returned by the specified '
    'function to a number',
    () {},
    skip: 'diverges: adapt-transition-typed-api',
  );
}
