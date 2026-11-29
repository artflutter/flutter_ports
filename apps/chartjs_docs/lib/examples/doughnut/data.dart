// Ported from Chart.js v4.6.1 docs/charts/doughnut.md (MIT, Chart.js Contributors).
// DIVERGES(chartjs): adapt-direct-colors, native Color inputs and values.
// The doc comments would show in the code panels.
// ignore_for_file: public_member_api_docs

import 'package:flutter/widgets.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';

// #docregion doughnut-data
// The chart adds the values and draws the share of each value. The labels
// are the names in the legend and in the tooltip.
const dataPie = ChartConfig(
  labels: ['Red', 'Yellow', 'Blue'],
  datasets: [
    PieDataset(
      data: [10, 20, 30],
      backgroundColor: .indexed([
        .solid(Color.fromRGBO(255, 99, 132, 1)),
        .solid(Color.fromRGBO(255, 205, 86, 1)),
        .solid(Color.fromRGBO(54, 162, 235, 1)),
      ]),
    ),
  ],
);
// #enddocregion doughnut-data

void main() {
  Chart.register(registerables);
  runApp(
    const Directionality(
      textDirection: TextDirection.ltr,
      child: ColoredBox(
        color: Color(0xFFFFFFFF),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Center(child: ChartView(config: dataPie)),
        ),
      ),
    ),
  );
}
