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

// #docregion radar-data
const dataRadar = ChartConfig(
  // The labels show around the chart, one for each point.
  labels: ['Running', 'Swimming', 'Eating', 'Cycling'],
  datasets: [
    RadarDataset(data: [20, 10, 4, 2]),
  ],
);
// #enddocregion radar-data

void main() {
  Chart.register(registerables);
  runApp(
    const Directionality(
      textDirection: TextDirection.ltr,
      child: ColoredBox(
        color: Color(0xFFFFFFFF),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Center(child: ChartView(config: dataRadar)),
        ),
      ),
    ),
  );
}
