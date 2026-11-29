// Original code, not ported from Chart.js: a replica of the Syncfusion demo "Default pie chart".
// ignore_for_file: lines_longer_than_80_chars, public_member_api_docs
// #docregion sf-default-pie
import 'package:chartjs_docs/migrate/syncfusion/sf_bar_kit.dart';
import 'package:chartjs_docs/migrate/syncfusion/sf_pie_kit.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';
import 'package:material_ui/material_ui.dart';

const List<(String, num)> _sales = [
  ('David', 13),
  ('Steve', 24),
  ('Jack', 25),
  ('Others', 38),
];

class const SfDefaultPie({super.key}) extends StatefulWidget {
  @override
  State<SfDefaultPie> createState() => _SfDefaultPieState();
}

class _SfDefaultPieState() extends State<SfDefaultPie> {
  /// explodeIndex: the slice that sits out from the pie.
  int _explode = 0;

  /// onPointTap: a tap on a slice explodes it.
  void _click(ChartEvent event, List<ActiveElement> hits, Chart chart) {
    if (hits.isEmpty) return;
    setState(() => _explode = hits.first.index);
  }

  ChartConfig _config({required bool wide}) => ChartConfig(
    labels: [for (final (name, _) in _sales) name],
    datasets: [
      PieDataset(
        data: [for (final (_, value) in _sales) value],
        backgroundColor: sfSlices(_sales.length),
        hoverBackgroundColor: sfSlices(_sales.length),
        borderWidth: 0,
        hoverBorderWidth: 0,
        hoverOffset: 0,
        // The radius of a circular series: 80 % of the plot.
        radius: const PercentRadius(80),
        // startAngle: 90, endAngle: 90: a full circle from 3 o clock.
        rotation: 90,
      ),
    ],
    maintainAspectRatio: false,
    padding: const EdgeInsets.all(10),
    onClick: _click,
    plugins: [
      sfExplode(_explode),
      // dataLabelMapper: 'David \n 13%'
      sfPieLabels((i) => [_sales[i].$1, '${_sales[i].$2}%'], explode: _explode),
    ],
    pluginOptions: [
      sfTitle('Sales by sales person'),
      sfPieLegend(wide: wide),
      // No TooltipBehavior.
      const TooltipOptions(enabled: false),
    ],
  );

  @override
  Widget build(BuildContext context) => SfPieBox(
    config: _config,
    semanticLabel: 'Pie chart of the sales of four sales persons',
  );
}
// #enddocregion sf-default-pie

void main() {
  Chart.register(registerables);
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          padding: EdgeInsets.all(12),
          child: SfDefaultPie(),
        ),
      ),
    ),
  );
}
