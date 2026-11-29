// Original code, not ported from Chart.js: an API ergonomics sample.
// The doc comments would show in the code panels.
// ignore_for_file: public_member_api_docs

import 'package:chartjs_ergonomics/samples/radar/data.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';

// #docregion sample
const radarPoints = ChartConfig(
  labels: skills,
  datasets: [
    RadarDataset(
      label: 'Alice',
      data: alice,
      borderColor: .constant(.solid(red)),
      pointBackgroundColor: .constant(.solid(white)),
      pointBorderColor: .constant(.solid(red)),
      pointBorderWidth: 2,
      pointRadius: .constant(5),
      pointStyle: .constant(RectRotPointStyle()),
    ),
  ],
);
// #enddocregion sample
