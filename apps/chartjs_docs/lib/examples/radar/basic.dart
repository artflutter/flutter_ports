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

// #docregion radar-basic
const basicRadar = ChartConfig(
  labels: activities,
  datasets: [
    RadarDataset(
      label: 'My First Dataset',
      data: [65, 59, 90, 81, 56, 55, 40],
      fill: .toOrigin,
      backgroundColor: .constant(.solid(Color.fromRGBO(255, 99, 132, 0.2))),
      borderColor: .constant(.solid(red)),
      pointBackgroundColor: .constant(.solid(red)),
      pointBorderColor: .constant(.solid(white)),
      pointHoverBackgroundColor: .constant(.solid(white)),
      pointHoverBorderColor: .constant(.solid(red)),
    ),
    RadarDataset(
      label: 'My Second Dataset',
      data: [28, 48, 40, 19, 96, 27, 100],
      fill: .toOrigin,
      backgroundColor: .constant(.solid(Color.fromRGBO(54, 162, 235, 0.2))),
      borderColor: .constant(.solid(blue)),
      pointBackgroundColor: .constant(.solid(blue)),
      pointBorderColor: .constant(.solid(white)),
      pointHoverBackgroundColor: .constant(.solid(white)),
      pointHoverBorderColor: .constant(.solid(blue)),
    ),
  ],
  elements: ChartElements(line: LineElementStyle(borderWidth: 3)),
);
// #enddocregion radar-basic

void main() {
  Chart.register(registerables);
  runApp(
    const Directionality(
      textDirection: TextDirection.ltr,
      child: ColoredBox(
        color: Color(0xFFFFFFFF),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Center(child: ChartView(config: basicRadar)),
        ),
      ),
    ),
  );
}
