// Original code, not ported from d3-transition: the Node.js reference test.

import 'package:test/test.dart';

import '../support/clock_setup.dart';
import 'reference_cases.dart';
import 'transition_reference.dart';

void main() {
  final clock = setUpFakeClock();

  test('the cases are the cases of the generator, in order', () {
    expect(referenceCases.keys, transitionReference.keys);
  });

  // Each event of upstream d3-transition in Node.js v24.22.1 darwin-arm64:
  // its time, its type, its index and its tween value, in order.
  for (final name in transitionReference.keys) {
    test('the trace of the case $name equals the trace of upstream', () {
      final actual = runCase(name, clock().time, clock().advance);
      expect(actual, transitionReference[name]);
    });
  }
}
