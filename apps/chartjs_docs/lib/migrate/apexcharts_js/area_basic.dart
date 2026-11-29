// Original code, not ported from Chart.js: a replica of the ApexCharts.js demo "Basic Area Chart".
// ignore_for_file: lines_longer_than_80_chars, public_member_api_docs
// #docregion apexjs-area-basic
import 'package:chartjs_docs/migrate/apexcharts/apex_kit.dart';
import 'package:chartjs_docs/migrate/apexcharts_js/apexjs_kit.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';
import 'package:material_ui/material_ui.dart';

// series.monthDataSeries1 of samples/assets/stock-prices.js: the prices
// and the dates of the labels.
const List<num> _prices = [
  8107.85, 8128.0, 8122.9, 8165.5, 8340.7, 8423.7, 8423.5, 8514.3, //
  8481.85, 8487.7, 8506.9, 8626.2, 8668.95, 8602.3, 8607.55, 8512.9,
  8496.25, 8600.65, 8881.1, 9340.85,
];
final List<DateTime> _dates = [
  for (final day in [13, 14, 15, 16, 17, 20, 21, 22, 23, 24, 27, 28, 29, 30])
    DateTime(2017, 11, day),
  for (final day in [1, 4, 5, 6, 7, 8]) DateTime(2017, 12, day),
];

final ChartConfig _config = ChartConfig(
  datasets: [
    // chart: {type: 'area'}: a fill to the bottom with the gradient of an
    // ApexCharts.js area, and a line of 4 px. stroke: {curve: 'straight'}.
    LineDataset(
      label: 'STOCK ABC',
      data: .points([
        for (final (i, price) in _prices.indexed)
          DataPoint.time(_dates[i], price),
      ]),
      fill: .toStart,
      backgroundColor: apexAreaFill(Apex.blue),
      borderColor: const .constant(.solid(Apex.blue)),
      borderWidth: 4,
      pointRadius: const .constant(0),
      pointHoverRadius: const .constant(0),
    ),
  ],
  maintainAspectRatio: false,
  padding: const EdgeInsets.fromLTRB(10, 0, 4, 0),
  // title and subtitle, both on the left. One series: no legend.
  pluginOptions: [
    apexJsTitle('Fundamental Analysis of Stocks'),
    const SubtitleOptions(
      display: true,
      text: ['Price Movements'],
      align: .start,
      color: .solid(Apex.text),
      font: TextStyle(fontSize: 12),
      padding: EdgeInsets.only(bottom: 12),
    ),
    const LegendOptions(display: false),
    apexTooltip(),
  ],
  interaction: const ChartInteraction(
    mode: IndexInteractionMode(),
    intersect: false,
  ),
  animation: apexAnimation,
  plugins: [apexHover, apexTooltipLook],
  scales: [
    // labels with xaxis: {type: 'datetime'}: a time axis of days.
    const TimeAxis(
      .x,
      unit: .day,
      tooltipFormat: 'dd MMM',
      displayFormats: TimeDisplayFormats(day: 'dd MMM'),
      grid: AxisGrid(
        color: .constant(.solid(apexJsGrid)),
        drawOnChartArea: false,
        tickLength: 6,
      ),
      ticks: AxisTicks(
        color: .constant(.solid(Apex.text)),
        font: .constant(TextStyle(fontSize: 12)),
        padding: 4,
        maxRotation: 0,
        autoSkipPadding: 20,
      ),
      border: AxisBorder(color: .solid(apexJsGrid)),
    ),
    // yaxis: {opposite: true}: the labels right of the plot.
    apexJsValueAxis(position: .right),
  ],
);

class const ApexJsAreaBasic({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 350,
    child: ChartView(
      config: _config,
      semanticLabel: 'Area chart of the price of a stock over 20 days',
    ),
  );
}
// #enddocregion apexjs-area-basic

void main() {
  Chart.register(registerables);
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          padding: EdgeInsets.all(12),
          child: ApexJsAreaBasic(),
        ),
      ),
    ),
  );
}
