// Original code, not ported from Chart.js: a replica of the ApexCharts.js demo "Simple Donut".
// ignore_for_file: lines_longer_than_80_chars, public_member_api_docs
// #docregion apexjs-pie-donut
import 'package:chartjs_docs/migrate/apexcharts/apex_kit.dart';
import 'package:chartjs_docs/migrate/apexcharts_js/apexjs_kit.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';
import 'package:material_ui/material_ui.dart';

ChartConfig _config({required bool narrow}) {
  final slices = apexJsSlices(apexJsPalette);
  return ChartConfig(
    // A chart with no labels names the slices series-1 to series-5.
    labels: apexJsSeriesNames(5),
    datasets: [
      // series: [44, 55, 41, 17, 15], chart: {type: 'donut'}
      DoughnutDataset(
        data: const [44, 55, 41, 17, 15],
        backgroundColor: slices.fill,
        hoverBackgroundColor: slices.hover,
        borderColor: const .constant(.solid(Colors.white)),
        borderWidth: 2,
        hoverOffset: 0,
        radius: const PercentRadius(97.5),
        // plotOptions.pie.donut.size: '65%'
        cutout: const PercentRadius(65),
      ),
    ],
    maintainAspectRatio: false,
    plugins: [apexJsPieLabels()],
    pluginOptions: [
      apexJsPieLegend(narrow: narrow),
      apexJsPieTooltip(apexJsPalette),
    ],
    animation: apexAnimation,
  );
}

class const ApexJsPieDonut({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => const ApexJsPieBox(
    config: _config,
    semanticLabel: 'Doughnut chart of five series',
  );
}
// #enddocregion apexjs-pie-donut

void main() {
  Chart.register(registerables);
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          padding: EdgeInsets.all(12),
          child: ApexJsPieDonut(),
        ),
      ),
    ),
  );
}
