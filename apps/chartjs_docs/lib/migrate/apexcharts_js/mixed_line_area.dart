// Original code, not ported from Chart.js: a replica of the ApexCharts.js demo "Line Area".
// ignore_for_file: lines_longer_than_80_chars, public_member_api_docs
// #docregion apexjs-mixed-line-area
import 'package:chartjs_docs/migrate/apexcharts/apex_kit.dart';
import 'package:chartjs_docs/migrate/apexcharts_js/apexjs_kit.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';
import 'package:material_ui/material_ui.dart';

const List<num> _teamA = [44, 55, 31, 47, 31, 43, 26, 41, 31, 47, 33];
const List<num> _teamB = [55, 69, 45, 61, 43, 54, 37, 52, 44, 61, 43];

// yaxis: [{title: 'Series A'}, {opposite: true, title: 'Series B'}]
final LinearAxis _axisA = apexJsValueAxis(title: 'Series A');
final LinearAxis _axisB = apexJsValueAxis(
  title: 'Series B',
  position: .right,
  grid: false,
);

final ChartConfig _config = ChartConfig(
  labels: [for (var day = 1; day <= 11; day++) 'Dec ${'$day'.padLeft(2, '0')}'],
  datasets: [
    // type: 'area' with fill: {type: 'solid', opacity: [0.35, 1]}.
    LineDataset(
      label: 'TEAM A',
      data: const .values(_teamA),
      yAxis: _axisA,
      fill: .toStart,
      backgroundColor: .constant(.solid(Apex.blue.withValues(alpha: 0.35))),
      borderColor: apexJsSeries(Apex.blue),
      borderWidth: 5,
      // stroke: {curve: 'smooth'}, markers: {size: 0}
      tension: 0.4,
      pointRadius: const .constant(0),
      pointHoverRadius: const .constant(0),
    ),
    // type: 'line'
    apexJsLine(
      'TEAM B',
      _teamB,
      Apex.green,
      tension: 0.4,
    ).copyWith(yAxis: _axisB),
  ],
  maintainAspectRatio: false,
  padding: const EdgeInsets.fromLTRB(4, 0, 4, 0),
  // tooltip: {shared: true, intersect: false}
  interaction: const ChartInteraction(
    mode: IndexInteractionMode(),
    intersect: false,
  ),
  animation: apexAnimation,
  plugins: [apexHover, apexTooltipLook],
  pluginOptions: [
    apexJsLegend(),
    // tooltip.y.formatter: y.toFixed(0) + ' points'
    apexTooltip(value: (y) => '${y.toStringAsFixed(0)} points'),
  ],
  scales: [apexJsCategoryAxis(), _axisA, _axisB],
);

class const ApexJsMixedLineArea({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 350,
    child: ChartView(
      config: _config,
      semanticLabel: 'Area chart of team A and line chart of team B',
    ),
  );
}
// #enddocregion apexjs-mixed-line-area

void main() {
  Chart.register(registerables);
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          padding: EdgeInsets.all(12),
          child: ApexJsMixedLineArea(),
        ),
      ),
    ),
  );
}
