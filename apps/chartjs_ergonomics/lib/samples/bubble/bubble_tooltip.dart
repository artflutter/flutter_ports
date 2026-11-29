// Original code, not ported from Chart.js: an API ergonomics sample.
// The doc comments would show in the code panels.
// ignore_for_file: public_member_api_docs

import 'package:chartjs_ergonomics/samples/bubble/data.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';

// #docregion sample
// The tooltip shows x, y and the radius of the bubble.
List<String> bubbleLabel(TooltipModel tooltip, TooltipItem item) {
  final point = item.raw! as DataPoint;
  return ['${item.datasetLabel}: (${point.x}, ${point.y}), r = ${point.r}'];
}

final bubbleTooltip = ChartConfig(
  datasets: [
    BubbleDataset(
      label: 'Cities',
      data: cities,
      backgroundColor: const .constant(.solid(redFill)),
    ),
  ],
  pluginOptions: const [
    TooltipOptions(callbacks: TooltipCallbacks(label: bubbleLabel)),
  ],
);
// #enddocregion sample
