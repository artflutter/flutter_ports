// Original code, not ported from Chart.js: an API ergonomics sample.
// The doc comments would show in the code panels.
// ignore_for_file: public_member_api_docs

import 'package:chartjs_ergonomics/samples/bubble/data.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';

// #docregion sample
final bubbleHover = ChartConfig(
  datasets: [
    BubbleDataset(
      label: 'Cities',
      data: cities,
      backgroundColor: const .constant(.solid(tealFill)),
      hoverBackgroundColor: const .constant(.solid(teal)),
      hoverBorderWidth: 3,
      // The radius that a bubble under the pointer adds.
      hoverRadius: 6,
    ),
  ],
);
// #enddocregion sample
