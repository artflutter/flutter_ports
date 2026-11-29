// Ported from Chart.js v4.6.1 docs/charts/bubble.md (MIT, Chart.js Contributors).
// DIVERGES(chartjs): adapt-direct-colors, native Color inputs and values.
// The doc comments would show in the code panels.
// ignore_for_file: public_member_api_docs

import 'package:flutter/widgets.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';

// #docregion bubble-basic
final basicBubble = ChartConfig(
  datasets: [
    BubbleDataset(
      label: 'First Dataset',
      data: [DataPoint.bubble(20, 30, 15), DataPoint.bubble(40, 10, 10)],
      backgroundColor: const .constant(.solid(Color.fromRGBO(255, 99, 132, 1))),
    ),
  ],
);
// #enddocregion bubble-basic

void main() {
  Chart.register(registerables);
  runApp(
    Directionality(
      textDirection: TextDirection.ltr,
      child: ColoredBox(
        color: const Color(0xFFFFFFFF),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Center(child: ChartView(config: basicBubble)),
        ),
      ),
    ),
  );
}
