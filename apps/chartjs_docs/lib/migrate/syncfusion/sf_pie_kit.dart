// Original code, not ported from Chart.js: the Syncfusion parts of the pie and doughnut replicas.
// ignore_for_file: lines_longer_than_80_chars, public_member_api_docs
// #docregion sf-pie-kit
import 'dart:math' as math;

import 'package:chartjs_docs/migrate/syncfusion/sf_bar_kit.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';
import 'package:material_ui/material_ui.dart';

/// The ten colors of the Syncfusion light Material 3 palette.
const List<Color> sfPiePalette = [
  Sf.blue,
  Sf.purple,
  Sf.slate,
  Sf.amber,
  Sf.plum,
  Color.fromRGBO(33, 150, 245, 1),
  Color.fromRGBO(71, 59, 137, 1),
  Color.fromRGBO(236, 92, 123, 1),
  Color.fromRGBO(59, 163, 26, 1),
  Color.fromRGBO(236, 131, 23, 1),
];

/// The color of slice [index]: the palette repeats after ten slices.
Color sfSliceColor(int index) => sfPiePalette[index % sfPiePalette.length];

/// The slice colors of [count] slices. A circular series has no hover
/// color: the same colors go to `hoverBackgroundColor`.
ChartValue<ChartPaint> sfSlices(int count) =>
    .indexed([for (var i = 0; i < count; i++) .solid(sfSliceColor(i))]);

/// `Legend(isVisible: true)` of a circular chart: `LegendPosition.auto`
/// puts it right of the chart when the chart is wider than high, else
/// under it.
LegendOptions sfPieLegend({required bool wide}) =>
    sfLegend(const CirclePointStyle()).merge(
      LegendOptions(
        position: wide ? ChartPosition.right : ChartPosition.bottom,
      ),
    );

/// `TooltipBehavior(enable: true)` of a circular chart: the dark box over
/// the middle of the slice, with the [text] of the slice and no header.
TooltipOptions sfPieTooltip(String Function(TooltipItem item) text) =>
    TooltipOptions(
      backgroundColor: const .solid(Sf.tooltip),
      bodyColor: const .solid(Sf.tooltipText),
      bodyFont: sfLabelFont,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 7),
      cornerRadius: const BorderRadius.all(Radius.circular(5)),
      displayColors: false,
      yAlign: .bottom,
      caretSize: 6,
      caretPadding: 0,
      callbacks: TooltipCallbacks(
        title: (tooltip, items) => const [],
        label: (tooltip, item) => [text(item)],
      ),
    );

/// The shift of an exploded slice: `explodeOffset: '10%'` of the radius,
/// out along the middle of the slice.
Offset sfExplodeShift(ArcElement arc) {
  final middle = (arc.startAngle + arc.endAngle) / 2;
  final distance = arc.outerRadius * 0.1;
  return Offset(distance * math.cos(middle), distance * math.sin(middle));
}

/// `explode: true, explodeIndex: [index]`: the slice moves out by 10 % of
/// the radius. Chart.js takes one `offset` for all slices: the plugin
/// moves the one arc during the draw only, so the animations and the hit
/// test keep its place.
Plugin<Object?> sfExplode(int index) {
  var shift = Offset.zero;
  ArcElement arcOf(Object? chart) =>
      (chart! as Chart).getDatasetMeta(0).data[index] as ArcElement;
  return Plugin(
    id: 'sfExplode',
    beforeDatasetDraw: (chart, args, options) {
      final arc = arcOf(chart);
      shift = sfExplodeShift(arc);
      arc
        ..x = arc.x + shift.dx
        ..y = arc.y + shift.dy;
      return true;
    },
    afterDatasetDraw: (chart, args, options) {
      final arc = arcOf(chart);
      arc
        ..x = arc.x - shift.dx
        ..y = arc.y - shift.dy;
    },
  );
}

/// `DataLabelSettings(isVisible: true)`: the [text] lines of each visible
/// slice, 12 px. Inside, the lines are in the middle of the ring, black or
/// white by the brightness of the slice color. Outside
/// (`labelPosition: ChartDataLabelPosition.outside`), a connector line in
/// the slice color goes out by 10 % of the radius and 10 px to the side,
/// and the black lines follow it. [explode] is the index of the exploded
/// slice. A slice of less than [minAngle] degrees gets no label.
Plugin<Object?> sfPieLabels(
  List<String> Function(int index) text, {
  bool outside = false,
  int? explode,
  double minAngle = 0,
}) => Plugin(
  id: 'sfPieLabels',
  afterDatasetsDraw: (chart, args, options) {
    final c = chart as Chart;
    final ctx = c.ctx!
      ..save()
      ..font = toFont(sfLabelFont)
      ..textBaseline = CanvasTextBaseline.middle;
    for (final (i, element) in c.getDatasetMeta(0).data.indexed) {
      final arc = element as ArcElement;
      final angle = arc.endAngle - arc.startAngle;
      if (angle <= 0 || angle * 180 / math.pi < minAngle) continue;
      final center =
          Offset(arc.x, arc.y) +
          (i == explode ? sfExplodeShift(arc) : Offset.zero);
      final middle = (arc.startAngle + arc.endAngle) / 2;
      final direction = Offset(math.cos(middle), math.sin(middle));
      final lines = text(i);
      final color = sfSliceColor(i);
      double x;
      double y;
      if (outside) {
        final start = center + direction * arc.outerRadius;
        final end = center + direction * (arc.outerRadius * 1.1);
        final side = direction.dx >= 0 ? 1.0 : -1.0;
        ctx
          ..strokeStyle = color
          ..lineWidth = 1
          ..beginPath()
          ..moveTo(start.dx, start.dy)
          ..lineTo(end.dx, end.dy)
          ..lineTo(end.dx + side * 10, end.dy)
          ..stroke()
          ..fillStyle = Colors.black
          ..textAlign = side > 0 ? TextAlign.left : TextAlign.right;
        x = end.dx + side * 15;
        y = end.dy;
      } else {
        final point =
            center + direction * ((arc.innerRadius + arc.outerRadius) / 2);
        final r = (color.r * 255).round();
        final g = (color.g * 255).round();
        final b = (color.b * 255).round();
        final contrast = ((r * 299 + g * 587 + b * 114) / 1000).round();
        ctx
          ..fillStyle = contrast >= 128 ? Colors.black : Colors.white
          ..textAlign = TextAlign.center;
        x = point.dx;
        y = point.dy;
      }
      for (final (line, value) in lines.indexed) {
        ctx.fillText(value, x, y + (line - (lines.length - 1) / 2) * 15);
      }
    }
    ctx.restore();
  },
);

/// The chart of a circular demo: [height] px high, as wide as the page.
/// [config] gets `wide: true` when the chart is wider than high, for the
/// place of the legend.
class const SfPieBox({
  required final ChartConfig Function({required bool wide}) config,
  required final String semanticLabel,
  final double height = 320,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => SizedBox(
      height: height,
      child: ChartView(
        config: config(wide: constraints.maxWidth > height),
        semanticLabel: semanticLabel,
      ),
    ),
  );
}
// #enddocregion sf-pie-kit
