// Original code, not ported from Chart.js: a replica of the Syncfusion demo "Doughnut with rounded corners".
// ignore_for_file: lines_longer_than_80_chars, public_member_api_docs
// #docregion sf-rounded-doughnut
import 'package:chartjs_docs/migrate/syncfusion/sf_bar_kit.dart';
import 'package:chartjs_docs/migrate/syncfusion/sf_pie_kit.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';
import 'package:material_ui/material_ui.dart';

const List<String> _phases = [
  'Planning',
  'Analysis',
  'Design',
  'Development',
  'Testing & Integration',
  'Maintenance',
];

ChartConfig _config({required bool wide}) => ChartConfig(
  labels: _phases,
  datasets: [
    DoughnutDataset(
      data: [for (final _ in _phases) 10],
      backgroundColor: sfSlices(_phases.length),
      hoverBackgroundColor: sfSlices(_phases.length),
      borderWidth: 0,
      hoverBorderWidth: 0,
      hoverOffset: 0,
      radius: const PercentRadius(80),
      // innerRadius: '60%'
      cutout: const PercentRadius(60),
      // cornerStyle: CornerStyle.bothCurve: Chart.js limits a corner to half
      // the ring, so a large radius gives round ends.
      borderRadius: 100,
    ),
  ],
  maintainAspectRatio: false,
  padding: const EdgeInsets.all(10),
  // animationDuration: 0
  animation: ChartAnimation.none,
  pluginOptions: [
    sfTitle('Software development cycle'),
    sfPieLegend(wide: wide),
    const TooltipOptions(enabled: false),
  ],
);

class const SfRoundedDoughnut({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => const SfPieBox(
    config: _config,
    semanticLabel: 'Doughnut chart of six phases with round ends',
  );
}
// #enddocregion sf-rounded-doughnut

void main() {
  Chart.register(registerables);
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          padding: EdgeInsets.all(12),
          child: SfRoundedDoughnut(),
        ),
      ),
    ),
  );
}
