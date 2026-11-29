// Original code, not ported from Chart.js: an API ergonomics sample.
// The doc comments would show in the code panels.
// ignore_for_file: public_member_api_docs

import 'package:chartjs_ergonomics/samples/bubble/data.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';

// #docregion sample
// With false, a bubble under the pointer stays under the bubbles after it.
final bubbleActiveOnTop = ChartConfig(
  datasets: [
    BubbleDataset(
      label: 'Overlap',
      data: [DataPoint.bubble(20, 20, 30), DataPoint.bubble(28, 24, 30)],
      backgroundColor: const .constant(.solid(redFill)),
      hoverBackgroundColor: const .constant(.solid(blue)),
      drawActiveElementsOnTop: false,
    ),
  ],
);
// #enddocregion sample
