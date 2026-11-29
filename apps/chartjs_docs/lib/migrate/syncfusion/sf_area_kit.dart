// Original code, not ported from Chart.js: the Syncfusion parts of the area replicas.
// ignore_for_file: lines_longer_than_80_chars, public_member_api_docs
// #docregion sf-area-kit
import 'package:chartjs_docs/migrate/syncfusion/sf_bar_kit.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';
import 'package:material_ui/material_ui.dart';

/// An `AreaSeries` of [color]: a fill of [color] at [opacity] to the bottom
/// of the plot. Syncfusion draws a border of 2 px only where the series has
/// a `borderColor`: [border]. Syncfusion draws each series over the series
/// before it, and Chart.js draws the first dataset last: an [order] of
/// minus the index of the series gives the order of Syncfusion.
LineDataset sfArea(
  String name,
  List<DataPoint> points,
  Color color, {
  double opacity = 1,
  Color? border,
  double borderWidth = 2,
  FillTarget fill = .toStart,
  SteppedLine? stepped,
  CubicInterpolationMode? curve,
  LinearAxis? yAxis,
  int? order,
}) => LineDataset(
  label: name,
  order: order,
  data: .points(points),
  yAxis: yAxis,
  fill: fill,
  backgroundColor: .constant(
    .solid(color.withValues(alpha: color.a * opacity)),
  ),
  borderColor: .constant(.solid(border ?? color)),
  borderWidth: border == null ? 0 : borderWidth,
  stepped: stepped,
  cubicInterpolationMode: curve,
  pointRadius: const .constant(0),
  pointHoverRadius: const .constant(0),
  pointHitRadius: const .constant(8),
  // The marker of the tooltip takes this color.
  pointBackgroundColor: .constant(.solid(border ?? color.withValues(alpha: 1))),
);

/// `TooltipBehavior(enable: true)` of an area: the series name as the
/// header, a line and a marker, then [text] of the point nearest to the
/// pointer. With [header] false, it is `header: ''` and `canShowMarker:
/// false`. The label callback closes over [text]: a replica builds the
/// options once, in a top-level final, so they stay `==` across builds.
TooltipOptions sfAreaTooltip({
  required String Function(TooltipItem item) text,
  bool header = true,
}) => sfTooltip(text: text, header: header).merge(
  const TooltipOptions(
    mode: NearestInteractionMode(),
    intersect: false,
    axis: .xy,
    position: SfPointTipPositioner(),
    callbacks: TooltipCallbacks(labelColor: _pointMarker),
  ),
);

// The marker: a circle of the series color with a white border.
TooltipLabelStyle _pointMarker(TooltipModel tooltip, TooltipItem item) {
  final point = item.element! as PointElement;
  return TooltipLabelStyle(
    borderColor: const .solid(Colors.white),
    backgroundColor: (point.options! as PointOptions).backgroundColor!,
  );
}

/// The tooltip of Syncfusion points at the data point, from above.
final class const SfPointTipPositioner() extends TooltipPositioner {
  @override
  TooltipPosition? positionOf(
    TooltipModel tooltip,
    List<ActiveElement> items,
    Object? eventPosition,
  ) {
    if (items.isEmpty) return null;
    final point = items.first.element!;
    return TooltipPosition()
      ..x = point.x
      ..y = point.y
      ..xAlign = .center
      ..yAlign = .bottom;
  }
}

/// The y value of a tooltip item of a `DataPoint`.
num sfPointY(TooltipItem item) => (item.parsed! as JsObjectFace)['y']! as num;

/// The x value of a tooltip item of a `DataPoint`.
num sfPointX(TooltipItem item) => (item.parsed! as JsObjectFace)['x']! as num;

/// The time of a tooltip item of a `DataPoint.time`.
DateTime sfPointTime(TooltipItem item) =>
    DateTime.fromMillisecondsSinceEpoch(sfPointX(item).round());

/// The interaction of an area chart: the one point nearest to the pointer.
const ChartInteraction sfAreaInteraction = ChartInteraction(
  mode: NearestInteractionMode(),
  intersect: false,
  axis: .xy,
);

/// The legend icon of an `AreaSeries`: a filled mountain.
final class const SfAreaIcon() extends PathPointStyle {
  @override
  void addPath(
    CanvasRenderingContext2D ctx, {
    required double x,
    required double y,
    required double radius,
    required double rad,
    required bool rotated,
    required double? width,
  }) {
    final size = radius * 1.4;
    final left = x - size / 2;
    final bottom = y + size / 2;
    ctx
      ..moveTo(left, bottom)
      ..lineTo(left + size * 0.3, y - size * 0.1)
      ..lineTo(left + size * 0.55, y + size * 0.15)
      ..lineTo(left + size * 0.8, y - size / 2)
      ..lineTo(left + size, bottom)
      ..closePath();
  }
}

/// A `DateTimeAxis` of Syncfusion with no grid lines: the axis line, the
/// tick marks and the labels of [format] at each [unit]. With [shift], the
/// first and the last label stay inside the plot
/// (`EdgeLabelPlacement.shift`).
TimeAxis sfDateAxis({
  required TimeUnit unit,
  required String format,
  String? title,
  double? stepSize,
  bool shift = false,
}) => TimeAxis(
  .x,
  unit: unit,
  tooltipFormat: format,
  displayFormats: TimeDisplayFormats(
    day: unit == .day ? format : null,
    month: unit == .month ? format : null,
    year: unit == .year ? format : null,
  ),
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
    align: shift ? .inner : .center,
    autoSkipPadding: 12,
  ),
  border: const AxisBorder(color: ChartPaint.solid(Sf.axisLine)),
  title: title == null ? null : sfAxisTitle(title),
);
// #enddocregion sf-area-kit
