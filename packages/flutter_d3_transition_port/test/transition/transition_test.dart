// Ported from d3-transition v3.0.1 test/transition/transition-test.js (ISC, Mike Bostock).

import 'package:flutter_d3_timer_port/d3_timer.dart';
import 'package:flutter_d3_transition_port/d3_transition.dart';
import 'package:test/test.dart';

import '../support/clock_setup.dart';
import '../support/node.dart';

void main() {
  final clock = setUpFakeClock();

  test('transition.transition() allows preceeding transitions with zero '
      'duration to end naturally', () {
    var end0 = false;
    var end1 = false;
    var end2 = false;
    final s = [Node()];
    final t = transition(s).duration(0).on('end', (_) => end0 = true);
    transition(s).duration(0).on('end', (_) => end1 = true);
    t.transition().duration(0).on('end', (_) => end2 = true);
    var resolved = false;
    timeout((_) => resolved = true, 50);
    clock().advance(100);
    expect(resolved, isTrue);
    expect(end0, isTrue);
    expect(end1, isTrue);
    expect(end2, isTrue);
  });
}
