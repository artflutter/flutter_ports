// Original code, not ported from Chart.js: an API ergonomics sample.
// The doc comments would show in the code panels.
// ignore_for_file: public_member_api_docs

import 'package:chartjs_ergonomics/samples/doughnut/data.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';

// #docregion sample
const doughnutColors = ChartConfig(
  labels: browsers,
  datasets: [
    DoughnutDataset(
      label: 'Visits',
      data: visits,
      backgroundColor: .indexed([
        .solid(red),
        .solid(blue),
        .solid(yellow),
        .solid(teal),
        .solid(purple),
      ]),
    ),
  ],
);
// #enddocregion sample
