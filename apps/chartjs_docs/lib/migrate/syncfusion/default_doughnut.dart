// Original code, not ported from Chart.js: a replica of the Syncfusion demo "Default doughnut chart".
// ignore_for_file: lines_longer_than_80_chars, public_member_api_docs
// #docregion sf-default-doughnut
import 'package:chartjs_docs/migrate/syncfusion/sf_bar_kit.dart';
import 'package:chartjs_docs/migrate/syncfusion/sf_pie_kit.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';
import 'package:material_ui/material_ui.dart';

const List<(String, num)> _ocean = [
  ('Chlorine', 55),
  ('Sodium', 31),
  ('Magnesium', 7.7),
  ('Sulfur', 3.7),
  ('Calcium', 1.2),
  ('Others', 1.4),
];

/// TooltipBehavior(format: 'point.x : point.y%')
final TooltipOptions _tooltip = sfPieTooltip(
  (item) => '${_ocean[item.dataIndex].$1} : ${_ocean[item.dataIndex].$2}%',
);

class const SfDefaultDoughnut({super.key}) extends StatefulWidget {
  @override
  State<SfDefaultDoughnut> createState() => _SfDefaultDoughnutState();
}

class _SfDefaultDoughnutState() extends State<SfDefaultDoughnut> {
  /// explodeIndex: the slice that sits out from the ring.
  int _explode = 0;

  /// onPointTap: a tap on a slice explodes it.
  void _click(ChartEvent event, List<ActiveElement> hits, Chart chart) {
    if (hits.isEmpty) return;
    setState(() => _explode = hits.first.index);
  }

  ChartConfig _config({required bool wide}) => ChartConfig(
    labels: [for (final (name, _) in _ocean) name],
    datasets: [
      DoughnutDataset(
        data: [for (final (_, value) in _ocean) value],
        backgroundColor: sfSlices(_ocean.length),
        hoverBackgroundColor: sfSlices(_ocean.length),
        borderWidth: 0,
        hoverBorderWidth: 0,
        hoverOffset: 0,
        radius: const PercentRadius(80),
        // innerRadius: '50%', the default of a DoughnutSeries.
        cutout: const PercentRadius(50),
      ),
    ],
    maintainAspectRatio: false,
    padding: const EdgeInsets.all(10),
    onClick: _click,
    plugins: [
      sfExplode(_explode),
      // dataLabelMapper: '55%'. The three small slices have no room for a
      // label in the ring.
      sfPieLabels((i) => ['${_ocean[i].$2}%'], explode: _explode, minAngle: 20),
    ],
    pluginOptions: [
      sfTitle('Composition of ocean water'),
      sfPieLegend(wide: wide),
      _tooltip,
    ],
  );

  @override
  Widget build(BuildContext context) => SfPieBox(
    config: _config,
    semanticLabel: 'Doughnut chart of the composition of ocean water',
  );
}
// #enddocregion sf-default-doughnut

void main() {
  Chart.register(registerables);
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          padding: EdgeInsets.all(12),
          child: SfDefaultDoughnut(),
        ),
      ),
    ),
  );
}
