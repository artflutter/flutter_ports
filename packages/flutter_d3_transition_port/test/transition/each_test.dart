// Ported from d3-transition v3.0.1 test/transition/each-test.js (ISC, Mike Bostock).

import 'package:flutter_d3_transition_port/d3_transition.dart';
import 'package:test/test.dart';

import '../support/clock_setup.dart';
import '../support/node.dart';

void main() {
  setUpFakeClock();

  test(
    'transition.each is the same as selection.each',
    () {},
    skip: 'n/a: no d3-selection: the method is a method of D3Transition',
  );

  test('transition.each() runs as expected', () {
    final root = Node();
    var a = 0;
    transition([root]).each((_, _, _) => ++a);
    expect(a, 1);
    a = 0;
    transition(<Node?>[null, root]).each((_, _, _) => ++a);
    expect(a, 1);
  });
}
