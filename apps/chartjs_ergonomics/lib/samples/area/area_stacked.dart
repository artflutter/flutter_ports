// Original code, not ported from Chart.js: an API ergonomics sample.
// The doc comments would show in the code panels.
// ignore_for_file: public_member_api_docs

import 'package:chartjs_ergonomics/samples/area/data.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';

// #docregion sample
const areaStacked = ChartConfig(
  labels: months,
  datasets: [
    LineDataset(
      label: 'Mobile',
      data: .values([30, 35, 28, 40, 45, 42, 50]),
      borderColor: .constant(.solid(teal)),
      backgroundColor: .constant(.solid(tealFill)),
      fill: .toOrigin,
    ),
    LineDataset(
      label: 'Desktop',
      data: .values([20, 25, 22, 18, 24, 30, 26]),
      borderColor: .constant(.solid(blue)),
      backgroundColor: .constant(.solid(blueFill)),
      fill: .toStacked,
    ),
    LineDataset(
      label: 'Tablet',
      data: .values([10, 8, 12, 14, 9, 11, 15]),
      borderColor: .constant(.solid(purple)),
      backgroundColor: .constant(.solid(purpleFill)),
      fill: .toStacked,
    ),
  ],
  scales: [LinearAxis(.y, stacked: .on)],
);
// #enddocregion sample
