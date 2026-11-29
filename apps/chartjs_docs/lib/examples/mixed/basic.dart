// Ported from Chart.js v4.6.1 docs/charts/mixed.md (MIT, Chart.js Contributors).
// DIVERGES(chartjs): adapt-direct-colors, native Color inputs and values.
// The doc comments would show in the code panels.
// ignore_for_file: public_member_api_docs

import 'package:flutter/widgets.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';

// #docregion mixed-basic
const mixedChart = ChartConfig(
  labels: ['January', 'February', 'March', 'April'],
  datasets: [
    // The first dataset gives the type of the chart: a bar chart.
    BarDataset(
      label: 'Bar Dataset',
      data: .values([10, 20, 30, 40]),
      borderColor: .constant(.solid(Color.fromRGBO(255, 99, 132, 1))),
      backgroundColor: .constant(.solid(Color.fromRGBO(255, 99, 132, 0.2))),
    ),
    LineDataset(
      label: 'Line Dataset',
      data: .values([50, 50, 50, 50]),
      borderColor: .constant(.solid(Color.fromRGBO(54, 162, 235, 1))),
    ),
  ],
  scales: [LinearAxis(.y, beginAtZero: true)],
);
// #enddocregion mixed-basic

void main() {
  Chart.register(registerables);
  runApp(
    const Directionality(
      textDirection: TextDirection.ltr,
      child: ColoredBox(
        color: Color(0xFFFFFFFF),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Center(child: ChartView(config: mixedChart)),
        ),
      ),
    ),
  );
}
