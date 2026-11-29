// Original code, not ported from Chart.js: a replica of the Syncfusion demo "Range area chart".
// ignore_for_file: lines_longer_than_80_chars, public_member_api_docs
// #docregion sf-range-area
import 'dart:math' as math;

import 'package:chartjs_docs/migrate/syncfusion/sf_area_kit.dart';
import 'package:chartjs_docs/migrate/syncfusion/sf_bar_kit.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';
import 'package:material_ui/material_ui.dart';

/// The data of the demo: a random walk of 100 steps from 15, and the high
/// and the low value 10 apart. The demo draws new numbers at each start
/// with Random.secure. The replica takes a fixed seed.
final List<(DateTime, double, double)> _days = () {
  final random = math.Random(2000);
  var value = 15.0;
  return [
    for (var i = 0; i < 100; i++)
      (
        DateTime(2000, i + 2, i),
        value += random.nextBool() ? random.nextDouble() : -random.nextDouble(),
        value + 10,
      ),
  ];
}();

List<String>? _celsius(Scale scale, double value, int index, List<Tick> t) => [
  '${sfNumber(value)}°C',
];

/// One edge of the range: a line with no fill.
LineDataset _edge(String name, List<DataPoint> points, {FillTarget? fill}) =>
    LineDataset(
      label: name,
      data: .points(points),
      // RangeAreaSeries(opacity: 0.5): the fill between the two edges.
      fill: fill,
      backgroundColor: .constant(.solid(Sf.blue.withValues(alpha: 0.5))),
      // borderDrawMode: excludeSides: a border on the two edges only.
      borderColor: const .constant(.solid(Sf.blue)),
      borderWidth: 2,
      pointRadius: const .constant(0),
      pointHoverRadius: const .constant(0),
      pointHitRadius: const .constant(8),
      pointBackgroundColor: const .constant(.solid(Sf.blue)),
    );

final ChartConfig _config = ChartConfig(
  datasets: [
    _edge('High', [for (final d in _days) DataPoint.time(d.$1, d.$2)]),
    // The second edge fills to the first: the range between them.
    _edge('London', [
      for (final d in _days) DataPoint.time(d.$1, d.$3),
    ], fill: .toPrevious),
  ],
  maintainAspectRatio: false,
  padding: sfPadding,
  interaction: sfAreaInteraction,
  plugins: [sfTooltipLook],
  pluginOptions: [
    sfTitle('Average temperature variation'),
    // One series in the legend: London.
    LegendOptions(
      labels: LegendLabelOptions(
        usePointStyle: true,
        color: const .solid(Sf.text),
        font: const TextStyle(fontSize: 13, letterSpacing: 0.4),
        pointStyle: const SfAreaIcon(),
        filter: (item, data) => item.datasetIndex == 1,
      ),
    ),
    // TooltipBehavior(decimalPlaces: 1): the high and the low of the date.
    // The label callback below gives the two lines of the range: the point
    // of either edge gives its date.
    sfAreaTooltip(text: (item) => '').merge(
      TooltipOptions(
        callbacks: TooltipCallbacks(
          title: (tooltip, items) => const ['London'],
          label: (tooltip, item) {
            final day = _days[item.dataIndex];
            return [
              'High : ${day.$2.toStringAsFixed(1)}°C',
              'Low : ${day.$3.toStringAsFixed(1)}°C',
            ];
          },
        ),
      ),
    ),
  ],
  scales: [
    // DateTimeAxis(dateFormat: y, interval: 1, edgeLabelPlacement: shift)
    sfDateAxis(unit: .year, format: 'yyyy', shift: true),
    // labelFormat: '{value}°C', no axis line, no tick marks.
    sfValueAxis(callback: _celsius),
  ],
);

class const SfRangeArea({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 320,
    child: ChartView(
      config: _config,
      semanticLabel: 'Range area chart of the temperature in London',
    ),
  );
}
// #enddocregion sf-range-area

void main() {
  Chart.register(registerables);
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          padding: EdgeInsets.all(12),
          child: SfRangeArea(),
        ),
      ),
    ),
  );
}
