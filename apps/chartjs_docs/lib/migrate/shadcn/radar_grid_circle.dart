// Original code, not ported from Chart.js: a replica of the shadcn/ui demo "Radar Chart - Grid Circle".
// ignore_for_file: public_member_api_docs
// #docregion shadcn-radar-grid-circle
import 'package:chartjs_docs/migrate/shadcn/shadcn_kit.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';
import 'package:material_ui/material_ui.dart';

const List<String> _months = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
];
const List<num> _desktop = [186, 305, 237, 273, 209, 214];

ChartConfig _config(ShadcnTip tip) => ChartConfig(
  labels: _months,
  datasets: [shadcnRadar('Desktop', _desktop, Shadcn.chart1, dots: true)],
  // className="mx-auto aspect-square max-h-[250px]"
  maintainAspectRatio: false,
  // The active dot at the spoke of the tooltip.
  interaction: const ChartInteraction(mode: ShadcnRadarMode()),
  pluginOptions: [
    shadcnRadarTooltip(tip, const ShadcnTooltipContent(hideLabel: true)),
    shadcnNoLegend,
  ],
  animation: shadcnLineAnimation,
  // The radius axis of Recharts has the nice ticks 0, 80, ... 320.
  scales: [shadcnRadarAxis(max: 320, step: 80, circle: true)],
);

class const ShadcnRadarGridCircle({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => const ShadcnCard(
    title: 'Radar Chart - Grid Circle',
    description: 'Showing total visitors for the last 6 months',
    footer: 'January - June 2024',
    centered: true,
    chart: Center(
      // Recharts draws the outer ring at 100 px and the names outside
      // it. Chart.js fits the names inside the chart: a larger box gives
      // the same ring.
      child: SizedBox(
        width: 320,
        child: ShadcnChart(
          config: _config,
          height: 280,
          semanticLabel: 'Radar chart of the desktop visitors on a round grid',
        ),
      ),
    ),
  );
}
// #enddocregion shadcn-radar-grid-circle

void main() {
  Chart.register(registerables);
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          padding: EdgeInsets.all(12),
          child: ShadcnRadarGridCircle(),
        ),
      ),
    ),
  );
}
