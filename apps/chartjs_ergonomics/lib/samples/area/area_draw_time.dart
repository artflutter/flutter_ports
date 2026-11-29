// Original code, not ported from Chart.js: an API ergonomics sample.
// The doc comments would show in the code panels.
// ignore_for_file: public_member_api_docs

import 'package:chartjs_ergonomics/samples/area/data.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';

// #docregion sample
// The filler fills each area before the first dataset: no area covers a
// line.
const areaDrawTime = ChartConfig(
  labels: months,
  datasets: [
    LineDataset(
      label: 'Sales',
      data: .values(sales),
      borderColor: .constant(.solid(teal)),
      backgroundColor: .constant(.solid(teal)),
      fill: .toOrigin,
    ),
    LineDataset(
      label: 'Costs',
      data: .values(costs),
      borderColor: .constant(.solid(red)),
      backgroundColor: .constant(.solid(red)),
      fill: .toOrigin,
    ),
  ],
  pluginOptions: [FillerOptions(drawTime: .beforeDatasetsDraw)],
);
// #enddocregion sample
