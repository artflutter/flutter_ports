// Original code, not ported from Chart.js: a replica of the Syncfusion demo "Spline area chart".
// ignore_for_file: lines_longer_than_80_chars, public_member_api_docs
// #docregion sf-spline-area
// The natural spline of the shadcn/ui replicas: SplineType.natural.
import 'package:chartjs_docs/migrate/shadcn/shadcn_kit.dart';
import 'package:chartjs_docs/migrate/syncfusion/sf_area_kit.dart';
import 'package:chartjs_docs/migrate/syncfusion/sf_bar_kit.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';
import 'package:material_ui/material_ui.dart';

/// The inflation rate of each year from 2010: India and China, in percent.
const List<(int, num, num)> _rates = [
  (2010, 10.53, 3.3),
  (2011, 9.5, 5.4),
  (2012, 10, 2.65),
  (2013, 9.4, 2.62),
  (2014, 5.8, 1.99),
  (2015, 4.9, 1.44),
  (2016, 4.5, 2),
  (2017, 3.6, 1.56),
  (2018, 3.43, 2.1),
];

List<DataPoint> _points(num Function((int, num, num) rate) value) => [
  for (final rate in _rates) DataPoint(rate.$1, value(rate)),
];

List<String>? _year(Scale scale, double value, int index, List<Tick> t) => [
  '${value.round()}',
];

final ChartConfig _config = ChartConfig(
  datasets: [
    // SplineAreaSeries(color: color.withValues(alpha: 0.6), borderColor:
    // color): a natural spline with a border of 2 px.
    sfArea(
      'India',
      _points((r) => r.$2),
      Sf.blue.withValues(alpha: 0.6),
      border: Sf.blue,
      curve: const NaturalCurve(),
    ),
    sfArea(
      'China',
      _points((r) => r.$3),
      Sf.purple.withValues(alpha: 0.6),
      border: Sf.purple,
      curve: const NaturalCurve(),
      order: -1,
    ),
  ],
  maintainAspectRatio: false,
  padding: sfPadding,
  interaction: sfAreaInteraction,
  plugins: [sfTooltipLook],
  pluginOptions: [
    sfTitle('Inflation rate'),
    // order: -1 draws the second series over the first: the legend keeps
    // the order of the series with reverse.
    sfLegend(const SfAreaIcon(), reverse: true),
    sfAreaTooltip(
      text: (item) =>
          '${sfPointX(item).round()} : ${sfNumber(sfPointY(item))}%',
    ),
  ],
  scales: [
    // NumericAxis(interval: 1, edgeLabelPlacement: shift), no grid lines.
    const LinearAxis(
      .x,
      min: 2010,
      max: 2018,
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
        align: .inner,
        callback: _year,
      ),
      border: AxisBorder(color: ChartPaint.solid(Sf.axisLine)),
    ),
    // labelFormat: '{value}%', no axis line, no tick marks.
    sfValueAxis(min: 0, max: 12, stepSize: 2, callback: sfPercentTick),
  ],
);

class const SfSplineArea({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 320,
    child: ChartView(
      config: _config,
      semanticLabel: 'Spline area chart of the inflation rate of two countries',
    ),
  );
}
// #enddocregion sf-spline-area

void main() {
  Chart.register(registerables);
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          padding: EdgeInsets.all(12),
          child: SfSplineArea(),
        ),
      ),
    ),
  );
}
