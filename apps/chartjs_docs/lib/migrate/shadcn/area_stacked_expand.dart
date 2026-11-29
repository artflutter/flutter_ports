// Original code, not ported from Chart.js: a replica of the shadcn/ui demo "Area Chart - Stacked Expanded".
// ignore_for_file: public_member_api_docs
// #docregion shadcn-area-stacked-expand
import 'package:chartjs_docs/migrate/shadcn/shadcn_kit.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';
import 'package:material_ui/material_ui.dart';

const _months = ['January', 'February', 'March', 'April', 'May', 'June'];
const _desktop = <num>[186, 305, 237, 73, 209, 214];
const _mobile = <num>[80, 200, 120, 190, 130, 140];
const _other = <num>[45, 100, 150, 50, 100, 160];

/// The values of each series, in the order of the stack.
const List<List<num>> _series = [_other, _mobile, _desktop];

/// stackOffset="expand": the share of each value in the total of its month.
List<num> _shares(List<num> values) => [
  for (var i = 0; i < values.length; i++)
    values[i] / _series.fold<num>(0, (sum, series) => sum + series[i]),
];

/// An `<Area type="natural" stackId="a" />` of [color] with the fill alpha
/// [opacity]: the first area fills to 0, the next ones to the line of the
/// area below.
LineDataset _area(
  String label,
  List<num> values,
  Color color,
  double opacity,
  FillTarget fill,
) => LineDataset(
  label: label,
  data: .values(_shares(values)),
  fill: fill,
  backgroundColor: .constant(.solid(color.withValues(alpha: opacity))),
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

/// The tooltip of Recharts shows the values of the data, not the shares.
String _value(TooltipItem item) =>
    '${_series[item.datasetIndex][item.dataIndex]}';

ChartConfig _config(ShadcnTip tip) => ChartConfig(
  labels: _months,
  datasets: [
    _area('Other', _other, Shadcn.chart3, 0.1, .toOrigin),
    _area('Mobile', _mobile, Shadcn.chart2, 0.4, .toPrevious),
    _area('Desktop', _desktop, Shadcn.chart1, 0.4, .toPrevious),
  ],
  aspectRatio: 16 / 9,
  // margin={{left: 12, right: 12, top: 12}}
  padding: const EdgeInsets.only(left: 12, right: 12, top: 12),
  // <ChartTooltip cursor={false} content={<ChartTooltipContent indicator="line" />} />
  pluginOptions: [
    shadcnTooltip(
      tip,
      const ShadcnTooltipContent(
        indicator: ShadcnIndicator.line,
        value: _value,
      ),
    ),
    shadcnNoLegend,
  ],
  interaction: shadcnInteraction(),
  animation: shadcnLineAnimation,
  scales: [
    shadcnCategoryAxis(),
    // The stacked shares go from 0 to 1.
    shadcnValueAxis(const [1], stacked: true),
  ],
);

class const ShadcnAreaStackedExpand({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => const ShadcnCard(
    title: 'Area Chart - Stacked Expanded',
    description: 'Showing total visitors for the last 6months',
    footer: 'January - June 2024',
    chart: ShadcnChart(
      config: _config,
      semanticLabel:
          'Stacked area chart of the share of the desktop, mobile and other '
          'visitors from January to June',
    ),
  );
}
// #enddocregion shadcn-area-stacked-expand

void main() {
  Chart.register(registerables);
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          padding: EdgeInsets.all(12),
          child: ShadcnAreaStackedExpand(),
        ),
      ),
    ),
  );
}
