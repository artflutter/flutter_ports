// Original code, not ported from Chart.js: a replica of the ApexCharts.js demo "Gradient Donut".
// ignore_for_file: lines_longer_than_80_chars, public_member_api_docs
// #docregion apexjs-pie-gradient-donut
import 'dart:math' as math;

import 'package:chartjs_docs/migrate/apexcharts/apex_kit.dart';
import 'package:chartjs_docs/migrate/apexcharts_js/apexjs_kit.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';
import 'package:material_ui/material_ui.dart';

const List<int> _series = [44, 55, 41, 17, 15];

final List<String> _names = apexJsSeriesNames(_series.length);

/// fill: {type: 'gradient'} with the donut defaults (shade: 'light',
/// shadeIntensity: 0.35, stops: [80, 100]): a radial gradient around the
/// center, the slice color to 80 % of the radius, then 35 % lighter at the
/// edge. [lighten] is the hover filter of 15 %.
ChartValue<ChartPaint> _gradient({double lighten = 0}) => .resolver((context) {
  final index = context.dataIndex ?? 0;
  final color = Color.lerp(
    apexJsPalette[index % apexJsPalette.length],
    Colors.white,
    lighten,
  )!;
  final area = context.chart.chartArea;
  if (area == null) return ChartPaint.solid(color);
  final radius = math.min(area.width, area.height) / 2 * 0.975;
  return ChartGradient.radial(
    Offset((area.left + area.right) / 2, (area.top + area.bottom) / 2),
    radius,
    [color, color, Color.lerp(color, Colors.white, 0.35)!],
    stops: const [0, 0.8, 1],
  );
});

ChartConfig _config({required bool narrow}) => ChartConfig(
  labels: _names,
  datasets: [
    DoughnutDataset(
      data: _series,
      backgroundColor: _gradient(),
      hoverBackgroundColor: _gradient(lighten: 0.15),
      borderColor: const .constant(.solid(Colors.white)),
      borderWidth: 2,
      hoverOffset: 0,
      radius: const PercentRadius(97.5),
      cutout: const PercentRadius(65),
      // plotOptions.pie: {startAngle: -90, endAngle: 270}
      rotation: -90,
    ),
  ],
  maintainAspectRatio: false,
  // dataLabels: {enabled: false}: no label plugin.
  pluginOptions: [
    apexJsTitle('Gradient Donut with custom Start-angle'),
    // legend.formatter: val + ' - ' + the value of the series. The markers
    // keep the solid color of the slice.
    apexJsPieLegend(
      narrow: narrow,
      names: [for (final (i, name) in _names.indexed) '$name - ${_series[i]}'],
      colors: apexJsPalette,
    ),
    apexJsPieTooltip(apexJsPalette),
  ],
  animation: apexAnimation,
);

class const ApexJsPieGradientDonut({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => const ApexJsPieBox(
    config: _config,
    height: 310,
    semanticLabel:
        'Doughnut chart of five series with gradient slices, from 9 o clock',
  );
}
// #enddocregion apexjs-pie-gradient-donut

void main() {
  Chart.register(registerables);
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          padding: EdgeInsets.all(12),
          child: ApexJsPieGradientDonut(),
        ),
      ),
    ),
  );
}
