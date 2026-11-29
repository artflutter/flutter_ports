// Original code, not ported from Chart.js: a replica of the Syncfusion demo "Stacked area chart".
// ignore_for_file: lines_longer_than_80_chars, public_member_api_docs
// #docregion sf-stacked-area
import 'package:chartjs_docs/migrate/syncfusion/sf_area_kit.dart';
import 'package:chartjs_docs/migrate/syncfusion/sf_bar_kit.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';
import 'package:material_ui/material_ui.dart';

/// The sales of each year from 2000, in billions: apple, orange, pears and
/// others.
const List<(int, num, num, num, num)> _sales = [
  (2000, 0.61, 0.03, 0.48, 0.23),
  (2001, 0.81, 0.05, 0.53, 0.17),
  (2002, 0.91, 0.06, 0.57, 0.17),
  (2003, 1.00, 0.09, 0.61, 0.20),
  (2004, 1.19, 0.14, 0.63, 0.23),
  (2005, 1.47, 0.20, 0.64, 0.36),
  (2006, 1.74, 0.29, 0.66, 0.43),
  (2007, 1.98, 0.46, 0.76, 0.52),
  (2008, 1.99, 0.64, 0.77, 0.72),
  (2009, 1.70, 0.75, 0.55, 1.29),
  (2010, 1.48, 1.06, 0.54, 1.38),
  (2011, 1.38, 1.25, 0.57, 1.82),
  (2012, 1.66, 1.55, 0.61, 2.16),
  (2013, 1.66, 1.55, 0.67, 2.51),
  (2014, 1.67, 1.65, 0.67, 2.61),
];

List<DataPoint> _points(num Function((int, num, num, num, num) sale) value) => [
  for (final sale in _sales) DataPoint.time(DateTime(sale.$1), value(sale)),
];

List<String>? _billions(Scale scale, double value, int index, List<Tick> t) => [
  '${sfNumber(value)}B',
];

final ChartConfig _config = ChartConfig(
  datasets: [
    // StackedAreaSeries: the first area fills to 0, and each next area
    // fills to the stack below it. The lines are straight, so
    // FillTarget.toStacked gives the same edge as the line below.
    sfArea('Apple', _points((s) => s.$2), Sf.blue),
    sfArea('Orange', _points((s) => s.$3), Sf.purple, fill: .toStacked),
    sfArea('Pears', _points((s) => s.$4), Sf.slate, fill: .toStacked),
    sfArea('Others', _points((s) => s.$5), Sf.amber, fill: .toStacked),
  ],
  maintainAspectRatio: false,
  padding: sfPadding,
  interaction: sfAreaInteraction,
  plugins: [sfTooltipLook],
  pluginOptions: [
    sfTitle('Sales comparison of fruits in a shop'),
    sfLegend(const SfAreaIcon()),
    // TooltipBehavior(header: '', canShowMarker: false)
    sfAreaTooltip(
      header: false,
      text: (item) =>
          '${sfPointTime(item).year} : ${sfNumber(sfPointY(item))}B',
    ),
  ],
  scales: [
    sfDateAxis(unit: .year, format: 'yyyy'),
    // The stacked values: labelFormat: '{value}B'.
    const LinearAxis(
      .y,
      min: 0,
      max: 7,
      stacked: StackMode.on,
      grid: AxisGrid(
        color: .constant(.solid(Sf.grid)),
        lineWidth: .constant(0.7),
        drawTicks: false,
      ),
      ticks: AxisTicks(
        stepSize: 1,
        color: .constant(.solid(Sf.text)),
        font: .constant(sfLabelFont),
        padding: 8,
        callback: _billions,
      ),
      border: AxisBorder(display: false),
    ),
  ],
);

class const SfStackedArea({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 320,
    child: ChartView(
      config: _config,
      semanticLabel: 'Stacked area chart of the sales of four fruits',
    ),
  );
}
// #enddocregion sf-stacked-area

void main() {
  Chart.register(registerables);
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          padding: EdgeInsets.all(12),
          child: SfStackedArea(),
        ),
      ),
    ),
  );
}
