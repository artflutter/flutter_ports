// Original code, not ported from Chart.js: a replica of the ApexCharts.js demo "Donut with Pattern".
// ignore_for_file: lines_longer_than_80_chars, public_member_api_docs
// #docregion apexjs-pie-pattern-donut
import 'dart:ui' as ui;

import 'package:chartjs_docs/migrate/apexcharts/apex_kit.dart';
import 'package:chartjs_docs/migrate/apexcharts_js/apexjs_kit.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';
import 'package:material_ui/material_ui.dart';

const List<String> _genres = ['Comedy', 'Action', 'SciFi', 'Drama', 'Horror'];
const List<int> _series = [44, 55, 41, 17, 15];

/// A tile of 6 x 6 px of `fill.pattern` (width: 6, height: 6,
/// strokeWidth: 2) in [color]: the SVG pattern of ApexCharts.js clips each
/// stroke to its tile.
ui.Image _tile(String style, Color color) {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)..clipRect(const Rect.fromLTWH(0, 0, 6, 6));
  final paint = Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2;
  switch (style) {
    case 'verticalLines':
      canvas.drawLine(Offset.zero, const Offset(0, 6), paint..strokeWidth = 3);
    case 'horizontalLines':
      canvas.drawLine(Offset.zero, const Offset(6, 0), paint..strokeWidth = 3);
    case 'squares':
      canvas.drawRect(const Rect.fromLTWH(0, 0, 6, 6), paint);
    case 'circles':
      canvas.drawCircle(const Offset(3, 3), 3, paint);
    case 'slantedLines':
      canvas.drawLine(Offset.zero, const Offset(6, 6), paint);
  }
  return recorder.endRecording().toImageSync(6, 6);
}

/// fill: {type: 'pattern', pattern: {style: [...]}} with the colors of
/// theme: {palette: 'palette2'}.
final List<ChartPaint> _patterns = [
  for (final (i, style) in const [
    'verticalLines',
    'squares',
    'horizontalLines',
    'circles',
    'slantedLines',
  ].indexed)
    ChartPattern(_tile(style, apexJsPalette2[i])),
];

/// chart.dropShadow: {color: '#111', top: -1, left: 3, blur: 3,
/// opacity: 0.5} under the slices.
final Plugin<Object?> _dropShadow = Plugin(
  id: 'apexJsDropShadow',
  beforeDatasetsDraw: (chart, args, options) {
    (chart as Chart).ctx!
      ..save()
      ..shadowColor = const Color(0x80111111)
      ..shadowBlur = 3
      ..shadowOffsetX = 3
      ..shadowOffsetY = -1;
    return true;
  },
  afterDatasetsDraw: (chart, args, options) => (chart as Chart).ctx!.restore(),
);

/// plotOptions.pie.donut.labels: {show: true, total: {show: true,
/// showAlways: true}}: Total and the sum in the hole, or the name (in the
/// slice color) and the value of the hovered slice. The name is 16 px with
/// its baseline 10 px over the center, the value 20 px with its baseline
/// 26 px under it.
final Plugin<Object?> _innerLabels = Plugin(
  id: 'apexJsDonutLabels',
  afterDatasetsDraw: (chart, args, options) {
    final c = chart as Chart;
    final arc = c.getDatasetMeta(0).data.first;
    final active = c.getActiveElements();
    final index = active.isEmpty ? null : active.first.index;
    final total = _series.fold<int>(0, (sum, value) => sum + value);
    c.ctx!
      ..save()
      ..textAlign = TextAlign.center
      ..textBaseline = CanvasTextBaseline.alphabetic
      ..fillStyle = index == null ? Apex.text : apexJsPalette2[index]
      ..font = toFont(
        TextStyle(
          fontSize: 16,
          fontWeight: index == null ? FontWeight.w400 : FontWeight.w600,
        ),
      )
      ..fillText(index == null ? 'Total' : _genres[index], arc.x, arc.y - 10)
      ..fillStyle = Apex.text
      ..font = toFont(const TextStyle(fontSize: 20))
      ..fillText('${index == null ? total : _series[index]}', arc.x, arc.y + 26)
      ..restore();
  },
);

ChartConfig _config({required bool narrow}) => ChartConfig(
  labels: _genres,
  datasets: [
    DoughnutDataset(
      data: _series,
      backgroundColor: .indexed(_patterns),
      // states.hover.filter: 'none'
      hoverBackgroundColor: .indexed(_patterns),
      // stroke: {width: 0}
      borderWidth: 0,
      hoverBorderWidth: 0,
      hoverOffset: 0,
      // The radius of ApexCharts.js: the plot size / 2.05 - the blur.
      radius: const PercentRadius(95),
      cutout: const PercentRadius(65),
    ),
  ],
  maintainAspectRatio: false,
  plugins: [
    _dropShadow,
    // dataLabels.dropShadow: {blur: 3, opacity: 1}
    apexJsPieLabels(shadowBlur: 3, shadowAlpha: 1),
    _innerLabels,
  ],
  pluginOptions: [
    apexJsTitle('Favourite Movie Type'),
    apexJsPieLegend(narrow: narrow, names: _genres, colors: apexJsPalette2),
    apexJsPieTooltip(apexJsPalette2),
  ],
  animation: apexAnimation,
);

class const ApexJsPiePatternDonut({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => const ApexJsPieBox(
    config: _config,
    height: 310,
    semanticLabel:
        'Doughnut chart of five movie genres with patterns, and the total',
  );
}
// #enddocregion apexjs-pie-pattern-donut

void main() {
  Chart.register(registerables);
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          padding: EdgeInsets.all(12),
          child: ApexJsPiePatternDonut(),
        ),
      ),
    ),
  );
}
