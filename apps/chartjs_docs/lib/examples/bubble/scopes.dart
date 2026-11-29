// Ported from Chart.js v4.6.1 docs/charts/bubble.md (MIT, Chart.js Contributors).
// DIVERGES(chartjs): adapt-direct-colors, native Color inputs and values.
// The doc comments would show in the code panels.
// ignore_for_file: public_member_api_docs

import 'package:flutter/widgets.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';

/// The bubbles of the examples: x, y and the radius in pixels.
final List<DataPoint> bubbles = [
  DataPoint.bubble(20, 30, 15),
  DataPoint.bubble(40, 10, 10),
  DataPoint.bubble(30, 22, 8),
  DataPoint.bubble(12, 18, 12),
  DataPoint.bubble(48, 26, 6),
];

// #docregion bubble-scopes
final scopedBubble = ChartConfig(
  // For this dataset only.
  datasets: [
    BubbleDataset(
      label: 'Sales',
      data: bubbles,
      backgroundColor: const .constant(
        .solid(Color.fromRGBO(75, 192, 192, 0.5)),
      ),
    ),
  ],
  // For all point elements, also the bubbles.
  elements: const ChartElements(
    point: PointElementStyle(
      borderWidth: 2,
      borderColor: .solid(Color.fromRGBO(75, 192, 192, 1)),
    ),
  ),
  // For all bubble datasets: `options.datasets.bubble`.
  datasetDefaults: const [BubbleDataset(hoverRadius: 6)],
);
// #enddocregion bubble-scopes

void main() {
  Chart.register(registerables);
  runApp(
    Directionality(
      textDirection: TextDirection.ltr,
      child: ColoredBox(
        color: const Color(0xFFFFFFFF),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Center(child: ChartView(config: scopedBubble)),
        ),
      ),
    ),
  );
}
