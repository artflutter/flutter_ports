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

// #docregion area-modes
const fillModes = ChartConfig(
  labels: months,
  datasets: [
    // 0: fill to the origin.
    LineDataset(
      label: 'D0',
      data: .values([10, 14, 8, 12, 9, 15, 11]),
      borderColor: .constant(.solid(Color.fromRGBO(255, 99, 132, 1))),
      backgroundColor: .constant(.solid(Color.fromRGBO(255, 99, 132, 0.5))),
      fill: .toOrigin,
    ),
    // 1: fill to dataset 3.
    LineDataset(
      label: 'D1',
      data: .values([22, 26, 20, 24, 21, 27, 23]),
      borderColor: .constant(.solid(Color.fromRGBO(255, 159, 64, 1))),
      backgroundColor: .constant(.solid(Color.fromRGBO(255, 159, 64, 0.5))),
      fill: .toRelative(2),
    ),
    // 2: fill to dataset 1.
    LineDataset(
      label: 'D2',
      data: .values([32, 36, 30, 34, 31, 37, 33]),
      borderColor: .constant(.solid(Color.fromRGBO(255, 205, 86, 1))),
      backgroundColor: .constant(.solid(Color.fromRGBO(255, 205, 86, 0.5))),
      fill: .toDataset(1),
    ),
    // 3: no fill.
    LineDataset(
      label: 'D3',
      data: .values([44, 48, 42, 46, 43, 49, 45]),
      borderColor: .constant(.solid(Color.fromRGBO(75, 192, 192, 1))),
      backgroundColor: .constant(.solid(Color.fromRGBO(75, 192, 192, 0.5))),
      fill: .none,
    ),
    // 4: fill to dataset 2.
    LineDataset(
      label: 'D4',
      data: .values([56, 60, 54, 58, 55, 61, 57]),
      borderColor: .constant(.solid(Color.fromRGBO(54, 162, 235, 1))),
      backgroundColor: .constant(.solid(Color.fromRGBO(54, 162, 235, 0.5))),
      fill: .toRelative(-2),
    ),
    // 5: fill to the axis value 25.
    LineDataset(
      label: 'D5',
      data: .values([70, 74, 68, 72, 69, 75, 71]),
      borderColor: .constant(.solid(Color.fromRGBO(153, 102, 255, 1))),
      backgroundColor: .constant(.solid(Color.fromRGBO(153, 102, 255, 0.5))),
      fill: .toValue(25),
    ),
  ],
);
// #enddocregion area-modes

void main() {
  Chart.register(registerables);
  runApp(
    const Directionality(
      textDirection: TextDirection.ltr,
      child: ColoredBox(
        color: Color(0xFFFFFFFF),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Center(child: ChartView(config: fillModes)),
        ),
      ),
    ),
  );
}
