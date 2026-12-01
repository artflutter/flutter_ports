// Original code, not ported from d3-brush: first allocation baseline.
// ignore_for_file: avoid_print

import 'dart:math' as math;

void main() {
  var selection = <List<double>>[
    [20, 20],
    [80, 80],
  ];
  var sum = 0.0;
  for (var round = 0; round < 6; round++) {
    final watch = Stopwatch()..start();
    for (var i = 0; i < 1000000; i++) {
      final dx = (i % 80).toDouble();
      selection = [
        [20, 20],
        [math.max(0, math.min(100, 80 + dx)), 80],
      ];
      sum += selection[1][0];
    }
    watch.stop();
    print('${watch.elapsedMicroseconds} us / 1000000 resize updates; $sum');
  }
}
