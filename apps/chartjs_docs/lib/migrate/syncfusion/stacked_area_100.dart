// Original code, not ported from Chart.js: a replica of the Syncfusion demo "100% stacked area chart".
// ignore_for_file: lines_longer_than_80_chars, public_member_api_docs
// #docregion sf-stacked-area-100
import 'package:chartjs_docs/migrate/syncfusion/sf_area_kit.dart';
import 'package:chartjs_docs/migrate/syncfusion/sf_bar_kit.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';
import 'package:material_ui/material_ui.dart';

/// The years from 2000, and the sales of each year: apple, orange, pears
/// and others.
const List<int> _years = [
  2000, 2001, 2002, 2003, 2004, 2005, 2006, 2007, //
  2008, 2009, 2010, 2011, 2012, 2013, 2014, 2015,
];
const List<List<num>> _sales = [
  [
    0.61,
    0.81,
    0.91,
    1.00,
    1.19,
    1.47,
    1.74,
    1.98,
    1.99,
    1.70,
    1.48,
    1.38,
    1.66,
    1.66,
    1.67,
    1.98,
  ],
  [
    0.03,
    0.05,
    0.06,
    0.09,
    0.14,
    0.20,
    0.29,
    0.46,
    0.64,
    0.75,
    1.06,
    1.25,
    1.55,
    1.55,
    1.65,
    1.96,
  ],
  [
    0.48,
    0.53,
    0.57,
    0.61,
    0.63,
    0.64,
    0.66,
    0.76,
    0.77,
    0.55,
    0.54,
    0.57,
    0.61,
    0.67,
    0.67,
    0.98,
  ],
  [
    0.23,
    0.17,
    0.17,
    0.20,
    0.23,
    0.36,
    0.43,
    0.52,
    0.72,
    1.29,
    1.38,
    1.82,
    2.16,
    2.51,
    2.61,
    2.93,
  ],
];

/// StackedArea100Series: the share of the series in the total of the year,
/// in percent.
List<DataPoint> _shares(int series) => [
  for (var i = 0; i < _years.length; i++)
    DataPoint.time(
      DateTime(_years[i]),
      _sales[series][i] * 100 / _sales.fold<num>(0, (sum, s) => sum + s[i]),
    ),
];

final ChartConfig _config = ChartConfig(
  datasets: [
    sfArea('Apple', _shares(0), Sf.blue),
    sfArea('Orange', _shares(1), Sf.purple, fill: .toStacked),
    sfArea('Pears', _shares(2), Sf.slate, fill: .toStacked),
    sfArea('Others', _shares(3), Sf.amber, fill: .toStacked),
  ],
  maintainAspectRatio: false,
  padding: sfPadding,
  interaction: sfAreaInteraction,
  plugins: [sfTooltipLook],
  pluginOptions: [
    sfTitle('Sales comparison of fruits in a shop'),
    sfLegend(const SfAreaIcon()),
    // The tooltip shows the value of the data, not the share.
    sfAreaTooltip(
      header: false,
      text: (item) =>
          '${sfPointTime(item).year} : ${sfNumber(_sales[item.datasetIndex][item.dataIndex])}',
    ),
  ],
  scales: [
    sfDateAxis(unit: .year, format: 'yyyy'),
    // rangePadding: none: the axis ends at 100%.
    const LinearAxis(
      .y,
      min: 0,
      max: 100,
      stacked: StackMode.on,
      grid: AxisGrid(
        color: .constant(.solid(Sf.grid)),
        lineWidth: .constant(0.7),
        drawTicks: false,
      ),
      ticks: AxisTicks(
        stepSize: 20,
        color: .constant(.solid(Sf.text)),
        font: .constant(sfLabelFont),
        padding: 8,
        callback: sfPercentTick,
      ),
      border: AxisBorder(display: false),
    ),
  ],
);

class const SfStackedArea100({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 320,
    child: ChartView(
      config: _config,
      semanticLabel: 'Stacked area chart of the shares of four fruits',
    ),
  );
}
// #enddocregion sf-stacked-area-100

void main() {
  Chart.register(registerables);
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          padding: EdgeInsets.all(12),
          child: SfStackedArea100(),
        ),
      ),
    ),
  );
}
