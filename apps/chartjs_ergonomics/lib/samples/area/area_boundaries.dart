// Original code, not ported from Chart.js: an API ergonomics sample.
// The doc comments would show in the code panels.
// ignore_for_file: public_member_api_docs

import 'package:chartjs_ergonomics/samples/area/data.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';

// #docregion sample
// The origin is 0, the start is the bottom of the axis, the end its top.
const areaBoundaries = ChartConfig(
  labels: months,
  datasets: [
    LineDataset(
      label: 'To start',
      data: .values(profit),
      borderColor: .constant(.solid(red)),
      backgroundColor: .constant(.solid(redFill)),
      fill: .toStart,
    ),
    LineDataset(
      label: 'To end',
      data: .values([60, 70, 75, 85, 65, 70, 80]),
      borderColor: .constant(.solid(blue)),
      backgroundColor: .constant(.solid(blueFill)),
      fill: .toEnd,
    ),
  ],
);
// #enddocregion sample
