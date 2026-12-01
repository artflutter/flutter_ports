// Original code, not ported from d3-axis: package example.

// Example prints computed axis layout details to stdout.
// ignore_for_file: avoid_print

import 'package:flutter_d3_axis_port/d3_axis.dart';
import 'package:flutter_d3_scale_port/d3_scale.dart';

void main() {
  final x = scaleLinear(domain: [0, 100], range: [0, 400]);
  final axis = axisBottom(x.toAxisScale())
    ..ticksCount(5)
    ..tickSizeOuter = 6;

  final layout = axis.layout();
  print('Domain path: ${layout.domainPath()}');
  for (final tick in layout.ticks) {
    print('  x=${tick.position.toStringAsFixed(1)}  label="${tick.label}"');
  }
}
