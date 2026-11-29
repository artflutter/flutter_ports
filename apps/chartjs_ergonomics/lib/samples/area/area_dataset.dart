// Original code, not ported from Chart.js: an API ergonomics sample.
// The doc comments would show in the code panels.
// ignore_for_file: public_member_api_docs

import 'package:chartjs_ergonomics/samples/area/data.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';

// #docregion sample
const areaDataset = ChartConfig(
  labels: months,
  datasets: [
    LineDataset(
      label: 'Floor',
      data: .values([10, 15, 12, 18, 14, 16, 12]),
      borderColor: .constant(.solid(blue)),
    ),
    LineDataset(
      label: 'Middle',
      data: .values([30, 35, 33, 38, 36, 34, 32]),
      borderColor: .constant(.solid(purple)),
    ),
    LineDataset(
      label: 'Top',
      data: .values([50, 58, 55, 60, 57, 59, 54]),
      borderColor: .constant(.solid(teal)),
      backgroundColor: .constant(.solid(tealFill)),
      // The area goes down to the dataset at index 0.
      fill: .toDataset(0),
    ),
  ],
);
// #enddocregion sample
