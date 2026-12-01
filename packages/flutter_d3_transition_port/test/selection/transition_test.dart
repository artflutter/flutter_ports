// Ported from d3-transition v3.0.1 test/selection/transition-test.js (ISC, Mike Bostock).

// The specs give the null name explicitly, as upstream.
// ignore_for_file: avoid_redundant_argument_values

import 'package:flutter_d3_ease_port/d3_ease.dart';
import 'package:flutter_d3_timer_port/d3_timer.dart';
import 'package:flutter_d3_transition_port/d3_transition.dart';
import 'package:test/test.dart';

import '../support/clock_setup.dart';
import '../support/node.dart';

void main() {
  final clock = setUpFakeClock();

  test('selection.transition() returns an instanceof transition', () {
    final root = Node();
    final t = transition([root]);
    expect(t, isA<D3Transition<Node>>());
  });

  test('selection.transition() uses the default timing parameters', () {
    final root = Node();
    final t = transition([root]);
    final schedule = t.scheduleOf(root)!;
    expect(schedule.time, now());
    expect(schedule.delay, 0);
    expect(schedule.duration, 250);
    expect(schedule.ease, same(easeCubic));
  });

  test('selection.transition() assigns a monotonically-increasing id', () {
    final root = Node();
    final t1 = transition([root]);
    final t2 = transition([root]);
    final t3 = transition([root]);
    expect(t2.id, greaterThan(t1.id));
    expect(t3.id, greaterThan(t2.id));
  });

  test('selection.transition() uses a default name of null', () {
    final root = Node();
    final t = transition([root]);
    expect(t.scheduleOf(root)!.name, isNull);
  });

  test('selection.transition(null) uses a name of null', () {
    final root = Node();
    final t = transition([root], name: null);
    expect(t.scheduleOf(root)!.name, isNull);
  });

  // Dart has no undefined: the omitted argument is its form.
  test('selection.transition(undefined) uses a name of null', () {
    final root = Node();
    final t = transition([root]);
    expect(t.scheduleOf(root)!.name, isNull);
  });

  test('selection.transition(name) uses the specified name', () {
    final root = Node();
    final t = transition([root], name: 'foo');
    expect(t.scheduleOf(root)!.name, 'foo');
  });

  test(
    'selection.transition(name) coerces the name to a string',
    () {},
    skip: 'diverges: adapt-transition-typed-api',
  );

  test('selection.transition(transition) inherits the id, name and timing '
      'from the corresponding parent in the specified transition', () {
    final one = Node();
    final two = Node();
    final oneChild = Node(one);
    final twoChild = Node(two);
    final t = transition([one, two])
        .delayBy((_, i, _) => i * 50)
        .duration(100)
        .ease(easeBounce);
    final schedule1 = t.scheduleOf(one)!;
    final schedule2 = t.scheduleOf(two)!;
    final t1b = transitionFrom([oneChild], t, parentOf: parentOf);
    final schedule1b = t1b.scheduleOf(oneChild)!;
    expect(t1b.id, t.id);
    expect(schedule1b.name, schedule1.name);
    expect(schedule1b.delay, schedule1.delay);
    expect(schedule1b.duration, schedule1.duration);
    expect(schedule1b.ease, same(schedule1.ease));
    expect(schedule1b.time, schedule1.time);
    var resolved = false;
    timeout((_) => resolved = true, 10);
    clock().advance(17);
    expect(resolved, isTrue);
    final t2b = transitionFrom([twoChild], t, parentOf: parentOf);
    final schedule2b = t2b.scheduleOf(twoChild)!;
    expect(t2b.id, t.id);
    expect(schedule2b.name, schedule2.name);
    expect(schedule2b.delay, schedule2.delay);
    expect(schedule2b.duration, schedule2.duration);
    expect(schedule2b.ease, same(schedule2.ease));
    expect(schedule2b.time, schedule2.time);
  });

  test('selection.transition(transition) reselects the existing transition '
      'with the specified transition’s id, if any', () {
    final root = Node();
    TweenFunction? foo(Node _, int _, List<Node> _) => null;
    TweenFunction? bar(Node _, int _, List<Node> _) => null;
    final t1 = transition([root]).tween('tween', foo);
    final schedule1 = t1.scheduleOf(root);
    final t2 = transitionFrom([root], t1).tween('tween', bar);
    final schedule2 = t2.scheduleOf(root);
    expect(t1.id, t2.id);
    expect(schedule1, same(schedule2));
    expect(t1.tweenGet('tween'), same(bar));
    expect(t2.tweenGet('tween'), same(bar));
  });

  test('selection.transition(transition) throws an error if the specified '
      'transition is not found', () {
    final one = Node();
    final two = Node();
    final t1 = transition([one]);
    final t2 = transition([two]).delay(50);
    final notFound = throwsA(
      isA<StateError>().having(
        (e) => e.message,
        'message',
        matches(RegExp('transition .* not found')),
      ),
    );
    expect(() => transitionFrom([two], t1), notFound);
    expect(() => transitionFrom([one], t2), notFound);
  });
}
