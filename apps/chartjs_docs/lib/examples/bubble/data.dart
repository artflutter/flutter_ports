// Ported from Chart.js v4.6.1 docs/charts/bubble.md (MIT, Chart.js Contributors).
// DIVERGES(chartjs): adapt-direct-colors, native Color inputs and values.
// The doc comments would show in the code panels.
// ignore_for_file: public_member_api_docs

import 'package:flutter/widgets.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';

// #docregion bubble-data
final dataBubble = ChartConfig(
  datasets: [
    BubbleDataset(
      label: 'Data',
      // x, y and the radius r in pixels. The chart does not scale r.
      data: [
        DataPoint.bubble(5, 12, 4),
        DataPoint.bubble(15, 8, 8),
        DataPoint.bubble(25, 18, 16),
        DataPoint.bubble(35, 10, 24),
      ],
      backgroundColor: const .constant(
        .solid(Color.fromRGBO(255, 205, 86, 0.6)),
      ),
      borderColor: const .constant(.solid(Color.fromRGBO(255, 205, 86, 1))),
    ),
  ],
);
// #enddocregion bubble-data

void main() {
  Chart.register(registerables);
  runApp(
    Directionality(
      textDirection: TextDirection.ltr,
      child: ColoredBox(
        color: const Color(0xFFFFFFFF),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Center(child: ChartView(config: dataBubble)),
        ),
      ),
    ),
  );
}
