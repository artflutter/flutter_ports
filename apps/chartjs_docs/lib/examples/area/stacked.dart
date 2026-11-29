// Ported from Chart.js v4.6.1 docs/charts/area.md (MIT, Chart.js Contributors).
// DIVERGES(chartjs): adapt-direct-colors, native Color inputs and values.
// The doc comments would show in the code panels.
// ignore_for_file: public_member_api_docs

import 'package:flutter/widgets.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';

/// The labels of `Utils.months({count: 7})`.
const List<Object> months = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
];

// #docregion area-stacked
const stackedArea = ChartConfig(
  labels: months,
  datasets: [
    LineDataset(
      label: 'Mobile',
      data: .values([30, 35, 28, 40, 45, 42, 50]),
      borderColor: .constant(.solid(Color.fromRGBO(75, 192, 192, 1))),
      backgroundColor: .constant(.solid(Color.fromRGBO(75, 192, 192, 0.5))),
      fill: .toOrigin,
    ),
    LineDataset(
      label: 'Desktop',
      data: .values([20, 25, 22, 18, 24, 30, 26]),
      borderColor: .constant(.solid(Color.fromRGBO(54, 162, 235, 1))),
      backgroundColor: .constant(.solid(Color.fromRGBO(54, 162, 235, 0.5))),
      fill: .toStacked,
    ),
    LineDataset(
      label: 'Tablet',
      data: .values([10, 8, 12, 14, 9, 11, 15]),
      borderColor: .constant(.solid(Color.fromRGBO(255, 99, 132, 1))),
      backgroundColor: .constant(.solid(Color.fromRGBO(255, 99, 132, 0.5))),
      fill: .toStacked,
    ),
  ],
  scales: [LinearAxis(.y, stacked: StackMode.on)],
);
// #enddocregion area-stacked

void main() {
  Chart.register(registerables);
  runApp(
    const Directionality(
      textDirection: TextDirection.ltr,
      child: ColoredBox(
        color: Color(0xFFFFFFFF),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Center(child: ChartView(config: stackedArea)),
        ),
      ),
    ),
  );
}
