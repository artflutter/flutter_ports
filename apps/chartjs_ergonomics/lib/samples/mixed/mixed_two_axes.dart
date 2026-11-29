// Original code, not ported from Chart.js: an API ergonomics sample.
// The doc comments would show in the code panels.
// ignore_for_file: public_member_api_docs

import 'package:chartjs_ergonomics/samples/mixed/data.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';

// #docregion sample
const salesAxis = LinearAxis(.y);
const marginAxis = LinearAxis(
  .y,
  position: .right,
  grid: AxisGrid(drawOnChartArea: false),
);

const mixedTwoAxes = ChartConfig(
  labels: months,
  datasets: [
    BarDataset(label: 'Sales', data: .values(sales), yAxis: salesAxis),
    LineDataset(label: 'Margin %', data: .values(margin), yAxis: marginAxis),
  ],
  scales: [salesAxis, marginAxis],
);
// #enddocregion sample
