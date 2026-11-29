// Original code, not ported from Chart.js: a replica of the shadcn/ui demo "Area Chart - Interactive".
// ignore_for_file: public_member_api_docs
// #docregion shadcn-area-interactive
import 'dart:math' as math;

import 'package:chartjs_docs/migrate/shadcn/shadcn_data.dart';
import 'package:chartjs_docs/migrate/shadcn/shadcn_kit.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';
import 'package:material_ui/material_ui.dart';

/// The values of the `Select`: the days before 2024-06-30, and the text.
const List<(int, String)> _ranges = [
  (90, 'Last 3 months'),
  (30, 'Last 30 days'),
  (7, 'Last 7 days'),
];

/// filteredData: the days from [days] days before 2024-06-30.
List<(String, int, int)> _daysOf(int days) {
  final start = DateTime.utc(2024, 6, 30).subtract(Duration(days: days));
  return [
    for (final day in visitorsByDay)
      if (!DateTime.parse(day.$1).isBefore(start)) day,
  ];
}

/// `<linearGradient x1="0" y1="0" x2="0" y2="1">` with the stops 5 % at
/// 0.8 and 95 % at 0.1, times the default `fillOpacity` of 0.6. The
/// gradient spans the box of the area, from the value [top] to [bottom].
ChartValue<ChartPaint> _fade(Color color, num top, num bottom) => .resolver((
  context,
) {
  final y = context.chart.scales['y'];
  if (y == null) return ChartPaint.solid(color.withValues(alpha: 0.3));
  return ChartGradient.linear(
    Offset(0, y.getPixelForValue(top.toDouble())),
    Offset(0, y.getPixelForValue(bottom.toDouble())),
    [color.withValues(alpha: 0.8 * 0.6), color.withValues(alpha: 0.1 * 0.6)],
    stops: const [0.05, 0.95],
  );
});

/// An `<Area type="natural" fill="url(#...)" stackId="a" />` of [color].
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

ChartConfig _config(ShadcnTip tip, int days) {
  final data = _daysOf(days);
  final dates = [for (final (date, _, _) in data) date];
  final desktop = <num>[for (final (_, desktop, _) in data) desktop];
  final mobile = <num>[for (final (_, _, mobile) in data) mobile];
  final totals = [for (var i = 0; i < data.length; i++) desktop[i] + mobile[i]];
  return ChartConfig(
    labels: dates,
    datasets: [
      _area(
        'Mobile',
        mobile,
        Shadcn.chart2,
        .toOrigin,
        _fade(Shadcn.chart2, mobile.reduce(math.max), 0),
      ),
      _area(
        'Desktop',
        desktop,
        Shadcn.chart1,
        .toPrevious,
        _fade(Shadcn.chart1, totals.reduce(math.max), mobile.reduce(math.min)),
      ),
    ],
    // className="aspect-auto h-[250px] w-full", and the margin of 5 px of
    // Recharts.
    maintainAspectRatio: false,
    padding: const EdgeInsets.all(5),
    // The labelFormatter of the month and the day, indicator="dot", and
    // <ChartLegend content={<ChartLegendContent />} />.
    pluginOptions: [
      shadcnTooltip(tip, const ShadcnTooltipContent(labelFormatter: shortDate)),
      shadcnAreaLegend,
    ],
    interaction: shadcnInteraction(),
    animation: shadcnLineAnimation,
    scales: [
      // minTickGap={32}, and the tickFormatter of the month and the day.
      shadcnCategoryAxis(
        callback: (scale, value, index, ticks) => [
          shortDate(dates[value.toInt()]),
        ],
        autoSkipPadding: 32,
      ),
      shadcnValueAxis(totals, stacked: true),
    ],
  );
}

class const ShadcnAreaInteractive({super.key}) extends StatefulWidget {
  @override
  State<ShadcnAreaInteractive> createState() => _ShadcnAreaInteractiveState();
}

class _ShadcnAreaInteractiveState() extends State<ShadcnAreaInteractive> {
  // timeRange: the days that the chart shows.
  int _days = 90;

  @override
  Widget build(BuildContext context) => ShadcnHeaderCard(
    title: 'Area Chart - Interactive',
    description: 'Showing total visitors for the last 3 months',
    trailing: ShadcnSelect<int>(
      key: const ValueKey('shadcn-area-interactive.range'),
      value: _days,
      items: _ranges,
      onChanged: (days) => setState(() => _days = days),
    ),
    chart: ShadcnChart(
      config: (tip) => _config(tip, _days),
      height: 250,
      semanticLabel:
          'Stacked area chart of the desktop and mobile visitors of each day',
    ),
  );
}
// #enddocregion shadcn-area-interactive

void main() {
  Chart.register(registerables);
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          padding: EdgeInsets.all(12),
          child: ShadcnAreaInteractive(),
        ),
      ),
    ),
  );
}
