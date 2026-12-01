// Original code, not ported from d3-transition: the Dart twins of the cases.

import 'package:flutter_d3_color_port/d3_color.dart';
import 'package:flutter_d3_ease_port/d3_ease.dart';
import 'package:flutter_d3_timer_port/d3_timer.dart';
import 'package:flutter_d3_transition_port/d3_transition.dart';

/// `log(type, index, value)` of the generator.
typedef Log = void Function(String type, int index, [Object? value]);

/// A target of the cases, as the plain objects of the generator.
final class Item() {
  /// Creates an item.
  this;

  /// The value of the case `values`.
  double value = 10;

  /// The color of the case `values`.
  Color fill = color('steelblue')!;
}

List<Item> _items(int n) => [for (var i = 0; i < n; i++) Item()];

/// The cases of tool/reference/transition_reference.mjs, in its order. Each
/// one returns the milliseconds to run.
final Map<String, double Function(Log log)> referenceCases = {
  'stagger': (log) {
    transition(_items(4))
        .delayBy((_, i, _) => i * 30)
        .duration(120)
        .on('start', (e) => log('start', e.index))
        .on('end', (e) => log('end', e.index))
        .tween(
          't',
          (_, i, _) =>
              (t) => log('tick', i, t),
        );
    return 400;
  },
  'easeVarying': (log) {
    final eases = <EaseFunction>[
      easeLinear,
      easeQuadIn,
      easeBounceOut,
      easeBackIn.call,
      easeElasticOut.call,
      easePolyInOut.exponent(4).call,
    ];
    transition(_items(eases.length))
        .duration(100)
        .easeVarying((_, i, _) => eases[i])
        .tween(
          't',
          (_, i, _) =>
              (t) => log('tick', i, t),
        );
    return 200;
  },
  'durationBy': (log) {
    transition(_items(3))
        .durationBy((_, i, _) => i * 40 + 40)
        .on('end', (e) => log('end', e.index))
        .tween(
          't',
          (_, i, _) =>
              (t) => log('tick', i, t),
        );
    return 300;
  },
  'interruptByNewer': (log) {
    final s = _items(1);
    transition(s)
        .duration(200)
        .on('start', (e) => log('start1', e.index))
        .on('interrupt', (e) => log('interrupt1', e.index))
        .on('end', (e) => log('end1', e.index))
        .tween(
          't',
          (_, i, _) =>
              (t) => log('tick1', i, t),
        );
    timeout((_) {
      log('create2', 0);
      transition(s)
          .duration(100)
          .on('start', (e) => log('start2', e.index))
          .on('end', (e) => log('end2', e.index))
          .tween(
            't',
            (_, i, _) =>
                (t) => log('tick2', i, t),
          );
    }, 60);
    return 400;
  },
  'cancelPending': (log) {
    final s = _items(2);
    transition(s)
        .delay(100)
        .duration(50)
        .on('start', (e) => log('start1', e.index))
        .on('cancel', (e) => log('cancel1', e.index))
        .tween(
          't',
          (_, i, _) =>
              (t) => log('tick1', i, t),
        );
    transition(s)
        .duration(50)
        .on('start', (e) => log('start2', e.index))
        .on('end', (e) => log('end2', e.index))
        .tween(
          't',
          (_, i, _) =>
              (t) => log('tick2', i, t),
        );
    return 300;
  },
  'namedChannels': (log) {
    final s = _items(1);
    transition(s, name: 'x')
        .duration(90)
        .on('end', (e) => log('endX', e.index))
        .tween(
          't',
          (_, i, _) =>
              (t) => log('x', i, t),
        );
    transition(s, name: 'y')
        .delay(20)
        .duration(60)
        .ease(easeSinOut)
        .on('end', (e) => log('endY', e.index))
        .tween(
          't',
          (_, i, _) =>
              (t) => log('y', i, t),
        );
    return 300;
  },
  'chain': (log) {
    final t0 = transition(_items(2))
        .delayBy((_, i, _) => i * 10)
        .duration(80)
        .ease(easeLinear)
        .on('end', (e) => log('end0', e.index))
        .tween(
          't',
          (_, i, _) =>
              (t) => log('tick0', i, t),
        );
    final t1 = t0
        .transition()
        .duration(60)
        .ease(easeBounce)
        .on('start', (e) => log('start1', e.index))
        .on('end', (e) => log('end1', e.index))
        .tween(
          't',
          (_, i, _) =>
              (t) => log('tick1', i, t),
        );
    t1
        .transition()
        .delay(20)
        .on('start', (e) => log('start2', e.index))
        .on('end', (e) => log('end2', e.index))
        .tween(
          't',
          (_, i, _) =>
              (t) => log('tick2', i, t),
        );
    return 600;
  },
  'explicitInterrupt': (log) {
    final list = _items(2);
    transition(list)
        .duration(200)
        .on('interrupt', (e) => log('interrupt', e.index))
        .tween(
          't',
          (_, i, _) =>
              (t) => log('tick', i, t),
        );
    transition(list, name: 'other')
        .duration(150)
        .on('end', (e) => log('endOther', e.index))
        .tween(
          't',
          (_, i, _) =>
              (t) => log('other', i, t),
        );
    timeout((_) {
      log('interruptCall', 0);
      interrupt(list[0]);
    }, 70);
    return 300;
  },
  'sameFrameTakeover': (log) {
    final s = _items(1);
    transition(s)
        .duration(80)
        .on('start', (e) => log('start1', e.index))
        .on('interrupt', (e) => log('interrupt1', e.index))
        .tween(
          't',
          (_, i, _) =>
              (t) => log('tick1', i, t),
        );
    transition(s)
        .duration(80)
        .on('start', (e) => log('start2', e.index))
        .on('end', (e) => log('end2', e.index))
        .tween(
          't',
          (_, i, _) =>
              (t) => log('tick2', i, t),
        );
    return 200;
  },
  'values': (log) {
    final items = _items(2);
    items[1].fill = color('orange')!;
    transition(items)
        .duration(100)
        .ease(easeBackOut.call)
        .tweenDouble(
          'v',
          get: (item) => item.value,
          set: (item, v) {
            item.value = v;
            log('value', items.indexOf(item), v);
          },
          to: (_, i, _) => 90 + i * 10.0,
        )
        .tweenColor(
          'c',
          get: (item) => item.fill,
          set: (item, c) {
            item.fill = c;
            log('color', items.indexOf(item), c.toString());
          },
          to: (_, _, _) => color('brown')!,
        );
    return 200;
  },
  'zeroDuration': (log) {
    final s = _items(1);
    final t = transition(s).duration(0).on('end', (e) => log('end0', e.index));
    transition(s).duration(0).on('end', (e) => log('end1', e.index));
    t.transition().duration(0).on('end', (e) => log('end2', e.index));
    return 50;
  },
  'longDelay': (log) {
    transition(_items(1))
        .delay(500)
        .duration(50)
        .on('start', (e) => log('start', e.index))
        .on('end', (e) => log('end', e.index))
        .tween(
          't',
          (_, i, _) =>
              (t) => log('tick', i, t),
        );
    return 700;
  },
};

/// Runs the case [name] on the installed clock: the events in order, with
/// the time of `now()` after [start].
List<List<Object>> runCase(
  String name,
  double start,
  void Function(double milliseconds) advance,
) {
  final events = <List<Object>>[];
  void log(String type, int index, [Object? value]) {
    events.add([now() - start, type, index, ?value]);
  }

  advance(referenceCases[name]!(log));
  return events;
}
