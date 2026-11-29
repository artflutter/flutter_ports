// Original code, not ported from Chart.js: a replica of the ApexCharts.js demo "Donut Update".
// ignore_for_file: lines_longer_than_80_chars, public_member_api_docs
// #docregion apexjs-pie-donut-update
import 'dart:math' as math;

import 'package:chartjs_docs/migrate/apexcharts/apex_kit.dart';
import 'package:chartjs_docs/migrate/apexcharts_js/apexjs_kit.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';
import 'package:material_ui/material_ui.dart';

const List<int> _start = [44, 55, 13, 33];

/// The palette repeats for more than five slices.
List<Color> _colors(int count) => [
  for (var i = 0; i < count; i++) apexJsPalette[i % apexJsPalette.length],
];

ChartConfig _config(List<int> series, {required bool narrow}) => ChartConfig(
  labels: apexJsSeriesNames(series.length),
  datasets: [
    DoughnutDataset(
      data: series,
      backgroundColor: apexJsSlices(_colors(series.length)).fill,
      hoverBackgroundColor: apexJsSlices(_colors(series.length)).hover,
      borderColor: const .constant(.solid(Colors.white)),
      borderWidth: 2,
      hoverOffset: 0,
      radius: const PercentRadius(97.5),
      cutout: const PercentRadius(65),
    ),
  ],
  maintainAspectRatio: false,
  // dataLabels: {enabled: false}. Under 480 px: legend: {show: false}.
  pluginOptions: [
    if (narrow) const LegendOptions(display: false) else apexJsPieLegend(),
    apexJsPieTooltip(_colors(series.length)),
  ],
  animation: apexAnimation,
);

class const ApexJsPieDonutUpdate({super.key}) extends StatefulWidget {
  @override
  State<ApexJsPieDonutUpdate> createState() => _ApexJsPieDonutUpdateState();
}

class _ApexJsPieDonutUpdateState() extends State<ApexJsPieDonutUpdate> {
  final math.Random _random = math.Random();
  List<int> _series = _start;

  /// Math.floor(Math.random() * 100) + 1
  int _next() => _random.nextInt(100) + 1;

  /// chart.updateSeries(...): a new list for the config.
  void _update(List<int> series) => setState(() => _series = series);

  @override
  Widget build(BuildContext context) => Column(
    children: [
      ApexJsPieBox(
        config: ({required narrow}) => _config(_series, narrow: narrow),
        semanticLabel: 'Doughnut chart of ${_series.length} series',
      ),
      const SizedBox(height: 8),
      Wrap(
        alignment: WrapAlignment.center,
        children: [
          _Button('+ ADD', () => _update([..._series, _next()])),
          _Button(
            '- REMOVE',
            () => _update(_series.sublist(0, math.max(_series.length - 1, 0))),
          ),
          _Button(
            'RANDOMIZE',
            () => _update([for (final _ in _series) _next()]),
          ),
          _Button('RESET', () => _update(_start)),
        ],
      ),
    ],
  );
}

/// `button` of the demo page: white bold 13 px text on #20b2aa.
class const _Button(final String label, final VoidCallback onPressed)
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(2),
    child: Material(
      color: const Color(0xFF20B2AA),
      borderRadius: BorderRadius.circular(5),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(5),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    ),
  );
}
// #enddocregion apexjs-pie-donut-update

void main() {
  Chart.register(registerables);
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          padding: EdgeInsets.all(12),
          child: ApexJsPieDonutUpdate(),
        ),
      ),
    ),
  );
}
