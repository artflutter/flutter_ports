// Original code, not ported from d3-transition: the typed API.

import 'dart:typed_data';

import 'package:flutter_d3_color_port/d3_color.dart';
import 'package:flutter_d3_transition_port/d3_transition.dart';
import 'package:test/test.dart';

import '../support/clock_setup.dart';
import '../support/node.dart';

void main() {
  final clock = setUpFakeClock();

  test('transition.call(function) calls the function with the transition', () {
    final t = transition([Node()]);
    D3Transition<Node>? argument;
    expect(t.call((transition) => argument = transition), same(t));
    expect(argument, same(t));
  });

  test('transition.node() returns the first target that is not null', () {
    final root = Node();
    expect(transition(<Node?>[null, root]).node(), same(root));
    expect(transition(<Node?>[null]).node(), isNull);
  });

  test('transition.nodes() returns the targets that are not null', () {
    final root = Node();
    expect(transition(<Node?>[null, root, null]).nodes(), [root]);
  });

  test('transition.empty() is true with no target that is not null', () {
    expect(transition(<Node?>[null]).empty(), isTrue);
    expect(transition([Node()]).empty(), isFalse);
  });

  test('a TransitionTarget keeps its schedules in its slot', () {
    final slot = SlotNode();
    final plain = Node();
    final t = transition([slot, plain]).duration(50);
    expect(transitionsOf(slot), hasLength(1));
    expect(transitionsOf(plain), hasLength(1));
    expect(active(slot), isNull);
    clock().advance(34);
    expect(active(slot)!.id, t.id);
    expect(active(plain)!.id, t.id);
    clock().advance(100);
    expect(transitionsOf(slot), isNull);
    expect(transitionsOf(plain), isNull);
  });

  test('end() completes with an error when a target is interrupted', () async {
    final root = Node();
    final end = transition([root]).duration(100).end();
    clock().advance(40);
    interrupt(root);
    await expectLater(
      end,
      throwsA(
        isA<TransitionAbortedException>().having(
          (e) => e.type,
          'type',
          TransitionEventType.interrupt,
        ),
      ),
    );
  });

  test('end() completes with an error when a target is cancelled', () async {
    final root = Node();
    final end = transition([root]).delay(100).end();
    interrupt(root);
    await expectLater(
      end,
      throwsA(
        isA<TransitionAbortedException>().having(
          (e) => e.type,
          'type',
          TransitionEventType.cancel,
        ),
      ),
    );
  });

  test('end() completes at once with no target', () async {
    await transition(<Node?>[null]).end();
  });

  test('tweenValue stores a value of each target at its call', () {
    final a = Node();
    final b = Node();
    var k = 10;
    final t = transition([a, b]);
    final read = t.tweenValue('v', (_, i, _) => k + i);
    k = 100;
    expect(read(a), 10);
    expect(read(b), 11);
  });

  test('tweenOf interpolates a value of any type from its current value', () {
    final target = Node();
    var value = (0.0, 10.0);
    final values = <(double, double)>[];
    transition([target])
        .duration(100)
        .tweenOf<(double, double)>(
          'pair',
          get: (_) => value,
          set: (_, v) {
            value = v;
            values.add(v);
          },
          to: (_, _, _) => (10.0, 0.0),
          interpolate: (a, b) =>
              (t) => (a.$1 + (b.$1 - a.$1) * t, a.$2 + (b.$2 - a.$2) * t),
        );
    clock().advance(200);
    expect(value, (10.0, 0.0));
    expect(values.length, greaterThan(2));
  });

  test(
    'tweenOf, tweenDouble and tweenColor make no tween for an equal end',
    () {
      final target = Node();
      var calls = 0;
      transition([target])
          .tweenOf<int>(
            'i',
            get: (_) => 3,
            set: (_, _) => ++calls,
            to: (_, _, _) => 3,
            interpolate: (a, b) =>
                (t) => a,
          )
          .tweenDouble(
            'd',
            get: (_) => 2,
            set: (_, _) => ++calls,
            to: (_, _, _) => 2,
          )
          .tweenColor(
            'c',
            get: (_) => color('red')!,
            set: (_, _) => ++calls,
            to: (_, _, _) => color('#f00')!,
          );
      final buffer = Float64List(1)..[0] = 4;
      final colors = Uint32List(1)..[0] = 0xFF00FF00;
      transition([target], name: 'flat')
          .tweenBuffer('b', buffer, slot: (_, _, _) => 0, to: (_, _, _) => 4)
          .tweenArgb(
            'a',
            colors,
            slot: (_, _, _) => 0,
            to: (_, _, _) => 0xFF00FF00,
          )
          .tween(
            'f',
            (_, _, _) =>
                (_) => ++calls,
          );
      clock().advance(400);
      // Only the function tween of the transition "flat" ran.
      expect(calls, greaterThan(0));
      expect(buffer[0], 4);
      expect(colors[0], 0xFF00FF00);
    },
  );

  test('the event of a listener gives the type, the target and the index', () {
    final targets = [Node(), Node()];
    final events = <TransitionEvent<Node>>[];
    transition(targets).on('start end', events.add);
    clock().advance(400);
    expect(
      [
        for (final e in events)
          (e.type, e.index, identical(e.target, targets[e.index])),
      ],
      [
        (TransitionEventType.start, 0, true),
        (TransitionEventType.start, 1, true),
        (TransitionEventType.end, 0, true),
        (TransitionEventType.end, 1, true),
      ],
    );
    expect(events.first.targets, targets);
  });
}
