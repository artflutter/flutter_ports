// Ported from Chart.js v4.6.1 docs/charts/scatter.md (MIT, Chart.js Contributors).
// DIVERGES(chartjs): adapt-direct-colors, native Color inputs and values.
// The doc comments would show in the code panels.
// ignore_for_file: public_member_api_docs

import 'package:flutter/widgets.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';

// #docregion scatter-show-line
final lineScatter = ChartConfig(
  datasets: [
    ScatterDataset(
      label: 'Scatter Dataset',
      data: .points([
        DataPoint(-10, 0),
        DataPoint(0, 10),
        DataPoint(10, 5),
        DataPoint(0.5, 5.5),
      ]),
      backgroundColor: const .constant(.solid(Color.fromRGBO(255, 99, 132, 1))),
      borderColor: const .constant(.solid(Color.fromRGBO(255, 99, 132, 1))),
      // A scatter dataset draws no line by default.
      showLine: true,
    ),
  ],
);
// #enddocregion scatter-show-line

void main() {
  Chart.register(registerables);
  runApp(
    Directionality(
      textDirection: TextDirection.ltr,
      child: ColoredBox(
        color: const Color(0xFFFFFFFF),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Center(child: ChartView(config: lineScatter)),
        ),
      ),
    ),
  );
}
