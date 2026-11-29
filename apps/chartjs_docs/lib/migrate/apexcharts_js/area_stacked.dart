// Original code, not ported from Chart.js: a replica of the ApexCharts.js demo "Stacked Area".
// ignore_for_file: lines_longer_than_80_chars, public_member_api_docs
// #docregion apexjs-area-stacked
import 'package:chartjs_docs/migrate/apexcharts/apex_kit.dart';
import 'package:chartjs_docs/migrate/apexcharts_js/apexjs_kit.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';
import 'package:material_ui/material_ui.dart';

// generateDayWiseTimeSeries from 11 Feb 2017, 20 days, with the seeded
// Math.random of the demo page (seed 42).
const List<num> _south = [
  10, 36, 47, 23, 29, 20, 59, 36, 37, 23, 15, 51, 55, 33, 22, 22, 19, 26, //
  15, 51,
];
const List<num> _north = [
  15, 19, 18, 10, 15, 11, 19, 15, 15, 14, 12, 10, 10, 20, 20, 18, 16, 18, //
  16, 13,
];
const List<num> _central = [
  12, 11, 12, 13, 12, 10, 13, 10, 12, 11, 11, 10, 15, 13, 10, 15, 12, 14, //
  11, 13,
];

/// colors: ['#008FFB', '#00E396', '#CED4DC']
const _gray = Color(0xFFCED4DC);

// An area of the stack: the first fills to the bottom, the next ones to
// the line below. fill.gradient: {opacityFrom: 0.6, opacityTo: 0.8}.
LineDataset _area(
  String name,
  List<num> values,
  Color color,
  FillTarget fill,
) => LineDataset(
  label: name,
  data: .points([
    for (final (i, value) in values.indexed)
      DataPoint.time(DateTime(2017, 2, 11 + i), value),
  ]),
  fill: fill,
  backgroundColor: apexAreaFill(color, from: 0.6, to: 0.8),
  borderColor: .constant(.solid(color)),
  borderWidth: 4,
  // stroke: {curve: 'monotoneCubic'}
  cubicInterpolationMode: const MonotoneCubicInterpolationMode(),
  pointRadius: const .constant(0),
  pointHoverRadius: const .constant(0),
);

ChartConfig _config(ApexZoom zoom) => ChartConfig(
  datasets: [
    _area('South', _south, Apex.blue, .toStart),
    _area('North', _north, Apex.green, .toPrevious),
    _area('Central', _central, _gray, .toPrevious),
  ],
  maintainAspectRatio: false,
  padding: const EdgeInsets.fromLTRB(4, 36, 10, 0),
  interaction: const ChartInteraction(
    mode: IndexInteractionMode(),
    intersect: false,
  ),
  animation: apexAnimation,
  plugins: apexZoomPlugins([apexHover, apexTooltipLook]),
  pluginOptions: [
    // legend: {position: 'top', horizontalAlign: 'left'}
    apexJsLegend(position: .top, align: .start),
    apexTooltip(),
    zoom.options,
    // ApexCharts.js draws the areas under all lines.
    const FillerOptions(drawTime: .beforeDatasetsDraw),
  ],
  scales: [
    // xaxis: {type: 'datetime'}: a time axis of days.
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
    // chart: {stacked: true}
    apexJsValueAxis(min: 0, stacked: true),
  ],
);

class const ApexJsAreaStacked({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => const ApexZoomChart(
    config: _config,
    height: 350,
    semanticLabel: 'Stacked area chart of three regions over 20 days',
  );
}
// #enddocregion apexjs-area-stacked

void main() {
  Chart.register(registerables);
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          padding: EdgeInsets.all(12),
          child: ApexJsAreaStacked(),
        ),
      ),
    ),
  );
}
