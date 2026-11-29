// Ported from Chart.js v4.6.1 docs/charts/bubble.md (MIT, Chart.js Contributors).
// DIVERGES(chartjs): adapt-direct-colors, native Color inputs and values.
// The doc comments would show in the code panels.
// ignore_for_file: public_member_api_docs

import 'package:flutter/widgets.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';

// #docregion bubble-radius
// A point with no radius takes the radius of the dataset.
final radiusBubble = ChartConfig(
  datasets: [
    BubbleDataset(
      label: 'Fixed radius',
      data: [
        DataPoint(10, 20),
        DataPoint(20, 30),
        DataPoint(30, 15),
        DataPoint(40, 25),
      ],
      radius: 12,
      backgroundColor: const .constant(
        .solid(Color.fromRGBO(255, 159, 64, 0.5)),
      ),
    ),
  ],
);
// #enddocregion bubble-radius

void main() {
  Chart.register(registerables);
  runApp(
    Directionality(
      textDirection: TextDirection.ltr,
      child: ColoredBox(
        color: const Color(0xFFFFFFFF),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Center(child: ChartView(config: radiusBubble)),
        ),
      ),
    ),
  );
}
