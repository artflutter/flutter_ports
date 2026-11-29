// Original code, not ported from Chart.js: an API ergonomics sample.
// The doc comments would show in the code panels.
// ignore_for_file: public_member_api_docs

import 'package:chartjs_ergonomics/samples/area/data.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';

// #docregion sample
const areaBetween = ChartConfig(
  labels: months,
  datasets: [
    LineDataset(
      label: 'Costs',
      data: .values(costs),
      borderColor: .constant(.solid(red)),
    ),
    LineDataset(
      label: 'Sales',
      data: .values(sales),
      borderColor: .constant(.solid(teal)),
      backgroundColor: .constant(.solid(tealFill)),
      // The area between this line and the line before it.
      fill: .toPrevious,
    ),
  ],
);
// #enddocregion sample
