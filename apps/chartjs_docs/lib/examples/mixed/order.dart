// Ported from Chart.js v4.6.1 docs/charts/mixed.md (MIT, Chart.js Contributors).
// DIVERGES(chartjs): adapt-direct-colors, native Color inputs and values.
// The doc comments would show in the code panels.
// ignore_for_file: public_member_api_docs

import 'package:flutter/widgets.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';

// #docregion mixed-order
const orderedChart = ChartConfig(
  labels: ['January', 'February', 'March', 'April'],
  datasets: [
    BarDataset(
      label: 'Bar Dataset',
      data: .values([10, 20, 30, 40]),
      backgroundColor: .constant(.solid(Color.fromRGBO(255, 99, 132, 1))),
      // This dataset draws below.
      order: 2,
    ),
    LineDataset(
      label: 'Line Dataset',
      data: .values([10, 10, 10, 10]),
      borderColor: .constant(.solid(Color.fromRGBO(54, 162, 235, 1))),
      borderWidth: 4,
      // This dataset draws on top.
      order: 1,
    ),
  ],
);
// #enddocregion mixed-order

void main() {
  Chart.register(registerables);
  runApp(
    const Directionality(
      textDirection: TextDirection.ltr,
      child: ColoredBox(
        color: Color(0xFFFFFFFF),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Center(child: ChartView(config: orderedChart)),
        ),
      ),
    ),
  );
}
