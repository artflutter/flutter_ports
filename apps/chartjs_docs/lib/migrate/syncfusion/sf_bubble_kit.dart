// Original code, not ported from Chart.js: the Syncfusion parts of the bubble replicas.
// ignore_for_file: lines_longer_than_80_chars
// #docregion sf-bubble-kit
import 'package:chartjs_docs/migrate/syncfusion/sf_area_kit.dart';
import 'package:chartjs_docs/migrate/syncfusion/sf_bar_kit.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';
import 'package:material_ui/material_ui.dart';

/// The radius in pixels of a bubble of [size]: `BubbleSeries` scales the
/// size from [min] to [max] by the largest size [maxSize] of the series,
/// and draws a circle of twice that radius.
double sfBubbleRadius(
  num size,
  num maxSize, {
  double min = 3,
  double max = 10,
}) => 2 * (min + (max - min) * size / maxSize);

/// A `BubbleSeries` of [color] at [opacity], with the bubbles of [points]
/// (`DataPoint.bubble` with the radius of [sfBubbleRadius]).
BubbleDataset sfBubbles(
  String name,
  List<DataPoint> points,
  Color color, {
  double opacity = 0.7,
  int? order,
}) => BubbleDataset(
  label: name,
  data: points,
  order: order,
  backgroundColor: .constant(.solid(color.withValues(alpha: opacity))),
  borderColor: .constant(.solid(color)),
  borderWidth: 0,
  hoverBackgroundColor: .constant(.solid(color.withValues(alpha: opacity))),
  hoverBorderWidth: 0,
  hoverRadius: 0,
);

/// The interaction of a bubble chart: the bubble under the pointer.
const ChartInteraction sfBubbleInteraction = ChartInteraction(
  mode: NearestInteractionMode(),
  intersect: true,
);

/// `TooltipBehavior(enable: true)` of a bubble: [header] and [text] of the
/// bubble under the pointer. The label callback closes over [text]: a
/// replica builds the options once, in a top-level final.
TooltipOptions sfBubbleTooltip({
  required List<String> Function(TooltipItem item) text,
  bool header = true,
}) => sfAreaTooltip(text: (item) => '', header: header).merge(
  TooltipOptions(
    mode: const NearestInteractionMode(),
    intersect: true,
    callbacks: TooltipCallbacks(
      label: (tooltip, item) => text(item),
      labelColor: _bubbleMarker,
    ),
  ),
);

// The marker: a circle of the bubble color with a white border.
TooltipLabelStyle _bubbleMarker(TooltipModel tooltip, TooltipItem item) {
  final point = item.element! as PointElement;
  final fill = (point.options! as PointOptions).backgroundColor!;
  return TooltipLabelStyle(
    borderColor: const .solid(Colors.white),
    backgroundColor: fill,
  );
}

/// A `NumericAxis` of Syncfusion under the bubbles: the axis line and the
/// tick marks, no grid lines, from [min] to [max].
LinearAxis sfNumericXAxis({
  double? min,
  double? max,
  double? stepSize,
  String? title,
  TickCallback? callback,
}) => LinearAxis(
  .x,
  min: min,
  max: max,
  grid: const AxisGrid(
    drawOnChartArea: false,
    color: .constant(.solid(Sf.axisLine)),
    tickLength: 5,
  ),
  ticks: AxisTicks(
    stepSize: stepSize,
    color: const .constant(.solid(Sf.text)),
    font: const .constant(sfLabelFont),
    padding: 5,
    maxRotation: 0,
    callback: callback ?? sfNumberTick,
  ),
  border: const AxisBorder(color: ChartPaint.solid(Sf.axisLine)),
  title: title == null ? null : sfAxisTitle(title),
);
// #enddocregion sf-bubble-kit
