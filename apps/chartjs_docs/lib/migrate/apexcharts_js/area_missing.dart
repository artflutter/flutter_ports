// Original code, not ported from Chart.js: a replica of the ApexCharts.js demo "Area with Missing / Null values".
// ignore_for_file: public_member_api_docs
// #docregion apexjs-area-missing
import 'dart:ui' as ui;

import 'package:chartjs_docs/migrate/apexcharts/apex_kit.dart';
import 'package:chartjs_docs/migrate/apexcharts_js/apexjs_kit.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';
import 'package:material_ui/material_ui.dart';

// The data: one value for each day from Dec 23 2017, null for no value.
const List<num?> _bytes = [
  null, 44, 31, 38, null, 32, 55, 51, 67, 22, 34, null, //
  null, 11, 4, 15, null, 9, 34, null, null, 13, null,
];

/// fill: {type: 'pattern', opacity: 0.8, pattern: {style: 'verticalLines',
/// width: 5, height: 6}}: a tile of 5 x 6 px with a vertical line, which
/// the canvas repeats.
final ui.Image _verticalLines = () {
  final recorder = ui.PictureRecorder();
  Canvas(recorder).drawRect(
    const Rect.fromLTWH(0, 0, 1, 6),
    Paint()..color = Apex.blue.withValues(alpha: 0.8),
  );
  return recorder.endRecording().toImageSync(5, 6);
}();

final ChartConfig _config = ChartConfig(
  datasets: [
    LineDataset(
      label: 'Network',
      data: .points([
        for (final (i, value) in _bytes.indexed)
          DataPoint.time(DateTime(2017, 12, 23 + i), value),
      ]),
      // A null value is a gap in the line and in the area.
      fill: .toStart,
      backgroundColor: .constant(ChartPattern(_verticalLines)),
      borderColor: const .constant(.solid(Apex.blue)),
      borderWidth: 4,
      // stroke: {curve: 'straight'}. markers: {size: 5, hover: {size: 9}}.
      pointRadius: const .constant(5),
      pointHoverRadius: const .constant(9),
      pointBackgroundColor: const .constant(.solid(Apex.blue)),
      pointBorderColor: const .constant(.solid(Colors.white)),
      pointBorderWidth: 2,
    ),
  ],
  maintainAspectRatio: false,
  padding: const EdgeInsets.fromLTRB(4, 0, 10, 0),
  // tooltip: {intersect: true, shared: false}: the point under the pointer.
  pluginOptions: [
    apexJsTitle('Network Monitoring'),
    const LegendOptions(display: false),
    apexJsBarTooltip(),
  ],
  interaction: const ChartInteraction(
    mode: NearestInteractionMode(),
    intersect: true,
  ),
  // chart.animations: {enabled: false}
  animation: ChartAnimation.none,
  plugins: [apexTooltipLook],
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
        autoSkipPadding: 20,
      ),
      border: AxisBorder(color: .solid(apexJsGrid)),
    ),
    // yaxis.title.text
    apexJsValueAxis(title: 'Bytes Received'),
  ],
);

class const ApexJsAreaMissing({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 350,
    child: ChartView(
      config: _config,
      semanticLabel: 'Area chart of the bytes received each day, with gaps',
    ),
  );
}
// #enddocregion apexjs-area-missing

void main() {
  Chart.register(registerables);
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          padding: EdgeInsets.all(12),
          child: ApexJsAreaMissing(),
        ),
      ),
    ),
  );
}
