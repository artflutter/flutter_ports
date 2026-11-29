// Ported from Chart.js v4.6.1 docs/charts/doughnut.md (MIT, Chart.js Contributors).
// DIVERGES(chartjs): adapt-direct-colors, native Color inputs and values.
// The doc comments would show in the code panels.
// ignore_for_file: public_member_api_docs

import 'package:flutter/widgets.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';

/// The labels of the docs chart.
const List<Object> colors = ['Red', 'Blue', 'Yellow'];

/// The colors of the docs chart.
const List<ChartPaint> fills = [
  .solid(Color.fromRGBO(255, 99, 132, 1)),
  .solid(Color.fromRGBO(54, 162, 235, 1)),
  .solid(Color.fromRGBO(255, 205, 86, 1)),
];

// #docregion doughnut-cutout
// cutout: the part of the radius that the hole takes. radius: the outer
// radius.
ChartConfig cutDoughnut(RadiusLength cutout, RadiusLength radius) =>
    ChartConfig(
      labels: colors,
      datasets: [
        DoughnutDataset(
          label: 'Votes',
          data: const [300, 50, 100],
          backgroundColor: const .indexed(fills),
          cutout: cutout,
          radius: radius,
        ),
      ],
    );
// #enddocregion doughnut-cutout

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
            child: ChartView(
              config: cutDoughnut(
                const PercentRadius(25),
                const PercentRadius(100),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
