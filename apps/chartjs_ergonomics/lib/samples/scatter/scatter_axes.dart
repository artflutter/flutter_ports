// Original code, not ported from Chart.js: an API ergonomics sample.
// The doc comments would show in the code panels.
// ignore_for_file: public_member_api_docs

import 'package:chartjs_ergonomics/samples/scatter/data.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';

// #docregion sample
final scatterAxes = ChartConfig(
  datasets: [ScatterDataset(label: 'Group A', data: .points(heights))],
  scales: const [
    LinearAxis(
      .x,
      min: 140,
      max: 200,
      title: AxisTitle(display: true, text: ['Height (cm)']),
    ),
    LinearAxis(
      .y,
      min: 40,
      max: 100,
      title: AxisTitle(display: true, text: ['Weight (kg)']),
    ),
  ],
);
// #enddocregion sample
