// Original code, not ported from Chart.js: a replica of the shadcn/ui demo "Pie Chart - Interactive".
// ignore_for_file: public_member_api_docs
// #docregion shadcn-pie-interactive
import 'dart:math' as math;

import 'package:chartjs_docs/migrate/shadcn/shadcn_kit.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';
import 'package:material_ui/material_ui.dart';

/// The months, their desktop visitors and their colors.
const List<(String, num, Color)> _months = [
  ('January', 186, Shadcn.chart1),
  ('February', 305, Shadcn.chart2),
  ('March', 237, Shadcn.chart3),
  ('April', 173, Shadcn.chart4),
  ('May', 209, Shadcn.chart5),
];

/// Recharts draws the sectors counterclockwise from 3 o'clock. Chart.js
/// draws clockwise: the sectors in the reverse order, from 3 o'clock
/// (rotation: 90), give the same picture.
final List<(String, num, Color)> _sectors = _months.reversed.toList();

/// renderPieShape: the sector of activeIndex draws with an outerRadius 10 px
/// larger, and a ring from outerRadius + 12 to outerRadius + 25 px around
/// it. The plugin changes the radius only during the draw, so the
/// animations and the hit test keep the radius of the chart.
Plugin<Object?> _activeShape(int month) {
  final active = _sectors.length - 1 - month;
  var radius = 0.0;
  return Plugin(
    id: 'pieInteractive',
    beforeDatasetDraw: (chart, args, options) {
      final arc = (chart as Chart).getDatasetMeta(0).data[active] as ArcElement;
      radius = arc.outerRadius;
      arc.outerRadius = radius + 10;
      return true;
    },
    afterDatasetDraw: (chart, args, options) {
      final c = chart as Chart;
      final arc = c.getDatasetMeta(0).data[active] as ArcElement
        ..outerRadius = radius;
      c.ctx!
        ..save()
        ..fillStyle = _sectors[active].$3
        ..beginPath()
        ..arc(arc.x, arc.y, radius + 25, arc.startAngle, arc.endAngle)
        ..arc(arc.x, arc.y, radius + 12, arc.endAngle, arc.startAngle, true)
        ..closePath()
        ..fill()
        ..restore();
    },
  );
}

/// `<Label content={...} />` of the `<Pie>`: the visitors of the month in
/// the middle of the ring (text-3xl font-bold), and the word Visitors
/// 24 px under it.
Plugin<Object?> _centerText(int month) => Plugin(
  id: 'pieInteractiveText',
  afterDatasetsDraw: (chart, args, options) {
    final c = chart as Chart;
    final arc = c.getDatasetMeta(0).data.first;
    c.ctx!
      ..save()
      ..textAlign = TextAlign.center
      ..textBaseline = CanvasTextBaseline.middle
      ..fillStyle = Shadcn.foreground
      ..font = toFont(
        const TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
      )
      ..fillText(thousands(_months[month].$2.toInt()), arc.x, arc.y)
      ..fillStyle = Shadcn.mutedForeground
      ..font = toFont(shadcnTextXs)
      ..fillText('Visitors', arc.x, arc.y + 24)
      ..restore();
  },
);

ChartConfig _config(ShadcnTip tip, int month) => ChartConfig(
  labels: [for (final (name, _, _) in _sectors) name],
  datasets: [
    // innerRadius={60}: a ring with a hole of 60 px.
    DoughnutDataset(
      label: 'Desktop',
      data: [for (final (_, visitors, _) in _sectors) visitors],
      backgroundColor: .indexed([
        for (final (_, _, color) in _sectors) .solid(color),
      ]),
      hoverBackgroundColor: .indexed([
        for (final (_, _, color) in _sectors) .solid(color),
      ]),
      // ChartContainer hides the white stroke of the sectors.
      borderWidth: 0,
      hoverBorderWidth: 0,
      // The outerRadius of Recharts: 80 %.
      radius: const PercentRadius(80),
      // Chart.js applies a pixel cutout as a part of the largest radius
      // to the outer radius: 50 % of the outer radius of 120 px is 60 px.
      cutout: const PercentRadius(50),
      rotation: 90,
    ),
  ],
  // className="mx-auto aspect-square w-full max-w-[300px]"
  maintainAspectRatio: false,
  plugins: [_activeShape(month), _centerText(month)],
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

class const ShadcnPieInteractive({super.key}) extends StatefulWidget {
  @override
  State<ShadcnPieInteractive> createState() => _ShadcnPieInteractiveState();
}

class _ShadcnPieInteractiveState() extends State<ShadcnPieInteractive> {
  /// activeMonth: the index of the month of the select.
  int _month = 0;

  @override
  Widget build(BuildContext context) => ShadcnCard(
    title: 'Pie Chart - Interactive',
    footer: null,
    trailing: ShadcnSelect<int>(
      key: const ValueKey('shadcn-pie-interactive.month'),
      value: _month,
      width: 130,
      height: 28,
      items: [for (final (i, (name, _, _)) in _months.indexed) (i, name)],
      swatches: {for (final (i, (_, _, color)) in _months.indexed) i: color},
      onChanged: (month) => setState(() => _month = month),
    ),
    chart: Center(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = math.min<double>(constraints.maxWidth, 300);
          return SizedBox(
            width: size,
            child: ShadcnChart(
              config: (tip) => _config(tip, _month),
              height: size,
              semanticLabel:
                  'Doughnut chart of the desktop visitors of five months, '
                  'with ${_months[_month].$1} larger',
            ),
          );
        },
      ),
    ),
  );
}
// #enddocregion shadcn-pie-interactive

void main() {
  Chart.register(registerables);
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          padding: EdgeInsets.all(12),
          child: ShadcnPieInteractive(),
        ),
      ),
    ),
  );
}
