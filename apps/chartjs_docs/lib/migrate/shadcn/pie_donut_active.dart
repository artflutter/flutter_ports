// Original code, not ported from Chart.js: a replica of the shadcn/ui demo "Pie Chart - Donut Active".
// ignore_for_file: lines_longer_than_80_chars, public_member_api_docs
// #docregion shadcn-pie-donut-active
import 'package:chartjs_docs/migrate/shadcn/shadcn_kit.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';
import 'package:material_ui/material_ui.dart';

/// The browsers, their visitors and their colors.
const List<(String, num, Color)> _browsers = [
  ('Chrome', 275, Shadcn.chart1),
  ('Safari', 200, Shadcn.chart2),
  ('Firefox', 187, Shadcn.chart3),
  ('Edge', 173, Shadcn.chart4),
  ('Other', 90, Shadcn.chart5),
];

/// Recharts draws the sectors counterclockwise from 3 o'clock. Chart.js
/// draws clockwise: the sectors in the reverse order, from 3 o'clock
/// (rotation: 90), give the same picture.
final List<(String, num, Color)> _sectors = _browsers.reversed.toList();

/// ACTIVE_INDEX = 0: Chrome, the last sector in the reverse order.
final int _active = _sectors.length - 1;

/// The radius of the active sector while it draws.
double _radius = 0;

/// shape={...}: the sector of ACTIVE_INDEX draws with an outerRadius 10 px
/// larger. The plugin changes the radius only during the draw, so the
/// animations and the hit test keep the radius of the chart.
final Plugin<Object?> _activeSector = Plugin(
  id: 'donutActive',
  beforeDatasetDraw: (chart, args, options) {
    final arc = (chart as Chart).getDatasetMeta(0).data[_active] as ArcElement;
    _radius = arc.outerRadius;
    arc.outerRadius = _radius + 10;
    return true;
  },
  afterDatasetDraw: (chart, args, options) {
    ((chart as Chart).getDatasetMeta(0).data[_active] as ArcElement)
            .outerRadius =
        _radius;
  },
);

ChartConfig _config(ShadcnTip tip) => ChartConfig(
  labels: [for (final (name, _, _) in _sectors) name],
  datasets: [
    // innerRadius={60}: a ring with a hole of 60 px.
    DoughnutDataset(
      label: 'Visitors',
      data: [for (final (_, visitors, _) in _sectors) visitors],
      backgroundColor: .indexed([
        for (final (_, _, color) in _sectors) .solid(color),
      ]),
      hoverBackgroundColor: .indexed([
        for (final (_, _, color) in _sectors) .solid(color),
      ]),
      // ChartContainer hides the white stroke of the sectors.
      borderWidth: 0,
      hoverBorderWidth: 0,
      // The outerRadius of Recharts: 80 %.
      radius: const PercentRadius(80),
      // Chart.js applies a pixel cutout as a part of the largest radius
      // to the outer radius: 60 % of the outer radius of 100 px is 60 px.
      cutout: const PercentRadius(60),
      rotation: 90,
    ),
  ],
  // className="mx-auto aspect-square max-h-[250px]"
  maintainAspectRatio: false,
  plugins: [_activeSector],
  // <ChartTooltip cursor={false} content={<ChartTooltipContent hideLabel />} />
  pluginOptions: [
    shadcnPieTooltip(
      tip,
      const ShadcnTooltipContent(hideLabel: true, nameFromLabel: true),
    ),
    shadcnNoLegend,
  ],
  animation: shadcnLineAnimation,
);

class const ShadcnPieDonutActive({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => const ShadcnCard(
    title: 'Pie Chart - Donut Active',
    centered: true,
    chart: Center(
      child: SizedBox(
        width: 250,
        child: ShadcnChart(
          config: _config,
          height: 250,
          semanticLabel: 'Doughnut chart of the visitors of five browsers, with Chrome larger',
        ),
      ),
    ),
  );
}
// #enddocregion shadcn-pie-donut-active

void main() {
  Chart.register(registerables);
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          padding: EdgeInsets.all(12),
          child: ShadcnPieDonutActive(),
        ),
      ),
    ),
  );
}
