// Ported from Chart.js v4.6.1 docs/charts/area.md (MIT, Chart.js Contributors).
// DIVERGES(chartjs): adapt-direct-colors, native Color inputs and values.
// The doc comments would show in the code panels.
// ignore_for_file: public_member_api_docs

import 'package:flutter/widgets.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';

// #docregion area-shape
const shapeArea = ChartConfig(
  labels: ['Eating', 'Drinking', 'Sleeping', 'Designing', 'Coding', 'Cycling'],
  datasets: [
    RadarDataset(
      label: 'Shape',
      data: [65, 59, 90, 81, 56, 55],
      borderColor: .constant(.solid(Color.fromRGBO(255, 99, 132, 1))),
      backgroundColor: .constant(.solid(Color.fromRGBO(255, 99, 132, 0.4))),
      fill: .shape,
    ),
  ],
);
// #enddocregion area-shape

void main() {
  Chart.register(registerables);
  runApp(
    const Directionality(
      textDirection: TextDirection.ltr,
      child: ColoredBox(
        color: Color(0xFFFFFFFF),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Center(child: ChartView(config: shapeArea)),
        ),
      ),
    ),
  );
}
