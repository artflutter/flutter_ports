// Ported from d3-transition v3.0.1 test/transition/easeVarying-test.js (ISC, Mike Bostock).
// ignore_for_file: file_names

import 'package:flutter_d3_ease_port/d3_ease.dart';
import 'package:flutter_d3_transition_port/d3_transition.dart';
import 'package:test/test.dart';

import '../support/clock_setup.dart';
import '../support/node.dart';

final class _Datum(final double exponent);

void main() {
  setUpFakeClock();

  test('transition.easeVarying(factory) accepts an easing function '
      'factory', () {
    final data = {Node(): _Datum(3), Node(): _Datum(4)};
    final t = transition(data.keys)
      ..easeVarying(
        (node, _, _) => easePolyIn.exponent(data[node]!.exponent).call,
      );
    expect(t.easeGet()(0.5), easePolyIn.exponent(3)(0.5));
  });

  test('transition.easeVarying(factory) passes factory datum, index, group '
      'with the node as this', () {
    final one = Node();
    final two = Node();
    final t = transition([one, two]);
    final results = <(Node, int, List<Node>)>[];
    t.easeVarying((node, i, group) {
      results.add((node, i, group));
      return (t) => t;
    });
    expect(
      [for (final (node, i, _) in results) (node, i)],
      [(one, 0), (two, 1)],
    );
    for (final (_, _, group) in results) {
      expect(group, [...t]);
    }
  });

  test(
    'transition.easeVarying() throws an error if the argument is not a '
    'function',
    () {},
    skip: 'diverges: adapt-transition-typed-api',
  );
}
