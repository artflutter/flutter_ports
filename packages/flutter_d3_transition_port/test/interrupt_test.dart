// Ported from d3-transition v3.0.1 test/interrupt-test.js (ISC, Mike Bostock).

import 'package:flutter_d3_transition_port/d3_transition.dart';
import 'package:test/test.dart';

import 'support/clock_setup.dart';
import 'support/node.dart';

void main() {
  setUpFakeClock();

  test('interrupt(node) cancels any pending transitions on the specified '
      'node', () {
    final root = Node();
    final t1 = transition([root]);
    final t2 = t1.transition();
    expect(t1.scheduleOf(root), isNotNull);
    expect(t2.scheduleOf(root), isNotNull);
    interrupt(root);
    expect(transitionsOf(root), isNull);
  });

  test('selection.interrupt(name) only cancels pending transitions with the '
      'specified name', () {
    final root = Node();
    final t1 = transition([root], name: 'foo');
    final t2 = transition([root]);
    expect(t1.scheduleOf(root), isNotNull);
    expect(t2.scheduleOf(root), isNotNull);
    interrupt(root, 'foo');
    expect(t1.scheduleOf(root), isNull);
    expect(t2.scheduleOf(root), isNotNull);
  });
}
