// Original code, not ported from Chart.js: a replica of the ApexCharts.js demo "Simple Pie Chart".
// ignore_for_file: lines_longer_than_80_chars, public_member_api_docs
// #docregion apexjs-pie-simple
import 'package:chartjs_docs/migrate/apexcharts/apex_kit.dart';
import 'package:chartjs_docs/migrate/apexcharts_js/apexjs_kit.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';
import 'package:material_ui/material_ui.dart';

const List<String> _teams = ['Team A', 'Team B', 'Team C', 'Team D', 'Team E'];

ChartConfig _config({required bool narrow}) {
  final slices = apexJsSlices(apexJsPalette);
  return ChartConfig(
    labels: _teams,
    datasets: [
      // series: [44, 55, 13, 43, 22], chart: {type: 'pie'}
      PieDataset(
        data: const [44, 55, 13, 43, 22],
        backgroundColor: slices.fill,
        hoverBackgroundColor: slices.hover,
        // stroke: {colors: ['#fff']}, 2 px wide.
        borderColor: const .constant(.solid(Colors.white)),
        borderWidth: 2,
        hoverOffset: 0,
        // The radius of ApexCharts.js: the plot size / 2.05.
        radius: const PercentRadius(97.5),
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

class const ApexJsPieSimple({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => const ApexJsPieBox(
    config: _config,
    semanticLabel: 'Pie chart of the values of five teams',
  );
}
// #enddocregion apexjs-pie-simple

void main() {
  Chart.register(registerables);
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          padding: EdgeInsets.all(12),
          child: ApexJsPieSimple(),
        ),
      ),
    ),
  );
}
