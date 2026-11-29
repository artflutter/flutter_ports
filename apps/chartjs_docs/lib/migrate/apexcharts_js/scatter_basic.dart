// Original code, not ported from Chart.js: a replica of the ApexCharts.js demo "Basic Scatter".
// ignore_for_file: lines_longer_than_80_chars, public_member_api_docs
// #docregion apexjs-scatter-basic
import 'package:chartjs_docs/migrate/apexcharts/apex_kit.dart';
import 'package:chartjs_docs/migrate/apexcharts_js/apexjs_kit.dart';
import 'package:flutter_chartjs_plugin_zoom_port/flutter_chartjs_plugin_zoom_port.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';
import 'package:material_ui/material_ui.dart';

const List<(num, num)> _a = [
  (16.4, 5.4),
  (21.7, 2),
  (25.4, 3),
  (19, 2),
  (10.9, 1),
  (13.6, 3.2),
  (10.9, 7.4),
  (10.9, 0),
  (10.9, 8.2),
  (16.4, 0),
  (16.4, 1.8),
  (13.6, 0.3),
  (13.6, 0),
  (29.9, 0),
  (27.1, 2.3),
  (16.4, 0),
  (13.6, 3.7),
  (10.9, 5.2),
  (16.4, 6.5),
  (10.9, 0),
  (24.5, 7.1),
  (10.9, 0),
  (8.1, 4.7),
  (19, 0),
  (21.7, 1.8),
  (27.1, 0),
  (24.5, 0),
  (27.1, 0),
  (29.9, 1.5),
  (27.1, 0.8),
  (22.1, 2),
];

const List<(num, num)> _b = [
  (36.4, 13.4),
  (1.7, 11),
  (5.4, 8),
  (9, 17),
  (1.9, 4),
  (3.6, 12.2),
  (1.9, 14.4),
  (1.9, 9),
  (1.9, 13.2),
  (1.4, 7),
  (6.4, 8.8),
  (3.6, 4.3),
  (1.6, 10),
  (9.9, 2),
  (7.1, 15),
  (1.4, 0),
  (3.6, 13.7),
  (1.9, 15.2),
  (6.4, 16.5),
  (0.9, 10),
  (4.5, 17.1),
  (10.9, 10),
  (0.1, 14.7),
  (9, 10),
  (12.7, 11.8),
  (2.1, 10),
  (2.5, 10),
  (27.1, 10),
  (2.9, 11.5),
  (7.1, 10.8),
  (2.1, 12),
];

const List<(num, num)> _c = [
  (21.7, 3),
  (23.6, 3.5),
  (24.6, 3),
  (29.9, 3),
  (21.7, 20),
  (23, 2),
  (10.9, 3),
  (28, 4),
  (27.1, 0.3),
  (16.4, 4),
  (13.6, 0),
  (19, 5),
  (22.4, 3),
  (24.5, 3),
  (32.6, 3),
  (27.1, 4),
  (29.6, 6),
  (31.6, 8),
  (21.6, 5),
  (20.9, 4),
  (22.4, 0),
  (32.6, 10.3),
  (29.7, 20.8),
  (24.5, 0.8),
  (21.4, 0),
  (21.7, 6.9),
  (28.6, 7.7),
  (15.4, 0),
  (18.1, 0),
  (33.4, 0),
  (16.4, 0),
];

/// A scatter series of ApexCharts.js: markers of 6 px radius with a white
/// border of 1 px, 2 px larger on a hover.
ScatterDataset _series(String name, List<(num, num)> points, Color color) =>
    ScatterDataset(
      label: name,
      data: .points([for (final (x, y) in points) DataPoint(x, y)]),
      backgroundColor: .constant(.solid(color)),
      pointRadius: const .constant(6),
      pointHoverRadius: const .constant(8),
      pointBackgroundColor: .constant(.solid(color)),
      pointBorderColor: const .constant(.solid(Colors.white)),
      pointBorderWidth: 1,
    );

ChartConfig _config(ApexZoom zoom) => ChartConfig(
  datasets: [
    _series('SAMPLE A', _a, Apex.blue),
    _series('SAMPLE B', _b, Apex.green),
    _series('SAMPLE C', _c, Apex.yellow),
  ],
  maintainAspectRatio: false,
  padding: const EdgeInsets.fromLTRB(4, 36, 16, 0),
  animation: apexAnimation,
  plugins: apexZoomPlugins([apexTooltipLook]),
  pluginOptions: [
    apexJsLegend(),
    // tooltip: {shared: true, intersect: false}: the nearest point.
    apexJsBarTooltip().merge(const TooltipOptions(intersect: false)),
    // chart.zoom: {enabled: true, type: 'xy'}
    zoom.options.merge(
      const ZoomPluginOptions(
        zoom: ZoomOptions(mode: Mode.xy),
        pan: PanOptions(mode: Mode.xy),
      ),
    ),
  ],
  scales: [
    // xaxis: {tickAmount: 10, labels: {formatter: val.toFixed(1)}}
    LinearAxis(
      .x,
      grid: const AxisGrid(
        color: .constant(.solid(apexJsGrid)),
        drawOnChartArea: false,
        tickLength: 6,
      ),
      ticks: AxisTicks(
        color: const .constant(.solid(Apex.text)),
        font: const .constant(TextStyle(fontSize: 12)),
        padding: 4,
        maxRotation: 0,
        maxTicksLimit: 11,
        callback: (scale, value, index, ticks) => [value.toStringAsFixed(1)],
      ),
      border: const AxisBorder(color: .solid(apexJsGrid)),
    ),
    // yaxis: {tickAmount: 7}
    apexJsValueAxis(),
  ],
);

class const ApexJsScatterBasic({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => const ApexZoomChart(
    config: _config,
    height: 350,
    semanticLabel: 'Scatter chart of three samples of points',
  );
}
// #enddocregion apexjs-scatter-basic

void main() {
  Chart.register(registerables);
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          padding: EdgeInsets.all(12),
          child: ApexJsScatterBasic(),
        ),
      ),
    ),
  );
}
