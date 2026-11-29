// Original code, not ported from Chart.js: a replica of the ApexCharts.js demo "Line Scatter".
// ignore_for_file: lines_longer_than_80_chars, public_member_api_docs
// #docregion apexjs-mixed-line-scatter
import 'package:chartjs_docs/migrate/apexcharts/apex_kit.dart';
import 'package:chartjs_docs/migrate/apexcharts_js/apexjs_kit.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';
import 'package:material_ui/material_ui.dart';

const List<(num, num)> _points = [
  (1, 2.14),
  (1.2, 2.19),
  (1.8, 2.43),
  (2.3, 3.8),
  (2.6, 4.14),
  (2.9, 5.4),
  (3.2, 5.8),
  (3.8, 6.04),
  (4.55, 6.77),
  (4.9, 8.1),
  (5.1, 9.4),
  (7.1, 7.14),
  (9.18, 8.4),
];

final ChartConfig _config = ChartConfig(
  datasets: [
    // type: 'scatter', markers.size: 6. The first dataset gives the type
    // of the chart: scatter, with a linear x axis.
    ScatterDataset(
      label: 'Points',
      data: .points([for (final (x, y) in _points) DataPoint(x, y)]),
      pointRadius: const .constant(6),
      pointHoverRadius: const .constant(7),
      pointBackgroundColor: apexJsSeries(Apex.blue),
      pointBorderColor: const .constant(.solid(Colors.white)),
      pointBorderWidth: 2,
    ),
    // type: 'line', markers.size: 0.
    LineDataset(
      label: 'Line',
      data: .points([for (var x = 1; x <= 10; x++) DataPoint(x, x + 1)]),
      borderColor: apexJsSeries(Apex.green),
      backgroundColor: const .constant(.solid(Apex.green)),
      borderWidth: 5,
      pointRadius: const .constant(0),
      pointHoverRadius: const .constant(0),
    ),
  ],
  maintainAspectRatio: false,
  padding: const EdgeInsets.fromLTRB(4, 8, 16, 0),
  animation: apexAnimation,
  plugins: [apexTooltipLook],
  pluginOptions: [
    // legend: {show: false}
    const LegendOptions(display: false),
    // tooltip: {shared: false, intersect: true}
    apexJsBarTooltip(),
  ],
  scales: [
    // xaxis: {type: 'numeric', min: 0, max: 12, tickAmount: 12}
    const LinearAxis(
      .x,
      min: 0,
      max: 12,
      grid: AxisGrid(
        color: .constant(.solid(apexJsGrid)),
        drawOnChartArea: false,
        tickLength: 6,
      ),
      ticks: AxisTicks(
        stepSize: 1,
        color: .constant(.solid(Apex.text)),
        font: .constant(TextStyle(fontSize: 12)),
        padding: 4,
        maxRotation: 0,
      ),
      border: AxisBorder(color: .solid(apexJsGrid)),
    ),
    apexJsValueAxis(),
  ],
);

class const ApexJsMixedLineScatter({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 350,
    child: ChartView(
      config: _config,
      semanticLabel: 'Scatter chart of points with a straight line',
    ),
  );
}
// #enddocregion apexjs-mixed-line-scatter

void main() {
  Chart.register(registerables);
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          padding: EdgeInsets.all(12),
          child: ApexJsMixedLineScatter(),
        ),
      ),
    ),
  );
}
