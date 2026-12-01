// Ported from d3-transition v3.0.1 test/transition/selection-test.js (ISC, Mike Bostock).

import 'package:flutter_d3_transition_port/d3_transition.dart';
import 'package:test/test.dart';

import '../support/clock_setup.dart';
import '../support/node.dart';

void main() {
  setUpFakeClock();

  test('transition.selection() returns the transition’s selection', () {
    final s0 = [Node(), Node()];
    final t = transition(s0);
    final s1 = t.selection();
    expect(s1, s0);
    expect(s1, same(t.targets));
  });
}
