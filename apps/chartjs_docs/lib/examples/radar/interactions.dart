// Ported from Chart.js v4.6.1 docs/charts/radar.md (MIT, Chart.js Contributors).
// DIVERGES(chartjs): adapt-direct-colors, native Color inputs and values.
// The doc comments would show in the code panels.
// ignore_for_file: public_member_api_docs

import 'package:flutter/widgets.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';

/// The labels of the docs chart.
const List<Object> activities = [
  'Eating',
  'Drinking',
  'Sleeping',
  'Designing',
  'Coding',
  'Cycling',
  'Running',
];

const Color red = Color.fromRGBO(255, 99, 132, 1);
const Color blue = Color.fromRGBO(54, 162, 235, 1);
const Color white = Color(0xFFFFFFFF);

// #docregion radar-interactions
const hoverRadar = ChartConfig(
  labels: activities,
  datasets: [
    RadarDataset(
      label: 'My First Dataset',
      data: [65, 59, 90, 81, 56, 55, 40],
      borderColor: .constant(.solid(red)),
      pointBackgroundColor: .constant(.solid(red)),
      pointHoverBackgroundColor: .constant(.solid(white)),
      pointHoverBorderColor: .constant(.solid(red)),
      pointHoverBorderWidth: .constant(3),
      pointHoverRadius: .constant(8),
    ),
  ],
);
// #enddocregion radar-interactions

void main() {
  Chart.register(registerables);
  runApp(
    const Directionality(
      textDirection: TextDirection.ltr,
      child: ColoredBox(
        color: Color(0xFFFFFFFF),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Center(child: ChartView(config: hoverRadar)),
        ),
      ),
    ),
  );
}
