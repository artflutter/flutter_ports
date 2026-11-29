// Original code, not ported from Chart.js: a replica of the Syncfusion demo "Area with empty points".
// ignore_for_file: lines_longer_than_80_chars, public_member_api_docs
// #docregion sf-empty-points-area
import 'package:chartjs_docs/migrate/syncfusion/sf_area_kit.dart';
import 'package:chartjs_docs/migrate/syncfusion/sf_bar_kit.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';
import 'package:material_ui/material_ui.dart';

/// The rates of each year from 2002: no value for 2005 and 2006.
const List<num?> _rates = [
  220000000, 340000000, 280000000, null, null, //
  250000000, 290000000, 380000000, 140000000, 310000000,
];

List<String>? _year(Scale scale, double value, int index, List<Tick> t) => [
  '${value.round()}',
];

final ChartConfig _config = ChartConfig(
  datasets: [
    // A point with no y value is an empty point: the area stops there.
    sfArea('Series 0', [
      for (final (i, rate) in _rates.indexed) DataPoint(2002 + i, rate),
    ], Sf.blue),
  ],
  maintainAspectRatio: false,
  padding: sfPadding,
  interaction: sfAreaInteraction,
  plugins: [sfTooltipLook],
  pluginOptions: [
    sfTitle('Inflation rate of US'),
    const LegendOptions(display: false),
    sfAreaTooltip(
      header: false,
      text: (item) =>
          '${sfPointX(item).round()} : ${sfCompact(sfPointY(item))}',
    ),
  ],
  scales: [
    // NumericAxis(interval: 1), no grid lines.
    const LinearAxis(
      .x,
      grid: AxisGrid(
        drawOnChartArea: false,
        color: .constant(.solid(Sf.axisLine)),
        tickLength: 5,
      ),
      ticks: AxisTicks(
        stepSize: 1,
        color: .constant(.solid(Sf.text)),
        font: .constant(sfLabelFont),
        padding: 5,
        maxRotation: 0,
        callback: _year,
      ),
      border: AxisBorder(color: ChartPaint.solid(Sf.axisLine)),
    ),
    // minimum, maximum, numberFormat: NumberFormat.compact(), title.
    sfValueAxis(
      min: 100000000,
      max: 500000000,
      callback: sfCompactTick,
      title: 'Rates',
    ),
  ],
);

class const SfEmptyPointsArea({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 320,
    child: ChartView(
      config: _config,
      semanticLabel: 'Area chart of the rates by year, with two empty points',
    ),
  );
}
// #enddocregion sf-empty-points-area

void main() {
  Chart.register(registerables);
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          padding: EdgeInsets.all(12),
          child: SfEmptyPointsArea(),
        ),
      ),
    ),
  );
}
