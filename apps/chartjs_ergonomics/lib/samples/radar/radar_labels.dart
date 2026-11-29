// Original code, not ported from Chart.js: an API ergonomics sample.
// The doc comments would show in the code panels.
// ignore_for_file: public_member_api_docs

import 'package:chartjs_ergonomics/samples/radar/data.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';

// #docregion sample
const radarLabels = ChartConfig(
  labels: skills,
  datasets: [RadarDataset(label: 'Alice', data: alice)],
  scales: [
    RadialLinearAxis(
      pointLabelsColor: .solid(blue),
      pointLabelsFont: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
    ),
  ],
);
// #enddocregion sample
