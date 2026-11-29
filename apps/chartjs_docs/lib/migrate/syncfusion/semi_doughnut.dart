// Original code, not ported from Chart.js: a replica of the Syncfusion demo "Semi-doughnut chart".
// ignore_for_file: lines_longer_than_80_chars, public_member_api_docs
// #docregion sf-semi-doughnut
import 'package:chartjs_docs/migrate/syncfusion/sf_bar_kit.dart';
import 'package:chartjs_docs/migrate/syncfusion/sf_pie_kit.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';
import 'package:material_ui/material_ui.dart';

const List<(String, num)> _sales = [
  ('David', 45),
  ('Steve', 15),
  ('Jack', 21),
  ('Others', 19),
];

/// The default tooltip of a circular series: point.x : point.y.
final TooltipOptions _tooltip = sfPieTooltip(
  (item) => '${_sales[item.dataIndex].$1} : ${_sales[item.dataIndex].$2}',
);

ChartConfig _config({required bool wide}) => ChartConfig(
  labels: [for (final (name, _) in _sales) name],
  datasets: [
    DoughnutDataset(
      data: [for (final (_, value) in _sales) value],
      backgroundColor: sfSlices(_sales.length),
      hoverBackgroundColor: sfSlices(_sales.length),
      borderWidth: 0,
      hoverBorderWidth: 0,
      hoverOffset: 0,
      // startAngle: 270, endAngle: 90: the upper half, from 9 o clock.
      rotation: -90,
      circumference: 180,
      // radius: '59%' of the whole circle. Chart.js fits the half ring
      // into the plot, with twice the radius: half of 59 %.
      radius: const PercentRadius(29.5),
      // innerRadius: '70%'
      cutout: const PercentRadius(70),
    ),
  ],
  maintainAspectRatio: false,
  padding: const EdgeInsets.all(10),
  plugins: [
    // dataLabelMapper: 'David 45%', labelPosition: outside.
    sfPieLabels((i) => ['${_sales[i].$1} ${_sales[i].$2}%'], outside: true),
  ],
  pluginOptions: [
    sfTitle('Sales by sales person'),
    sfPieLegend(wide: wide),
    _tooltip,
  ],
);

class const SfSemiDoughnut({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => const SfPieBox(
    config: _config,
    semanticLabel: 'Half doughnut chart of the sales of four sales persons',
  );
}
// #enddocregion sf-semi-doughnut

void main() {
  Chart.register(registerables);
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          padding: EdgeInsets.all(12),
          child: SfSemiDoughnut(),
        ),
      ),
    ),
  );
}
