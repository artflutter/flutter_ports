// Ported from d3-transition v3.0.1 test/error-test.js (ISC, Mike Bostock).
// DIVERGES(d3-transition): harness-transition-fake-clock, errors leave.

import 'package:flutter_d3_timer_port/d3_timer.dart';
import 'package:flutter_d3_transition_port/d3_transition.dart';
import 'package:test/test.dart';

import 'support/clock_setup.dart';
import 'support/node.dart';

final class _Boom() implements Exception;

void main() {
  final clock = setUpFakeClock();

  /// Upstream drops the uncaught error and awaits `timeout(resolve, delay)`.
  /// Here the error leaves the frame that throws; the next frames run.
  void awaitTimeout(double delay) {
    var resolved = false;
    timeout((_) => resolved = true, delay);
    expect(() => clock().advance(delay + 17), throwsA(isA<_Boom>()));
    clock().advance(delay + 34);
    expect(resolved, isTrue);
  }

  group('with an uncaught error', () {
    test('transition.on("start", error) terminates the transition', () {
      final root = Node();
      transition([root]).on('start', (_) => throw _Boom());
      awaitTimeout(0);
      expect(transitionsOf(root), isNull);
    });

    test('transition.on("start", error) with delay terminates the '
        'transition', () {
      final root = Node();
      transition([root]).delay(50).on('start', (_) => throw _Boom());
      awaitTimeout(50);
      expect(transitionsOf(root), isNull);
    });

    test('transition.tween("foo", error) terminates the transition', () {
      final root = Node();
      transition([root]).tween('foo', (_, _, _) => throw _Boom());
      awaitTimeout(0);
      expect(transitionsOf(root), isNull);
    });

    test('transition.tween("foo", error) with delay terminates the '
        'transition', () {
      final root = Node();
      transition([root]).delay(50).tween('foo', (_, _, _) => throw _Boom());
      awaitTimeout(50);
      expect(transitionsOf(root), isNull);
    });

    test('transition.tween("foo", deferredError) terminates the '
        'transition', () {
      final root = Node();
      transition([root])
          .duration(50)
          .tween(
            'foo',
            (_, _, _) => (t) {
              if (t == 1) throw _Boom();
            },
          );
      awaitTimeout(50);
      expect(transitionsOf(root), isNull);
    });

    test('transition.on("end", error) terminates the transition', () {
      final root = Node();
      transition([root]).delay(50).duration(50).on('end', (_) => throw _Boom());
      awaitTimeout(100);
      expect(transitionsOf(root), isNull);
    });
  });
}
