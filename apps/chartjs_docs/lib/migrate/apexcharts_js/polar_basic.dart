// Original code, not ported from Chart.js: a replica of the ApexCharts.js demo "Basic Polar Area".
// ignore_for_file: lines_longer_than_80_chars, public_member_api_docs
// #docregion apexjs-polar-basic
import 'package:chartjs_docs/migrate/apexcharts/apex_kit.dart';
import 'package:chartjs_docs/migrate/apexcharts_js/apexjs_kit.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';
import 'package:material_ui/material_ui.dart';

const List<num> _series = [14, 23, 21, 17, 15, 10, 12, 17, 21];

/// The palette repeats for the nine slices.
final List<Color> _colors = [
  for (var i = 0; i < _series.length; i++)
    apexJsPalette[i % apexJsPalette.length],
];

/// plotOptions.polarArea: rings and spokes of 1 px in #e8e8e8.
const Color _ring = Color(0xFFE8E8E8);

ChartConfig _config({required bool narrow}) => ChartConfig(
  labels: apexJsSeriesNames(_series.length),
  datasets: [
    PolarAreaDataset(
      data: _series,
      // fill: {opacity: 0.8}
      backgroundColor: .indexed([
        for (final color in _colors) .solid(color.withValues(alpha: 0.8)),
      ]),
      hoverBackgroundColor: .indexed([
        for (final color in _colors)
          .solid(Color.lerp(color, Colors.white, 0.15)!.withValues(alpha: 0.8)),
      ]),
      // stroke: {colors: ['#fff'], width: 2}
      borderColor: const .constant(.solid(Colors.white)),
      borderWidth: 2,
    ),
  ],
  maintainAspectRatio: false,
  pluginOptions: [
    apexJsPieLegend(narrow: narrow),
    apexJsPieTooltip(_colors),
  ],
  animation: apexAnimation,
  scales: const [
    RadialLinearAxis(
      grid: AxisGrid(color: .constant(.solid(_ring)), circular: true),
      // The spokes between the slices.
      angleLinesDisplay: true,
      angleLinesColor: .solid(_ring),
      // The yaxis labels: 11 px, with no box behind them.
      ticks: AxisTicks(
        color: .constant(.solid(Apex.text)),
        font: .constant(TextStyle(fontSize: 11)),
        showLabelBackdrop: false,
      ),
    ),
  ],
);

class const ApexJsPolarBasic({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => const ApexJsPieBox(
    config: _config,
    height: 300,
    semanticLabel: 'Polar area chart of nine series',
  );
}
// #enddocregion apexjs-polar-basic

void main() {
  Chart.register(registerables);
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          padding: EdgeInsets.all(12),
          child: ApexJsPolarBasic(),
        ),
      ),
    ),
  );
}
