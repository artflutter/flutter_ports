// Original code, not ported from Chart.js: a replica of the ApexCharts.js demo "Multiple Y-Axis with Series Name Arrays".
// ignore_for_file: lines_longer_than_80_chars, public_member_api_docs
// #docregion apexjs-area-multi-axis
import 'package:chartjs_docs/migrate/apexcharts/apex_kit.dart';
import 'package:chartjs_docs/migrate/apexcharts_js/apexjs_kit.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';
import 'package:material_ui/material_ui.dart';

// generateDayWiseTimeSeries from 11 Feb 2017, 10 days, with the seeded
// Math.random of the demo page (seed 42).
const List<num> _broccoli = [5, 13, 16, 9, 11, 8, 20, 13, 13, 9];
const List<num> _spinach = [11, 18, 19, 14, 12, 12, 12, 13, 11, 18];
const List<num> _apples = [16, 22, 20, 6, 16, 7, 23, 14, 14, 14];
const List<num> _plums = [16, 10, 10, 35, 33, 30, 24, 30, 26, 18];

// colors: ['#00EE00', '#008800', '#FF0000', '#AA00FF']
const _vegetableColor = Color(0xFF008800);
const _fruitColor = Color(0xFFFF0000);

// yaxis[0] with seriesName: ['Broccoli', 'Spinach'], and yaxis[1] with
// seriesName: ['Plums', 'Apples'] and opposite: true.
final LinearAxis _vegetables = _axis('Vegetables', _vegetableColor, .left);
final LinearAxis _fruit = _axis('Fruit', _fruitColor, .right, grid: false);

/// A value axis with the axis line, the tick marks, the labels and the
/// title in [color]. Only the first axis draws the grid lines.
LinearAxis _axis(
  String title,
  Color color,
  ChartPosition position, {
  bool grid = true,
}) => LinearAxis(
  .y,
  position: position,
  grid: AxisGrid(
    color: const .constant(.solid(apexJsGrid)),
    drawOnChartArea: grid,
    tickColor: .constant(.solid(color)),
    tickLength: 6,
  ),
  ticks: AxisTicks(
    color: .constant(.solid(color)),
    font: const .constant(TextStyle(fontSize: 11)),
    padding: 4,
    callback: _wholeTick,
  ),
  border: AxisBorder(color: .solid(color)),
  title: AxisTitle(
    display: true,
    text: [title],
    color: .solid(color),
    font: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900),
  ),
);

/// The formatter of the labels: a whole value, else no text.
List<String>? _wholeTick(Scale scale, double value, int index, List<Tick> t) =>
    [if (value == value.roundToDouble()) '${value.toInt()}' else ''];

/// An area of `stroke: {curve: 'monotoneCubic'}` on the value axis [axis],
/// with the default gradient of ApexCharts.js.
LineDataset _area(
  String name,
  List<num> values,
  Color color,
  LinearAxis axis, {
  required double width,
  List<double>? dash,
}) => LineDataset(
  label: name,
  data: .points([
    for (final (i, value) in values.indexed)
      DataPoint.time(DateTime(2017, 2, 11 + i), value),
  ]),
  yAxis: axis,
  fill: .toStart,
  backgroundColor: apexAreaFill(color),
  borderColor: .constant(.solid(color)),
  borderWidth: width,
  borderDash: dash,
  cubicInterpolationMode: const MonotoneCubicInterpolationMode(),
  pointRadius: const .constant(0),
  pointHoverRadius: const .constant(0),
);

ChartConfig _config(ApexZoom zoom) => ChartConfig(
  datasets: [
    // stroke: {width: [4, 4, 2, 2], dashArray: [0, 0, 2, 2]}
    _area(
      'Broccoli',
      _broccoli,
      const Color(0xFF00EE00),
      _vegetables,
      width: 4,
    ),
    _area('Spinach', _spinach, _vegetableColor, _vegetables, width: 4),
    _area('Apples', _apples, _fruitColor, _fruit, width: 2, dash: const [2, 2]),
    _area(
      'Plums',
      _plums,
      const Color(0xFFAA00FF),
      _fruit,
      width: 2,
      dash: const [2, 2],
    ),
  ],
  maintainAspectRatio: false,
  padding: const EdgeInsets.fromLTRB(4, 36, 4, 0),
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
    // xaxis: {type: 'datetime'}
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
      ),
      border: AxisBorder(color: .solid(apexJsGrid)),
    ),
    _vegetables,
    _fruit,
  ],
);

class const ApexJsAreaMultiAxis({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => const ApexZoomChart(
    config: _config,
    height: 350,
    semanticLabel: 'Area chart of two vegetables and two fruits on two axes',
  );
}
// #enddocregion apexjs-area-multi-axis

void main() {
  Chart.register(registerables);
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          padding: EdgeInsets.all(12),
          child: ApexJsAreaMultiAxis(),
        ),
      ),
    ),
  );
}
