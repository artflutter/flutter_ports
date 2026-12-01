// Ported from d3-transition v3.0.1 test/transition/size-test.js (ISC, Mike Bostock).

import 'package:flutter_d3_transition_port/d3_transition.dart';
import 'package:test/test.dart';

import '../support/clock_setup.dart';
import '../support/node.dart';

void main() {
  setUpFakeClock();

  test(
    'transition.size is the same as selection.size',
    () {},
    skip: 'n/a: no d3-selection: the method is a method of D3Transition',
  );

  test('transition.size() returns the expected value', () {
    final root = Node();
    expect(transition([root]).size(), 1);
    expect(transition(<Node?>[null, root]).size(), 1);
  });
}
