// Original code, not ported from d3-transition: a random twin scenario.
// scenario_baseline.dart is this file with the import of the frozen first
// port; twin_sync_test.dart keeps the two files equal.

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_d3_color_port/d3_color.dart';
import 'package:flutter_d3_ease_port/d3_ease.dart';
import 'package:flutter_d3_timer_port/d3_timer.dart';
import 'package:flutter_d3_transition_port/d3_transition.dart';

final class _Mark() with TransitionTarget {
  double x = 0;
  Color fill = color('gray')!;
}

final class _Plain() {
  double x = 0;
}

final List<EaseFunction> _eases = [
  easeLinear,
  easeCubic,
  easeBounce,
  easeBackOut.call,
  easeElasticIn.call,
  easeExpInOut,
];

/// Runs the scenario [seed]: random transitions, chains, interrupts and
/// tweens of each kind on the installed clock. Returns the trace: each
/// event, each tween value and the buffers after each frame.
List<String> runScenario(int seed, void Function(double ms) advance) {
  final random = math.Random(seed);
  final trace = <String>[];
  final n = 3 + random.nextInt(6);
  final marks = [for (var i = 0; i < n; i++) _Mark()];
  final plains = [for (var i = 0; i < n; i++) _Plain()];
  final xs = Float64List(n);
  final fills = Uint32List(n);
  final names = [null, 'a', 'b'];

  void listen<T>(D3Transition<T> t, String label) {
    for (final type in const ['start', 'end', 'interrupt', 'cancel']) {
      t.on('$type.trace', (e) => trace.add('${now()} $label $type ${e.index}'));
    }
  }

  void make(int k) {
    final name = names[random.nextInt(names.length)];
    final ease = _eases[random.nextInt(_eases.length)];
    final stagger = random.nextInt(40).toDouble();
    final duration = random.nextInt(200).toDouble();
    final delay = random.nextInt(3) == 0 ? 400.0 : 0.0;
    final label = 't$k${name ?? ''}';
    switch (random.nextInt(3)) {
      case 0:
        final t = transition(marks, name: name)
            .delayBy((_, i, _) => delay + i * stagger)
            .duration(duration)
            .ease(ease)
            .tweenBuffer(
              'x',
              xs,
              slot: (_, i, _) => i,
              to: (_, i, _) => random.nextDouble() * 100,
            )
            .tween(
              'f',
              (m, i, _) =>
                  (t) => trace.add('${now()} $label f $i $t'),
            )
            .tweenArgb(
              'fill',
              fills,
              slot: (_, i, _) => i,
              to: (_, _, _) => random.nextInt(0x100000000),
            )
            .tweenDouble(
              'mx',
              get: (m) => m.x,
              set: (m, v) => m.x = v,
              to: (_, i, _) => i * 3.0,
            );
        listen(t, label);
        if (random.nextBool()) {
          final c = t
              .transition()
              .tweenBuffer('x', xs, slot: (_, i, _) => i, to: (_, _, _) => -1)
              .tweenColor(
                'c',
                get: (m) => m.fill,
                set: (m, c) {
                  m.fill = c;
                  trace.add('${now()} $label c $c');
                },
                to: (_, i, _) => i.isEven ? color('orange')! : color('teal')!,
              );
          listen(c, '${label}c');
        }
      case 1:
        final t = transition(plains, name: name)
            .delay(delay)
            .durationBy((_, i, _) => duration + i * 10)
            .easeVarying((_, i, _) => _eases[i % _eases.length])
            .tween(
              'g',
              (p, i, _) =>
                  i == 1 ? null : (t) => trace.add('${now()} $label g $i $t'),
            );
        listen(t, label);
      default:
        final t = transition(marks, name: name)
            .duration(duration)
            .tweenBuffer(
              'x',
              xs,
              slot: (_, i, _) => (i * 7) % n,
              to: (_, i, _) => i.toDouble(),
            )
            .tweenArgb(
              'fill',
              fills,
              slot: (_, i, _) => i,
              to: (_, i, _) => 0x7F102030 + i * 0x01030507,
            );
        listen(t, label);
    }
  }

  for (var k = 0; k < 4; k++) {
    make(k);
  }
  var created = 4;
  for (var frame = 0; frame < 60; frame++) {
    advance(random.nextInt(25).toDouble());
    trace.add('${now()} xs ${xs.join(',')} fills ${fills.join(',')}');
    switch (random.nextInt(12)) {
      case 0:
        make(created++);
      case 1:
        interrupt(marks[random.nextInt(n)], names[random.nextInt(3)]);
      case 2:
        interruptAll(plains, names[random.nextInt(3)]);
      case 3:
        final target = marks[random.nextInt(n)];
        final a = active(target, names[random.nextInt(3)]);
        trace.add('${now()} active ${a?.id != null}');
      default:
    }
  }
  advance(2000);
  trace.add('${now()} xs ${xs.join(',')} fills ${fills.join(',')}');
  return trace;
}
