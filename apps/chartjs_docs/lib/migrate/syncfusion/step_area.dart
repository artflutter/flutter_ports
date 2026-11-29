// Original code, not ported from Chart.js: a replica of the Syncfusion demo "Step area chart".
// ignore_for_file: lines_longer_than_80_chars, public_member_api_docs
// #docregion sf-step-area
import 'package:chartjs_docs/migrate/syncfusion/sf_area_kit.dart';
import 'package:chartjs_docs/migrate/syncfusion/sf_bar_kit.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';
import 'package:material_ui/material_ui.dart';

/// The temperature of each day from 1 Mar 2019: the high and the low, in
/// degrees Celsius.
const List<(int, num, num)> _days = [
  (1, 12, 9), (2, 13, 7), (3, 14, 10), (4, 12, 5), (5, 12, 4), (6, 12, 8), //
  (7, 13, 6), (8, 12, 4), (9, 15, 8), (10, 14, 7), (11, 10, 3), (12, 13, 4),
  (13, 12, 4), (14, 11, 6), (15, 14, 10), (16, 14, 9), (17, 11, 4),
  (18, 11, 2),
];

List<DataPoint> _points(num Function((int, num, num) day) value) => [
  for (final day in _days)
    DataPoint.time(DateTime(2019, 3, day.$1), value(day)),
];

List<String>? _celsius(Scale scale, double value, int index, List<Tick> t) => [
  '${sfNumber(value)}°C',
];

final ChartConfig _config = ChartConfig(
  datasets: [
    // StepAreaSeries: the line steps at each point, and the step goes up or
    // down at the next point.
    sfArea(
      'High',
      _points((d) => d.$2),
      Sf.blue.withValues(alpha: 0.6),
      border: Sf.blue,
      stepped: SteppedLine.after,
    ),
    sfArea(
      'Low',
      _points((d) => d.$3),
      Sf.purple.withValues(alpha: 0.6),
      border: Sf.purple,
      stepped: SteppedLine.after,
      order: -1,
    ),
  ],
  maintainAspectRatio: false,
  padding: sfPadding,
  interaction: sfAreaInteraction,
  plugins: [sfTooltipLook],
  pluginOptions: [
    sfTitle('Temperature variation of Paris'),
    // order: -1 draws the second series over the first: the legend keeps
    // the order of the series with reverse.
    sfLegend(const SfAreaIcon(), reverse: true),
    sfAreaTooltip(
      text: (item) =>
          '${sfPointTime(item).day} : ${sfNumber(sfPointY(item))}°C',
    ),
  ],
  scales: [
    // DateTimeAxis with no grid lines: the days.
    sfDateAxis(unit: .day, format: 'd', shift: true),
    // labelFormat: '{value}°C', interval: 2, maximum: 16.
    sfValueAxis(min: 0, max: 16, stepSize: 2, callback: _celsius),
  ],
);

class const SfStepArea({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 320,
    child: ChartView(
      config: _config,
      semanticLabel: 'Step area chart of the high and low temperatures',
    ),
  );
}
// #enddocregion sf-step-area

void main() {
  Chart.register(registerables);
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          padding: EdgeInsets.all(12),
          child: SfStepArea(),
        ),
      ),
    ),
  );
}
