// Original code, not ported from Chart.js: a replica of the shadcn/ui demo "Pie Chart - Donut with Text".
// ignore_for_file: public_member_api_docs
// #docregion shadcn-pie-donut-text
import 'package:chartjs_docs/migrate/shadcn/shadcn_kit.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';
import 'package:material_ui/material_ui.dart';

/// The browsers, their visitors and their colors.
const List<(String, num, Color)> _browsers = [
  ('Chrome', 275, Shadcn.chart1),
  ('Safari', 200, Shadcn.chart2),
  ('Firefox', 287, Shadcn.chart3),
  ('Edge', 173, Shadcn.chart4),
  ('Other', 190, Shadcn.chart5),
];

/// totalVisitors.toLocaleString()
final String _total = thousands(
  _browsers.fold<num>(0, (sum, b) => sum + b.$2).toInt(),
);

/// `<Label content={...} />` of the `<Pie>`: the total in the middle of the
/// ring (text-3xl font-bold), and the word Visitors 24 px under it.
final Plugin<Object?> _centerText = Plugin(
  id: 'donutText',
  afterDatasetsDraw: (chart, args, options) {
    final c = chart as Chart;
    final arc = c.getDatasetMeta(0).data.first;
    c.ctx!
      ..save()
      ..textAlign = TextAlign.center
      ..textBaseline = CanvasTextBaseline.middle
      ..fillStyle = Shadcn.foreground
      ..font = toFont(
        const TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
      )
      ..fillText(_total, arc.x, arc.y)
      ..fillStyle = Shadcn.mutedForeground
      ..font = toFont(shadcnTextXs)
      ..fillText('Visitors', arc.x, arc.y + 24)
      ..restore();
  },
);

/// Recharts draws the sectors counterclockwise from 3 o'clock. Chart.js
/// draws clockwise: the sectors in the reverse order, from 3 o'clock
/// (rotation: 90), give the same picture.
final List<(String, num, Color)> _sectors = _browsers.reversed.toList();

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
  plugins: [_centerText],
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

class const ShadcnPieDonutText({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => const ShadcnCard(
    title: 'Pie Chart - Donut with Text',
    centered: true,
    chart: Center(
      child: SizedBox(
        width: 250,
        child: ShadcnChart(
          config: _config,
          height: 250,
          semanticLabel:
              'Doughnut chart of the visitors of five browsers, with the total',
        ),
      ),
    ),
  );
}
// #enddocregion shadcn-pie-donut-text

void main() {
  Chart.register(registerables);
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          padding: EdgeInsets.all(12),
          child: ShadcnPieDonutText(),
        ),
      ),
    ),
  );
}
