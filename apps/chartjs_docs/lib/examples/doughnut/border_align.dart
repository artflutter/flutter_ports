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

// #docregion doughnut-border-align
ChartConfig alignedDoughnut(ArcBorderAlign align) => ChartConfig(
  labels: colors,
  datasets: [
    DoughnutDataset(
      label: 'Votes',
      data: const [300, 50, 100],
      backgroundColor: const .indexed(fills),
      borderColor: const .constant(.solid(Color(0xFF1F2937))),
      borderWidth: 8,
      borderAlign: align,
    ),
  ],
);
// #enddocregion doughnut-border-align

void main() {
  Chart.register(registerables);
  runApp(
    Directionality(
      textDirection: TextDirection.ltr,
      child: ColoredBox(
        color: const Color(0xFFFFFFFF),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ChartView(config: alignedDoughnut(ArcBorderAlign.inner)),
          ),
        ),
      ),
    ),
  );
}
