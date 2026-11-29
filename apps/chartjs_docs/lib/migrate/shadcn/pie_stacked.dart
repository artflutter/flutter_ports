// Original code, not ported from Chart.js: a replica of the shadcn/ui demo "Pie Chart - Stacked".
// ignore_for_file: public_member_api_docs
// #docregion shadcn-pie-stacked
import 'package:chartjs_docs/migrate/shadcn/shadcn_kit.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';
import 'package:material_ui/material_ui.dart';

/// The months, the desktop and the mobile visitors, and the colors.
const List<(String, num, num, Color)> _months = [
  ('January', 186, 80, Shadcn.chart1),
  ('February', 305, 200, Shadcn.chart2),
  ('March', 237, 120, Shadcn.chart3),
  ('April', 173, 190, Shadcn.chart4),
  ('May', 209, 130, Shadcn.chart5),
];

/// Recharts draws counterclockwise from 3 o'clock: the reverse order with
/// rotation: 90.
final List<(String, num, num, Color)> _sectors = _months.reversed.toList();

/// The rings share the radius of 90 px by weight, from the outside in: the
/// mobile ring (70 to 90 px), a gap (60 to 70 px) and the desktop pie (0 to
/// 60 px).
DoughnutDataset _ring(
  String label,
  List<num> data,
  double weight, {
  bool gap = false,
}) => DoughnutDataset(
  label: label,
  data: data,
  weight: weight,
  backgroundColor: .indexed([
    for (final (_, _, _, color) in _sectors)
      .solid(gap ? const Color(0x00000000) : color),
  ]),
  hoverBackgroundColor: .indexed([
    for (final (_, _, _, color) in _sectors)
      .solid(gap ? const Color(0x00000000) : color),
  ]),
  borderWidth: 0,
  hoverBorderWidth: 0,
  // 90 px of the largest radius of 125 px.
  radius: const PercentRadius(72),
  cutout: const PercentRadius(0),
  rotation: 90,
);

ChartConfig _config(ShadcnTip tip) => ChartConfig(
  labels: [for (final (name, _, _, _) in _sectors) name],
  datasets: [
    // <Pie data={mobileData} innerRadius={70} outerRadius={90} />
    _ring('Mobile', [for (final (_, _, m, _) in _sectors) m], 20),
    _ring('', [for (final (_, d, _, _) in _sectors) d], 10, gap: true),
    // <Pie data={desktopData} outerRadius={60} />
    _ring('Desktop', [for (final (_, d, _, _) in _sectors) d], 60),
  ],
  maintainAspectRatio: false,
  // labelKey="visitors" with the label of the ring, nameKey="month",
  // indicator="line". The gap shows no tooltip.
  pluginOptions: [
    shadcnPieTooltip(
      tip,
      const ShadcnTooltipContent(
        indicator: ShadcnIndicator.line,
        nameFromLabel: true,
        labelFromDataset: true,
      ),
    ).merge(
      TooltipOptions(
        filter: (item, index, items, data) => item.datasetIndex != 1,
      ),
    ),
    shadcnNoLegend,
  ],
  animation: shadcnLineAnimation,
);

class const ShadcnPieStacked({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => const ShadcnCard(
    title: 'Pie Chart - Stacked',
    centered: true,
    chart: Center(
      child: SizedBox(
        width: 250,
        child: ShadcnChart(
          config: _config,
          height: 250,
          semanticLabel:
              'Pie chart of desktop visitors in a ring of mobile visitors',
        ),
      ),
    ),
  );
}
// #enddocregion shadcn-pie-stacked

void main() {
  Chart.register(registerables);
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          padding: EdgeInsets.all(12),
          child: ShadcnPieStacked(),
        ),
      ),
    ),
  );
}
