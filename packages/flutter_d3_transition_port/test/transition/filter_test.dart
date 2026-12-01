// Ported from d3-transition v3.0.1 test/transition/filter-test.js (ISC, Mike Bostock).

import 'package:flutter_d3_transition_port/d3_transition.dart';
import 'package:test/test.dart';

import '../support/clock_setup.dart';
import '../support/node.dart';

void main() {
  setUpFakeClock();

  test(
    'transition.filter(selector) retains the elements matching the specified '
    'selector',
    () {},
    skip: 'n/a: no CSS selector: the match is a function',
  );

  test('transition.filter(function) retains the elements for which the '
      'specified function returns true', () {
    final one = Node();
    final two = Node();
    final data = {one: 1, two: 2};
    final t1 = transition([one, two]).delayBy((node, _, _) => data[node]! * 10);
    final t2 = t1.filter((node, _, _) => identical(node, two));
    expect(t2, isA<D3Transition<Node>>());
    expect(t2.targets, [two]);
    expect(t2.name, t1.name);
    expect(t2.id, t1.id);
  });
}
