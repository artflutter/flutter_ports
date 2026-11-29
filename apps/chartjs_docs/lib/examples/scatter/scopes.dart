// Ported from Chart.js v4.6.1 docs/charts/scatter.md (MIT, Chart.js Contributors).
// DIVERGES(chartjs): adapt-direct-colors, native Color inputs and values.
// The doc comments would show in the code panels.
// ignore_for_file: public_member_api_docs

import 'package:flutter/widgets.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';

// #docregion scatter-scopes
final scopedScatter = ChartConfig(
  // For this dataset only.
  datasets: [
    ScatterDataset(
      label: 'Scatter Dataset',
      data: .points([
        DataPoint(-10, 0),
        DataPoint(0, 10),
        DataPoint(10, 5),
        DataPoint(0.5, 5.5),
      ]),
      backgroundColor: const .constant(.solid(Color.fromRGBO(255, 99, 132, 1))),
    ),
  ],
  // For all point elements.
  elements: const ChartElements(point: PointElementStyle(radius: 8)),
  // For all scatter datasets: `options.datasets.scatter`.
  datasetDefaults: const [
    ScatterDataset(
      pointBorderColor: .constant(.solid(Color.fromRGBO(54, 162, 235, 1))),
      pointBorderWidth: 2,
    ),
  ],
);
// #enddocregion scatter-scopes

void main() {
  Chart.register(registerables);
  runApp(
    Directionality(
      textDirection: TextDirection.ltr,
      child: ColoredBox(
        color: const Color(0xFFFFFFFF),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Center(child: ChartView(config: scopedScatter)),
        ),
      ),
    ),
  );
}
