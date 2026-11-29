// Original code, not ported from Chart.js: an API ergonomics sample.
// The doc comments would show in the code panels.
// ignore_for_file: public_member_api_docs

import 'package:chartjs_ergonomics/samples/mixed/data.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';

// #docregion sample
const mixedStacked = ChartConfig(
  labels: months,
  datasets: [
    LineDataset(
      label: 'Target',
      data: .values(target),
      borderColor: .constant(.solid(blue)),
      stack: 'line',
    ),
    BarDataset(
      label: 'Sales',
      data: .values(sales),
      backgroundColor: .constant(.solid(tealFill)),
      stack: 'money',
    ),
    BarDataset(
      label: 'Costs',
      data: .values(costs),
      backgroundColor: .constant(.solid(redFill)),
      stack: 'money',
    ),
  ],
  scales: [
    CategoryAxis(.x, stacked: .on),
    LinearAxis(.y, stacked: .on),
  ],
);
// #enddocregion sample
