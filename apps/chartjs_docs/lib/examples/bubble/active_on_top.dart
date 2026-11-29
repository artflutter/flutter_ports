// Ported from Chart.js v4.6.1 docs/charts/bubble.md (MIT, Chart.js Contributors).
// DIVERGES(chartjs): adapt-direct-colors, native Color inputs and values.
// The doc comments would show in the code panels.
// ignore_for_file: public_member_api_docs

import 'package:flutter/widgets.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';

/// Two bubbles that overlap: the first one under the second.
final List<DataPoint> overlap = [
  DataPoint.bubble(20, 20, 30),
  DataPoint.bubble(28, 24, 30),
];

// #docregion bubble-active-on-top
ChartConfig activeBubble({required bool onTop}) => ChartConfig(
  datasets: [
    BubbleDataset(
      label: 'Overlap',
      data: overlap,
      backgroundColor: const .constant(
        .solid(Color.fromRGBO(255, 99, 132, 0.8)),
      ),
      borderColor: const .constant(.solid(Color(0xFFFFFFFF))),
      hoverBackgroundColor: const .constant(
        .solid(Color.fromRGBO(54, 162, 235, 1)),
      ),
      drawActiveElementsOnTop: onTop,
    ),
  ],
);
// #enddocregion bubble-active-on-top

void main() {
  Chart.register(registerables);
  runApp(
    Directionality(
      textDirection: TextDirection.ltr,
      child: ColoredBox(
        color: const Color(0xFFFFFFFF),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Center(child: ChartView(config: activeBubble(onTop: true))),
        ),
      ),
    ),
  );
}
