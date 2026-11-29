// Original code, not ported from Chart.js: an API ergonomics sample.
// The doc comments would show in the code panels.
// ignore_for_file: public_member_api_docs

import 'package:chartjs_ergonomics/samples/area/data.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';

// #docregion sample
// A gradient takes canvas pixels: a resolver reads the chart area.
final ChartValue<ChartPaint> fade = .resolver((context) {
  final area = context.chart.chartArea;
  if (area == null) return const ChartPaint.solid(tealFill);
  return ChartGradient.linear(
    Offset(0, area.top),
    Offset(0, area.bottom),
    const [teal, Color(0x004BC0C0)],
  );
});

final areaGradient = ChartConfig(
  labels: months,
  datasets: [
    LineDataset(
      label: 'Sales',
      data: const .values(sales),
      borderColor: const .constant(.solid(teal)),
      backgroundColor: fade,
      fill: .toOrigin,
    ),
  ],
);
// #enddocregion sample
