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

// #docregion area-draw-time
ChartConfig drawTimeArea(FillerDrawTime drawTime) => ChartConfig(
  labels: months,
  datasets: const [
    LineDataset(
      label: 'Dataset 1',
      data: .values([40, -30, 60, -45, -20, 15, 50]),
      borderColor: .constant(.solid(Color.fromRGBO(255, 99, 132, 1))),
      backgroundColor: .constant(.solid(Color.fromRGBO(255, 99, 132, 1))),
      fill: .toOrigin,
    ),
    LineDataset(
      label: 'Dataset 2',
      data: .values([-20, 45, -10, 30, 55, -40, 20]),
      borderColor: .constant(.solid(Color.fromRGBO(54, 162, 235, 1))),
      backgroundColor: .constant(.solid(Color.fromRGBO(54, 162, 235, 0.5))),
      fill: .toOrigin,
    ),
  ],
  pluginOptions: [FillerOptions(drawTime: drawTime)],
);
// #enddocregion area-draw-time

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
            child: ChartView(config: drawTimeArea(.beforeDatasetDraw)),
          ),
        ),
      ),
    ),
  );
}
