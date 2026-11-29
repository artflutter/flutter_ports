// Original code, not ported from Chart.js: an API ergonomics sample.
// The doc comments would show in the code panels.
// ignore_for_file: public_member_api_docs

import 'package:chartjs_ergonomics/samples/area/data.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';

// #docregion sample
final areaSplit = ChartConfig(
  labels: months,
  datasets: [
    LineDataset(
      label: 'Profit',
      data: const .values(profit),
      borderColor: const .constant(.solid(purple)),
      // Green above 0, red below 0.
      fill: FillTarget.toOrigin.split(
        above: const .solid(tealFill),
        below: const .solid(redFill),
      ),
    ),
  ],
);
// #enddocregion sample
