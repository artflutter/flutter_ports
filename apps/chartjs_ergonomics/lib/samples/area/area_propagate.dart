// Original code, not ported from Chart.js: an API ergonomics sample.
// The doc comments would show in the code panels.
// ignore_for_file: public_member_api_docs

import 'package:chartjs_ergonomics/samples/area/data.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';

// #docregion sample
// The middle line is hidden. With propagate: true, the top area goes on to
// the target of the hidden line: the bottom line.
const areaPropagate = ChartConfig(
  labels: months,
  datasets: [
    LineDataset(
      label: 'Bottom',
      data: .values([10, 15, 12, 18, 14, 16, 12]),
      borderColor: .constant(.solid(blue)),
    ),
    LineDataset(
      label: 'Middle',
      data: .values([30, 35, 33, 38, 36, 34, 32]),
      borderColor: .constant(.solid(purple)),
      fill: .toPrevious,
      hidden: true,
    ),
    LineDataset(
      label: 'Top',
      data: .values([50, 58, 55, 60, 57, 59, 54]),
      borderColor: .constant(.solid(teal)),
      backgroundColor: .constant(.solid(tealFill)),
      fill: .toPrevious,
    ),
  ],
  pluginOptions: [FillerOptions(propagate: true)],
);
// #enddocregion sample
