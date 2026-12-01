// Ported from d3-transition v3.0.1 test/active-test.js (ISC, Mike Bostock).

// The specs give the null name explicitly, as upstream.
// ignore_for_file: avoid_redundant_argument_values

import 'package:flutter_d3_timer_port/d3_timer.dart';
import 'package:flutter_d3_transition_port/d3_transition.dart';
import 'package:test/test.dart';

import 'support/clock_setup.dart';
import 'support/node.dart';

void main() {
  final clock = setUpFakeClock();

  /// `await new Promise(resolve => timeout(check, delay))`.
  void after(void Function() check, [double delay = 0]) {
    var ran = false;
    timeout((_) {
      check();
      ran = true;
    }, delay);
    clock().advance(delay + 34);
    expect(ran, isTrue);
  }

  test('active(node) returns null if the specified node has no active '
      'transition with the null name', () {
    final root = Node();

    // No transitions pending.
    expect(active(root), isNull);

    // Two transitions created.
    transition([root]).delay(50).duration(50);
    transition([root], name: 'foo').duration(50);
    expect(active(root), isNull);

    // One transition scheduled; one active with a different name.
    after(() => expect(active(root), isNull));

    // No transitions remaining after the transition ends.
    after(() => expect(active(root), isNull), 100);
  });

  test('active(node, null) returns null if the specified node has no active '
      'transition with the null name', () {
    final root = Node();
    expect(active(root, null), isNull);
    transition([root]).delay(50).duration(50);
    transition([root], name: 'foo').duration(50);
    expect(active(root, null), isNull);
    after(() => expect(active(root, null), isNull));
    after(() => expect(active(root, null), isNull), 100);
  });

  // Dart has no undefined: the omitted argument is its form.
  test('active(node, undefined) returns null if the specified node has no '
      'active transition with the null name', () {
    final root = Node();
    expect(active(root), isNull);
    transition([root]).delay(50).duration(50);
    transition([root], name: 'foo').duration(50);
    expect(active(root), isNull);
    after(() => expect(active(root), isNull));
    after(() => expect(active(root), isNull), 100);
  });

  test('active(node, name) returns null if the specified node has no active '
      'transition with the specified name', () {
    final root = Node();

    // No transitions pending.
    expect(active(root, 'foo'), isNull);

    // Two transitions created.
    transition([root], name: 'foo').delay(50).duration(50);
    transition([root]).duration(50);
    expect(active(root, null), isNull);

    // One transition scheduled; one active with a different name.
    expect(active(root, 'foo'), isNull);

    // One transition scheduled.
    after(() => expect(active(root, 'foo'), isNull));

    // No transitions remaining after the transition ends.
    after(() => expect(active(root, 'foo'), isNull), 100);
  });

  for (final name in [null, 'foo']) {
    final label = name == null
        ? 'active(node) returns the active transition on the specified node '
              'with the null name'
        : 'active(node, name) returns the active transition on the '
              'specified node with the specified name';
    test(label, () async {
      final root = Node();
      late D3Transition<Node> t;
      var checks = 0;

      void check() {
        final a = active(root, name)!;
        expect(a.targets, [root]);
        expect(a.name, name);
        expect(a.id, t.id);
        ++checks;
      }

      TweenFunction tweened(Node node, int index, List<Node> targets) {
        check();
        return (t) {
          if (t >= 1) check();
        };
      }

      t = transition([root], name: name)
          .on('start', (_) => check())
          .tween('tween', tweened)
          .on('end', (_) => check());

      final end = t.end();
      clock().advance(400);
      await end;
      expect(checks, 4);
    });
  }
}
