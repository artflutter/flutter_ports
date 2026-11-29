// Original code, not ported from Chart.js: a replica of the shadcn/ui demo "Area Chart - Icons".
// ignore_for_file: public_member_api_docs
// #docregion shadcn-area-icons
import 'package:chartjs_docs/migrate/shadcn/shadcn_kit.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';
import 'package:material_ui/material_ui.dart';

const _months = ['January', 'February', 'March', 'April', 'May', 'June'];
const _desktop = <num>[186, 305, 237, 73, 209, 214];
const _mobile = <num>[80, 200, 120, 190, 130, 140];

/// The tops of the stack: the axis range comes from them.
final List<num> _totals = [
  for (var i = 0; i < _months.length; i++) _desktop[i] + _mobile[i],
];

/// An `<Area type="natural" fillOpacity={0.4} stackId="a" />` of [color]:
/// the first area fills to 0, the next one to the line of the area below
/// it.
LineDataset _area(
  String label,
  List<num> values,
  Color color,
  FillTarget fill,
) => LineDataset(
  label: label,
  data: .values(values),
  fill: fill,
  backgroundColor: .constant(.solid(color.withValues(alpha: 0.4))),
  cubicInterpolationMode: const NaturalCurve(),
  borderColor: .constant(.solid(color)),
  borderWidth: 1,
  clip: ChartClip.none,
  pointRadius: const .constant(0),
  pointHoverRadius: const .constant(4),
  pointBackgroundColor: .constant(.solid(color)),
  pointHoverBackgroundColor: .constant(.solid(color)),
  pointHoverBorderWidth: const .constant(0),
  capBezierPoints: false,
);

/// The `icon` of each series in `chartConfig`: `TrendingDown` and
/// `TrendingUp` of lucide.
const Map<String, IconData> _icons = {
  'Desktop': Icons.trending_down,
  'Mobile': Icons.trending_up,
};

/// The legend items with the icon of each series.
List<LegendItem> _legendItems(Chart chart) => shadcnIconItems(chart, _icons);

ChartConfig _config(ShadcnTip tip) => ChartConfig(
  labels: _months,
  datasets: [
    _area('Mobile', _mobile, Shadcn.chart2, .toOrigin),
    _area('Desktop', _desktop, Shadcn.chart1, .toPrevious),
  ],
  aspectRatio: 16 / 9,
  padding: const EdgeInsets.symmetric(horizontal: 12),
  // <ChartTooltip cursor={false} content={<ChartTooltipContent indicator="line" />} />
  // and <ChartLegend content={<ChartLegendContent />} />.
  pluginOptions: [
    shadcnTooltip(
      tip,
      const ShadcnTooltipContent(
        indicator: ShadcnIndicator.line,
        icons: _icons,
      ),
    ),
    shadcnIconLegend(_legendItems),
  ],
  interaction: shadcnInteraction(),
  animation: shadcnLineAnimation,
  scales: [
    shadcnCategoryAxis(),
    // stackId="a": the value axis adds the values of the two areas.
    shadcnValueAxis(_totals, stacked: true),
  ],
);

class const ShadcnAreaIcons({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => const ShadcnCard(
    title: 'Area Chart - Icons',
    description: 'Showing total visitors for the last 6 months',
    footer: 'January - June 2024',
    chart: ShadcnChart(
      config: _config,
      semanticLabel:
          'Stacked area chart of the mobile and desktop visitors from January '
          'to June, with icons in the legend',
    ),
  );
}
// #enddocregion shadcn-area-icons

void main() {
  Chart.register(registerables);
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          padding: EdgeInsets.all(12),
          child: ShadcnAreaIcons(),
        ),
      ),
    ),
  );
}
