// Original code, not ported from Chart.js: a replica of the Syncfusion demo "Bubble filled with gradient".
// ignore_for_file: lines_longer_than_80_chars, public_member_api_docs
// #docregion sf-gradient-bubble
import 'package:chartjs_docs/migrate/syncfusion/sf_bar_kit.dart';
import 'package:chartjs_docs/migrate/syncfusion/sf_bubble_kit.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';
import 'package:material_ui/material_ui.dart';

/// The countries: the lines of the name, the finals and the wins (the
/// size of the bubble).
const List<(List<String>, num, num)> _countries = [
  (['England'], 3, 0),
  (['India'], 3, 2),
  (['Pakistan'], 2, 1),
  (['West', 'Indies'], 3, 2),
  (['Sri', 'Lanka'], 3, 1),
  (['New', 'Zealand'], 1, 0),
];

/// minimumRadius: 5, and the default maximumRadius: 10. The largest size
/// is 2.
double _radius(num wins) => sfBubbleRadius(wins, 2, min: 5);

/// LinearGradient(colors: [blue[50], blue[200], blue]): from left to right
/// over the circle of each bubble.
final ChartValue<ChartPaint> _gradient = .resolver((context) {
  final index = context.dataIndex;
  final x = context.chart.scales['x'];
  final y = context.chart.scales['y'];
  if (index == null || x == null || y == null) {
    return const ChartPaint.solid(Colors.blue);
  }
  final (_, finals, wins) = _countries[index];
  final cx = x.getPixelForValue(index.toDouble());
  final cy = y.getPixelForValue(finals.toDouble());
  final r = _radius(wins);
  return ChartGradient.linear(
    Offset(cx - r, cy),
    Offset(cx + r, cy),
    [Colors.blue[50]!, Colors.blue[200]!, Colors.blue],
    stops: const [0, 0.5, 1],
  );
});

final ChartConfig _config = ChartConfig(
  // labelIntersectAction: multipleRows, and the names with '\n': labels of
  // more than one line.
  labels: [for (final (lines, _, _) in _countries) lines],
  datasets: [
    BubbleDataset(
      label: 'Finals',
      data: [
        for (final (i, (_, finals, wins)) in _countries.indexed)
          DataPoint.bubble(i, finals, _radius(wins)),
      ],
      backgroundColor: _gradient,
      hoverBackgroundColor: _gradient,
      borderWidth: 0,
      hoverBorderWidth: 0,
      hoverRadius: 0,
    ),
  ],
  maintainAspectRatio: false,
  padding: sfPadding,
  interaction: sfBubbleInteraction,
  plugins: [sfTooltipLook],
  pluginOptions: [
    sfTitle('Circket World cup statistics - till 2015'),
    const LegendOptions(display: false),
    // The default text: 'x : y'.
    sfBubbleTooltip(
      header: false,
      text: (item) {
        final (lines, finals, _) = _countries[item.dataIndex];
        return ['${lines.join(' ')} : $finals'];
      },
    ),
  ],
  scales: [
    CategoryAxis(
      .x,
      offset: true,
      grid: const AxisGrid(
        drawOnChartArea: false,
        color: .constant(.solid(Sf.axisLine)),
        offset: true,
        tickLength: 5,
      ),
      ticks: const AxisTicks(
        color: .constant(.solid(Sf.text)),
        font: .constant(sfLabelFont),
        padding: 5,
        maxRotation: 0,
        autoSkip: false,
      ),
      border: const AxisBorder(color: ChartPaint.solid(Sf.axisLine)),
      title: sfAxisTitle('Country'),
    ),
    // minimum: 0, maximum: 4, interval: 1.
    sfValueAxis(min: 0, max: 4, stepSize: 1, title: 'Finals count'),
  ],
);

class const SfGradientBubble({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 340,
    child: ChartView(
      config: _config,
      semanticLabel: 'Bubble chart of the World Cup finals of six countries',
    ),
  );
}
// #enddocregion sf-gradient-bubble

void main() {
  Chart.register(registerables);
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          padding: EdgeInsets.all(12),
          child: SfGradientBubble(),
        ),
      ),
    ),
  );
}
