// Original code, not ported from Chart.js: a replica of the shadcn/ui demo "Area Chart - Axes".
// ignore_for_file: public_member_api_docs
// #docregion shadcn-area-axes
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

ChartConfig _config(ShadcnTip tip) => ChartConfig(
  labels: _months,
  datasets: [
    _area('Mobile', _mobile, Shadcn.chart2, .toOrigin),
    _area('Desktop', _desktop, Shadcn.chart1, .toPrevious),
  ],
  aspectRatio: 16 / 9,
  // margin={{left: -20, right: 12}}: the y axis of 60 px starts 20 px left
  // of the chart. The replica gives the axis 40 px.
  padding: const EdgeInsets.only(right: 12),
  // <ChartTooltip cursor={false} content={<ChartTooltipContent />} />
  pluginOptions: [shadcnTooltip(tip), shadcnNoLegend],
  interaction: shadcnInteraction(),
  animation: shadcnLineAnimation,
  scales: [
    shadcnCategoryAxis(),
    // <YAxis tickLine={false} axisLine={false} tickMargin={8} tickCount={3} />,
    // stacked: stackId="a" adds the values of the two areas.
    _valueAxis(),
  ],
);

LinearAxis _valueAxis() {
  final (min, max, step) = rechartsRange(_totals, ticks: 3);
  return LinearAxis(
    .y,
    min: min,
    max: max,
    stacked: StackMode.on,
    grid: const AxisGrid(
      color: .constant(.solid(Shadcn.grid)),
      drawTicks: false,
    ),
    ticks: AxisTicks(
      stepSize: step,
      color: const .constant(.solid(Shadcn.mutedForeground)),
      font: const .constant(shadcnTextXs),
      // The tick size of Recharts, 6 px, and the tick margin, 8 px.
      padding: 14,
    ),
    border: const AxisBorder(display: false),
    afterFit: (scale) => scale.width = 40,
  );
}

class const ShadcnAreaAxes({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => const ShadcnCard(
    title: 'Area Chart - Axes',
    description: 'Showing total visitors for the last 6 months',
    footer: 'January - June 2024',
    chart: ShadcnChart(
      config: _config,
      semanticLabel:
          'Stacked area chart of the mobile and desktop visitors from January '
          'to June, with a value axis',
    ),
  );
}
// #enddocregion shadcn-area-axes

void main() {
  Chart.register(registerables);
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          padding: EdgeInsets.all(12),
          child: ShadcnAreaAxes(),
        ),
      ),
    ),
  );
}
