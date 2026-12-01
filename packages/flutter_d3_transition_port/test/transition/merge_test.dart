// Ported from d3-transition v3.0.1 test/transition/merge-test.js (ISC, Mike Bostock).

import 'package:flutter_d3_transition_port/d3_transition.dart';
import 'package:test/test.dart';

import '../support/clock_setup.dart';
import '../support/node.dart';

void main() {
  setUpFakeClock();

  test('transition.merge(other) merges elements from the specified other '
      'transition for null elements in this transition', () {
    final root = Node();
    final one = Node();
    final two = Node();
    final t0 = transition([root]);
    final t1 = transitionFrom(<Node?>[null, two], t0, parentOf: (_) => root);
    final t2 = transitionFrom(<Node?>[one, null], t0, parentOf: (_) => root);
    final t3 = t1.merge(t2);
    expect(t3, isA<D3Transition<Node?>>());
    expect(t3.targets, [one, two]);
    expect(t3.name, t1.name);
    expect(t3.id, t1.id);
  });

  test('transition.merge(other) throws an error if the other transition has '
      'a different id', () {
    final one = Node();
    final two = Node();
    final t1 = transition(<Node?>[null, two]);
    final t2 = transition(<Node?>[one, null]);
    expect(() => t1.merge(t2), throwsArgumentError);
  });
}
