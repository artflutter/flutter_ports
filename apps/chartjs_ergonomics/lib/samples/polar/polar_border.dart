// Original code, not ported from Chart.js: an API ergonomics sample.
// The doc comments would show in the code panels.
// ignore_for_file: public_member_api_docs

import 'package:chartjs_ergonomics/samples/polar/data.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';

// #docregion sample
const polarBorder = ChartConfig(
  labels: skills,
  datasets: [
    PolarAreaDataset(
      label: 'Scores',
      data: scores,
      backgroundColor: .indexed([
        .solid(red),
        .solid(teal),
        .solid(yellow),
        .solid(grey),
        .solid(blue),
      ]),
      borderColor: .constant(.solid(white)),
      borderWidth: 6,
      borderAlign: .inner,
    ),
  ],
);
// #enddocregion sample
