// Original code, not ported from Chart.js: an API ergonomics sample.
// The doc comments would show in the code panels.
// ignore_for_file: public_member_api_docs

import 'package:chartjs_ergonomics/samples/mixed/data.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';

// #docregion sample
const mixedColors = ChartConfig(
  labels: months,
  datasets: [
    BarDataset(
      label: 'Sales',
      data: .values(sales),
      backgroundColor: .constant(.solid(tealFill)),
      borderColor: .constant(.solid(teal)),
      borderWidth: 2,
    ),
    LineDataset(
      label: 'Target',
      data: .values(target),
      borderColor: .constant(.solid(red)),
      pointBackgroundColor: .constant(.solid(red)),
    ),
  ],
);
// #enddocregion sample
