// Original code, not ported from Chart.js: an API ergonomics sample.
// The doc comments would show in the code panels.
// ignore_for_file: public_member_api_docs

import 'package:chartjs_ergonomics/samples/area/data.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';

// #docregion sample
const areaRadar = ChartConfig(
  labels: ['Speed', 'Range', 'Power', 'Comfort', 'Price', 'Safety'],
  datasets: [
    RadarDataset(
      label: 'Car A',
      data: [65, 59, 90, 81, 56, 55],
      borderColor: .constant(.solid(red)),
      backgroundColor: .constant(.solid(redFill)),
      // A radar dataset fills the inside of its line.
      fill: .shape,
    ),
  ],
);
// #enddocregion sample
