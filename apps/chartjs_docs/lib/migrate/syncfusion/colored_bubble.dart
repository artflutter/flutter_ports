// Original code, not ported from Chart.js: a replica of the Syncfusion demo "Bubble with various colors".
// ignore_for_file: lines_longer_than_80_chars, public_member_api_docs
// #docregion sf-colored-bubble
import 'dart:math' as math;

import 'package:chartjs_docs/migrate/syncfusion/sf_bar_kit.dart';
import 'package:chartjs_docs/migrate/syncfusion/sf_bubble_kit.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';
import 'package:material_ui/material_ui.dart';

/// The countries: the name, the area in km², the size of the bubble and
/// the color of `pointColorMapper`.
const List<(String, num, num, Color)> _countries = [
  ('Namibia', 825615, 0.37, Color.fromRGBO(123, 180, 235, 1)),
  ('Angola', 1246700, 0.84, Color.fromRGBO(53, 124, 210, 1)),
  ('Tanzania', 945087, 0.64, Color.fromRGBO(221, 138, 189, 1)),
  ('Egypt', 1002450, 0.68, Color.fromRGBO(248, 184, 131, 1)),
  ('Nigeria', 923768, 0.62, Color.fromRGBO(112, 173, 71, 1)),
  ('Peru', 1285216, 0.87, Color.fromRGBO(0, 189, 174, 1)),
  ('Ethiopia', 1104300, 0.74, Color.fromRGBO(229, 101, 144, 1)),
  ('Venezuela', 916445, 0.62, Color.fromRGBO(127, 132, 232, 1)),
  ('Niger', 1267000, 0.85, Color.fromRGBO(160, 81, 149, 1)),
  ('Turkey', 783562, 0.53, Color.fromRGBO(234, 122, 87, 1)),
];

final num _maxSize = _countries.map((c) => c.$3).reduce(math.max);

final ChartConfig _config = ChartConfig(
  labels: [for (final (name, _, _, _) in _countries) name],
  datasets: [
    BubbleDataset(
      label: 'Countries',
      // A CategoryAxis: the x value of a bubble is the index of its label.
      data: [
        for (final (i, (_, area, size, _)) in _countries.indexed)
          DataPoint.bubble(i, area, sfBubbleRadius(size, _maxSize)),
      ],
      // pointColorMapper with opacity: 0.8: one color for each bubble.
      backgroundColor: .indexed([
        for (final (_, _, _, color) in _countries)
          .solid(color.withValues(alpha: 0.8)),
      ]),
      hoverBackgroundColor: .indexed([
        for (final (_, _, _, color) in _countries)
          .solid(color.withValues(alpha: 0.8)),
      ]),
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
    sfTitle('Countries by area'),
    const LegendOptions(display: false),
    // format: 'Country : point.x\nArea : point.y km²'
    sfBubbleTooltip(
      header: false,
      text: (item) {
        final (name, area, _, _) = _countries[item.dataIndex];
        return ['Country : $name', 'Area : $area km²'];
      },
    ),
  ],
  scales: [
    // CategoryAxis(labelIntersectAction: rotate45): the labels turn 45
    // degrees when they do not fit.
    const CategoryAxis(
      .x,
      offset: true,
      grid: AxisGrid(
        drawOnChartArea: false,
        color: .constant(.solid(Sf.axisLine)),
        offset: true,
        tickLength: 5,
      ),
      ticks: AxisTicks(
        color: .constant(.solid(Sf.text)),
        font: .constant(sfLabelFont),
        padding: 5,
        maxRotation: 45,
        autoSkip: false,
      ),
      border: AxisBorder(color: ChartPaint.solid(Sf.axisLine)),
    ),
    // numberFormat: compact, minimum: 650000, maximum: 1500000. Syncfusion
    // counts the ticks from the minimum: 650K, 750K, ...
    sfValueAxis(
      min: 650000,
      max: 1500000,
      callback: sfCompactTick,
      title: 'Area(km²)',
    ).copyWith(
      afterBuildTicks: (scale) => scale.ticks = [
        for (var v = 650000.0; v <= 1500000; v += 100000) Tick(value: v),
      ],
    ),
  ],
);

class const SfColoredBubble({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 340,
    child: ChartView(
      config: _config,
      semanticLabel: 'Bubble chart of the area of ten countries',
    ),
  );
}
// #enddocregion sf-colored-bubble

void main() {
  Chart.register(registerables);
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          padding: EdgeInsets.all(12),
          child: SfColoredBubble(),
        ),
      ),
    ),
  );
}
