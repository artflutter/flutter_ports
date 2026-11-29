// Original code, not ported from Chart.js: a replica of the shadcn/ui demo "Pie Chart - Separator None".
// ignore_for_file: public_member_api_docs
// #docregion shadcn-pie-separator-none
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

ChartConfig _config(ShadcnTip tip) => ChartConfig(
  labels: [for (final (name, _, _) in _sectors) name],
  datasets: [
    PieDataset(
      label: 'Visitors',
      data: [for (final (_, visitors, _) in _sectors) visitors],
      backgroundColor: .indexed([
        for (final (_, _, color) in _sectors) .solid(color),
      ]),
      hoverBackgroundColor: .indexed([
        for (final (_, _, color) in _sectors) .solid(color),
      ]),
      // <Pie stroke="0" />: no stroke between the sectors.
      borderWidth: 0,
      hoverBorderWidth: 0,
      // The outerRadius of Recharts: 80 %.
      radius: const PercentRadius(80),
      rotation: 90,
    ),
  ],
  // className="mx-auto aspect-square max-h-[250px]"
  maintainAspectRatio: false,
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

class const ShadcnPieSeparatorNone({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => const ShadcnCard(
    title: 'Pie Chart - Separator None',
    centered: true,
    chart: Center(
      child: SizedBox(
        width: 250,
        child: ShadcnChart(
          config: _config,
          height: 250,
          semanticLabel:
              'Pie chart of the visitors of five browsers, with no separators',
        ),
      ),
    ),
  );
}
// #enddocregion shadcn-pie-separator-none

void main() {
  Chart.register(registerables);
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          padding: EdgeInsets.all(12),
          child: ShadcnPieSeparatorNone(),
        ),
      ),
    ),
  );
}
