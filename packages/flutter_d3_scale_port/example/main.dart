// Original code, not ported from d3-scale: package usage example.

// Example prints scale outputs to stdout.
// ignore_for_file: avoid_print

import 'package:flutter_d3_scale_port/d3_scale.dart';

void main() {
  // 1. Continuous linear scale with nice() and tickFormat()
  final x = scaleLinear(domain: [0, 96], range: [0, 800]).nice();
  print('Linear domain: ${x.domain}'); // [0.0, 100.0]
  print('x(25) = ${x(25)}, invert(200) = ${x.invert(200)}');
  final fmt = x.tickFormat(5);
  print('Ticks: ${x.ticks(5).map(fmt).toList()}');

  // 2. UTC time scale with native DateTime
  final t = scaleUtc(
    domain: [DateTime.utc(2024), DateTime.utc(2025)],
    range: [0, 600],
  );
  print('Mid-year pixel: ${t(DateTime.utc(2024, 7))}');
  print('Invert 300px: ${t.invert(300).toIso8601String()}');

  // 3. Band scale for bar charts
  final bars = scaleBand<String>(domain: ['A', 'B', 'C', 'D'], range: [0, 400])
    ..padding = 0.2;
  print('Band B start: ${bars('B')}, width: ${bars.bandwidth}');

  // 4. Sequential and diverging scales with typed interpolators
  final heat = scaleSequential<String>(
    (u) => 'hsl(${(240 * (1 - u)).round()}, 80%, 50%)',
    domain: [0, 100],
  );
  print('Heat at 50: ${heat(50)}');
}
