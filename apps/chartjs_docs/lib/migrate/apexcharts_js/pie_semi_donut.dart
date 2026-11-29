// Original code, not ported from Chart.js: a replica of the ApexCharts.js demo "Semi Donut".
// ignore_for_file: lines_longer_than_80_chars, public_member_api_docs
// #docregion apexjs-pie-semi-donut
import 'package:chartjs_docs/migrate/apexcharts/apex_kit.dart';
import 'package:chartjs_docs/migrate/apexcharts_js/apexjs_kit.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';
import 'package:material_ui/material_ui.dart';

ChartConfig _config({required bool narrow}) => ChartConfig(
  labels: apexJsSeriesNames(5),
  datasets: [
    DoughnutDataset(
      data: const [44, 55, 41, 17, 15],
      backgroundColor: apexJsSlices(apexJsPalette).fill,
      hoverBackgroundColor: apexJsSlices(apexJsPalette).hover,
      borderColor: const .constant(.solid(Colors.white)),
      borderWidth: 2,
      hoverOffset: 0,
      radius: const PercentRadius(97.5),
      cutout: const PercentRadius(65),
      // plotOptions.pie: {startAngle: -90, endAngle: 90}: half a ring
      // from 9 o clock to 3 o clock.
      rotation: -90,
      circumference: 180,
    ),
  ],
  maintainAspectRatio: false,
  // plotOptions.pie.offsetY: 10
  padding: const EdgeInsets.only(top: 10),
  plugins: [apexJsPieLabels()],
  pluginOptions: [
    apexJsPieLegend(narrow: narrow),
    apexJsPieTooltip(apexJsPalette),
  ],
  animation: apexAnimation,
);

class const ApexJsPieSemiDonut({super.key}) extends StatelessWidget {
  // grid.padding.bottom: -100 cuts the empty half of the circle: Chart.js
  // fits half a ring into a low chart area by itself.
  @override
  Widget build(BuildContext context) => const ApexJsPieBox(
    config: _config,
    height: 170,
    narrowHeight: 190,
    semanticLabel: 'Half doughnut chart of five series',
  );
}
// #enddocregion apexjs-pie-semi-donut

void main() {
  Chart.register(registerables);
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          padding: EdgeInsets.all(12),
          child: ApexJsPieSemiDonut(),
        ),
      ),
    ),
  );
}
