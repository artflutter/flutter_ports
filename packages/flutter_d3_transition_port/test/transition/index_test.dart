// Ported from d3-transition v3.0.1 test/transition/index-test.js (ISC, Mike Bostock).

import 'package:flutter_d3_transition_port/d3_transition.dart';
import 'package:test/test.dart';

import '../support/clock_setup.dart';
import '../support/node.dart';

void main() {
  setUpFakeClock();

  const element = 'returns a transition on the document element with the';
  for (final label in [
    'transition() $element null name',
    'transition(null) $element null name',
    'transition(undefined) $element null name',
    'transition(name) $element specified name',
  ]) {
    test(label, () {}, skip: 'n/a: no document element: give the targets');
  }

  test('transition.prototype can be extended', () {
    var pass = 0;
    expect(transition([Node()]).test(() => ++pass), 1);
    expect(pass, 1);
  });

  test('transitions are instanceof transition', () {
    expect(transition([Node()]), isA<D3Transition<Node>>());
  });
}

/// The Dart form of `transition.prototype.test`: an extension.
extension on D3Transition<Node> {
  int test(int Function() pass) => pass();
}
