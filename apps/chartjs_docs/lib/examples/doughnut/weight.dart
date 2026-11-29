// Ported from Chart.js v4.6.1 docs/charts/doughnut.md (MIT, Chart.js Contributors).
// DIVERGES(chartjs): adapt-direct-colors, native Color inputs and values.
// The doc comments would show in the code panels.
// ignore_for_file: public_member_api_docs

import 'package:flutter/widgets.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';

/// The labels of the docs chart.
const List<Object> colors = ['Red', 'Blue', 'Yellow'];

/// The colors of the docs chart.
const List<ChartPaint> fills = [
  .solid(Color.fromRGBO(255, 99, 132, 1)),
  .solid(Color.fromRGBO(54, 162, 235, 1)),
  .solid(Color.fromRGBO(255, 205, 86, 1)),
];

// #docregion doughnut-weight
// The outer ring is twice as thick as the inner ring.
const weightedDoughnut = ChartConfig(
  labels: colors,
  datasets: [
    DoughnutDataset(
      label: '2025',
      data: [300, 50, 100],
      backgroundColor: .indexed(fills),
      weight: 2,
    ),
    DoughnutDataset(
      label: '2024',
      data: [200, 120, 80],
      backgroundColor: .indexed(fills),
      weight: 1,
    ),
  ],
);
// #enddocregion doughnut-weight

void main() {
  Chart.register(registerables);
  runApp(
    const Directionality(
      textDirection: TextDirection.ltr,
      child: ColoredBox(
        color: Color(0xFFFFFFFF),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Center(child: ChartView(config: weightedDoughnut)),
        ),
      ),
    ),
  );
}
