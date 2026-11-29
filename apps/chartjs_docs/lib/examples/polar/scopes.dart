// Ported from Chart.js v4.6.1 docs/charts/polar.md (MIT, Chart.js Contributors).
// DIVERGES(chartjs): adapt-direct-colors, native Color inputs and values.
// The doc comments would show in the code panels.
// ignore_for_file: public_member_api_docs

import 'package:flutter/widgets.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';

/// The labels of the docs chart.
const List<Object> colors = ['Red', 'Green', 'Yellow', 'Grey', 'Blue'];

/// The colors of the docs chart.
const List<ChartPaint> fills = [
  .solid(Color.fromRGBO(255, 99, 132, 1)),
  .solid(Color.fromRGBO(75, 192, 192, 1)),
  .solid(Color.fromRGBO(255, 205, 86, 1)),
  .solid(Color.fromRGBO(201, 203, 207, 1)),
  .solid(Color.fromRGBO(54, 162, 235, 1)),
];

// #docregion polar-scopes
const scopedPolar = ChartConfig(
  labels: colors,
  // For this dataset only.
  datasets: [
    PolarAreaDataset(
      label: 'My First Dataset',
      data: [11, 16, 7, 3, 14],
      backgroundColor: .indexed(fills),
    ),
  ],
  // For all arc elements.
  elements: ChartElements(
    arc: ArcElementStyle(
      borderWidth: 4,
      borderColor: .solid(Color(0xFFFFFFFF)),
    ),
  ),
  // For all polar area datasets: `options.datasets.polarArea`.
  datasetDefaults: [PolarAreaDataset(spacing: 4)],
);
// #enddocregion polar-scopes

void main() {
  Chart.register(registerables);
  runApp(
    const Directionality(
      textDirection: TextDirection.ltr,
      child: ColoredBox(
        color: Color(0xFFFFFFFF),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Center(child: ChartView(config: scopedPolar)),
        ),
      ),
    ),
  );
}
