// Original code, not ported from Chart.js: a replica of the ApexCharts.js demo "Monochrome Pie".
// ignore_for_file: lines_longer_than_80_chars, public_member_api_docs
// #docregion apexjs-pie-monochrome
import 'package:chartjs_docs/migrate/apexcharts/apex_kit.dart';
import 'package:chartjs_docs/migrate/apexcharts_js/apexjs_kit.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';
import 'package:material_ui/material_ui.dart';

const List<String> _days = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
];

/// theme: {monochrome: {enabled: true}}: six shades of #008FFB.
final List<Color> _colors = apexJsMonochrome(_days.length);

final ChartConfig _config = ChartConfig(
  labels: _days,
  datasets: [
    PieDataset(
      data: const [25, 15, 44, 55, 41, 17],
      backgroundColor: apexJsSlices(_colors).fill,
      hoverBackgroundColor: apexJsSlices(_colors).hover,
      borderColor: const .constant(.solid(Colors.white)),
      borderWidth: 2,
      hoverOffset: 0,
      radius: const PercentRadius(97.5),
    ),
  ],
  maintainAspectRatio: false,
  plugins: [
    // dataLabels: {formatter: (val, opts) => [name, val.toFixed(1) + '%']}
    // and plotOptions.pie.dataLabels.offset: -5.
    apexJsPieLabels(
      offset: -5,
      text: (index, percent) => [
        _days[index],
        '${percent.toStringAsFixed(1)}%',
      ],
    ),
  ],
  pluginOptions: [
    // legend: {show: false}
    const LegendOptions(display: false),
    apexJsPieTooltip(_colors),
  ],
  animation: apexAnimation,
);

class const ApexJsPieMonochrome({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Center(
    // #chart {max-width: 280px; max-height: 280px}
    child: SizedBox.square(
      dimension: 280,
      child: ChartView(
        config: _config,
        semanticLabel: 'Pie chart of six days in shades of one blue',
      ),
    ),
  );
}
// #enddocregion apexjs-pie-monochrome

void main() {
  Chart.register(registerables);
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          padding: EdgeInsets.all(12),
          child: ApexJsPieMonochrome(),
        ),
      ),
    ),
  );
}
