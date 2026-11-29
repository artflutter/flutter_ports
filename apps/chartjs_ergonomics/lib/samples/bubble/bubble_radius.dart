// Original code, not ported from Chart.js: an API ergonomics sample.
// The doc comments would show in the code panels.
// ignore_for_file: public_member_api_docs

import 'package:chartjs_ergonomics/samples/bubble/data.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';

// #docregion sample
// A point with no radius takes the radius of the dataset.
final bubbleRadius = ChartConfig(
  datasets: [
    BubbleDataset(
      label: 'Fixed radius',
      data: [DataPoint(10, 20), DataPoint(20, 30), DataPoint(30, 15)],
      radius: 12,
      backgroundColor: const .constant(.solid(blueFill)),
    ),
  ],
);
// #enddocregion sample
