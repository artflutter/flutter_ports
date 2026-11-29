// Original code, not ported from Chart.js: an API ergonomics sample.
// The doc comments would show in the code panels.
// ignore_for_file: public_member_api_docs

import 'package:chartjs_ergonomics/samples/bubble/data.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';

// #docregion sample
// A bubble above y = 20 is red.
final ChartValue<ChartPaint> byHeight = .resolver((context) {
  final point = context.raw! as DataPoint;
  return (point.y! as num) > 20
      ? const ChartPaint.solid(redFill)
      : const ChartPaint.solid(blueFill);
});

final bubbleScriptable = ChartConfig(
  datasets: [
    BubbleDataset(label: 'Cities', data: cities, backgroundColor: byHeight),
  ],
);
// #enddocregion sample
