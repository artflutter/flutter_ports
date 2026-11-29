// Original code, not ported from Chart.js: a replica of the Syncfusion demo "Default area chart".
// ignore_for_file: lines_longer_than_80_chars, public_member_api_docs
// #docregion sf-default-area
import 'package:chartjs_docs/migrate/syncfusion/sf_area_kit.dart';
import 'package:chartjs_docs/migrate/syncfusion/sf_bar_kit.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';
import 'package:material_ui/material_ui.dart';

/// The sales of each year from 2000: product A and product B, in millions.
const List<(int, num, num)> _sales = [
  (2000, 4, 2.6),
  (2001, 3.0, 2.8),
  (2002, 3.8, 2.6),
  (2003, 3.4, 3),
  (2004, 3.2, 3.6),
  (2005, 3.9, 3),
];

List<DataPoint> _points(num Function((int, num, num) sale) value) => [
  for (final sale in _sales) DataPoint.time(DateTime(sale.$1), value(sale)),
];

final ChartConfig _config = ChartConfig(
  datasets: [
    // AreaSeries(opacity: 0.7): no border.
    sfArea('Product A', _points((s) => s.$2), Sf.blue, opacity: 0.7),
    sfArea(
      'Product B',
      _points((s) => s.$3),
      Sf.purple,
      opacity: 0.7,
      order: -1,
    ),
  ],
  maintainAspectRatio: false,
  padding: sfPadding,
  interaction: sfAreaInteraction,
  plugins: [sfTooltipLook],
  pluginOptions: [
    sfTitle('Average sales comparison'),
    // order: -1 draws the second series over the first: the legend keeps
    // the order of the series with reverse.
    sfLegend(const SfAreaIcon(), reverse: true),
    // The default text of the tooltip: 'x : y', with the label format.
    sfAreaTooltip(
      text: (item) =>
          '${sfPointTime(item).year} : ${sfNumber(sfPointY(item))}M',
    ),
  ],
  scales: [
    // DateTimeAxis(dateFormat: y, interval: 1, intervalType: years)
    sfDateAxis(unit: .year, format: 'yyyy', shift: true),
    // NumericAxis(labelFormat: '{value}M', interval: 1, title)
    sfValueAxis(
      min: 2,
      max: 4,
      stepSize: 1,
      callback: (scale, value, index, ticks) => ['${sfNumber(value)}M'],
      title: 'Revenue in millions',
    ),
  ],
);

class const SfDefaultArea({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 320,
    child: ChartView(
      config: _config,
      semanticLabel: 'Area chart of the sales of two products by year',
    ),
  );
}
// #enddocregion sf-default-area

void main() {
  Chart.register(registerables);
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          padding: EdgeInsets.all(12),
          child: SfDefaultArea(),
        ),
      ),
    ),
  );
}
