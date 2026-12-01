// Original code, not ported from d3-transition: the example of the package.
// The example prints the values of the transition.
// ignore_for_file: avoid_print

import 'dart:typed_data';

import 'package:flutter_d3_ease_port/d3_ease.dart';
import 'package:flutter_d3_transition_port/d3_transition.dart';

/// A mark of a chart: any Dart object can be a target.
final class Bar(final int index) with TransitionTarget;

Future<void> main() async {
  final bars = [for (var i = 0; i < 4; i++) Bar(i)];
  final heights = Float64List(bars.length);

  // A staggered transition of the heights, then a chained one back to 0.
  final grow = transition(bars)
      .delayBy((_, i, _) => i * 50)
      .duration(400)
      .ease(easeBackOut.call)
      .tweenBuffer(
        'height',
        heights,
        slot: (bar, _, _) => bar.index,
        to: (bar, _, _) => 10.0 * (bar.index + 1),
      )
      .on(
        'end',
        (event) => print('bar ${event.index}: ${heights[event.index]}'),
      );

  // A chained transition is made before its parent ends.
  final shrink = grow.transition().tweenBuffer(
    'height',
    heights,
    slot: (bar, _, _) => bar.index,
    to: (_, _, _) => 0,
  );
  // `end()` adds its listeners before the transitions run.
  final grown = grow.end();
  final shrunk = shrink.end();
  await grown;
  await shrunk;
  print(heights);
}
