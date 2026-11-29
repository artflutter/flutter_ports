// Original code, not ported from Chart.js: an API ergonomics sample.
// The doc comments would show in the code panels.
// ignore_for_file: public_member_api_docs

import 'package:chartjs_ergonomics/samples/scatter/data.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';

// #docregion sample
final scatterColors = ChartConfig(
  datasets: [
    ScatterDataset(
      label: 'Group A',
      data: .points(heights),
      pointRadius: const .constant(6),
      pointBackgroundColor: .resolver(
        (context) => .solid((context.dataIndex ?? 0).isEven ? red : blue),
      ),
    ),
  ],
);
// #enddocregion sample
