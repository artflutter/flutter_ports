// Original code, not ported from Chart.js: a replica of the shadcn/ui demo "Area Chart - Gradient".
// ignore_for_file: public_member_api_docs
// #docregion shadcn-area-gradient
import 'dart:math' as math;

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

/// `<linearGradient x1="0" y1="0" x2="0" y2="1">` with the stops 5 % at
/// 0.8 and 95 % at 0.1, times `fillOpacity={0.4}`. The gradient of SVG
/// spans the box of the area, from the value [top] to the value [bottom].
ChartValue<ChartPaint> _fade(Color color, num top, num bottom) => .resolver((
  context,
) {
  final y = context.chart.scales['y'];
  if (y == null) return ChartPaint.solid(color.withValues(alpha: 0.2));
  return ChartGradient.linear(
    Offset(0, y.getPixelForValue(top.toDouble())),
    Offset(0, y.getPixelForValue(bottom.toDouble())),
    [color.withValues(alpha: 0.8 * 0.4), color.withValues(alpha: 0.1 * 0.4)],
    stops: const [0.05, 0.95],
  );
});

/// An `<Area type="natural" fill="url(#...)" stackId="a" />` of [color]:
/// the first area fills to 0, the next one to the line of the area below
/// it.
LineDataset _area(
  String label,
  List<num> values,
  Color color,
  FillTarget fill,
  ChartValue<ChartPaint> gradient,
) => LineDataset(
  label: label,
  data: .values(values),
  fill: fill,
  backgroundColor: gradient,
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
    _area(
      'Mobile',
      _mobile,
      Shadcn.chart2,
      .toOrigin,
      _fade(Shadcn.chart2, _mobile.reduce(math.max), 0),
    ),
    _area(
      'Desktop',
      _desktop,
      Shadcn.chart1,
      .toPrevious,
      _fade(Shadcn.chart1, _totals.reduce(math.max), _mobile.reduce(math.min)),
    ),
  ],
  aspectRatio: 16 / 9,
  padding: const EdgeInsets.symmetric(horizontal: 12),
  // <ChartTooltip cursor={false} content={<ChartTooltipContent />} />
  pluginOptions: [shadcnTooltip(tip), shadcnNoLegend],
  interaction: shadcnInteraction(),
  animation: shadcnLineAnimation,
  scales: [
    shadcnCategoryAxis(),
    // stackId="a": the value axis adds the values of the two areas.
    shadcnValueAxis(_totals, stacked: true),
  ],
);

class const ShadcnAreaGradient({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => const ShadcnCard(
    title: 'Area Chart - Gradient',
    description: 'Showing total visitors for the last 6 months',
    footer: 'January - June 2024',
    chart: ShadcnChart(
      config: _config,
      semanticLabel:
          'Stacked area chart of the mobile and desktop visitors from January '
          'to June, with gradient fills',
    ),
  );
}
// #enddocregion shadcn-area-gradient

void main() {
  Chart.register(registerables);
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          padding: EdgeInsets.all(12),
          child: ShadcnAreaGradient(),
        ),
      ),
    ),
  );
}
