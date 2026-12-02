// Original code, not ported from D3: Line chart with tooltip (@d3/line-with-tooltip/2).

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_array_port/flutter_d3_array_port.dart';
import 'package:flutter_d3_axis_port/flutter_d3_axis_port.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_random_port/flutter_d3_random_port.dart';
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:flutter_d3_shape_port/flutter_d3_shape_port.dart';
import 'package:flutter_d3_time_format_port/flutter_d3_time_format_port.dart';
import 'package:material_ui/material_ui.dart' hide Axis;

final class const _StockPoint(final DateTime date, final double close);

enum _TimeWindow(final String label, final int days) {
  sixMonths('6M', 130),
  oneYear('1Y', 252),
  twoYears('2Y', 504),
}

final List<_StockPoint> _allStockData = _buildStockSeries();

List<_StockPoint> _buildStockSeries() {
  final rng = randomLcg(0.424242);
  final gauss = randomNormal.source(rng)(0.0005, 0.015);
  final points = <_StockPoint>[];
  var price = 148.0;
  var day = DateTime.utc(2024, 1, 2);
  var count = 0;
  while (count < 504) {
    if (day.weekday != DateTime.saturday && day.weekday != DateTime.sunday) {
      final seasonal = math.sin(count / 34.0) * 0.0022;
      price = math.max(92, price * (1 + gauss() + seasonal));
      points.add(_StockPoint(day, double.parse(price.toStringAsFixed(2))));
      count++;
    }
    day = day.add(const Duration(days: 1));
  }
  return points;
}

List<double> _movingAverage(List<_StockPoint> data, int window) {
  final out = List<double>.filled(data.length, 0);
  var sum = 0.0;
  for (var i = 0; i < data.length; i++) {
    sum += data[i].close;
    if (i >= window) sum -= data[i - window].close;
    final denom = math.min(i + 1, window);
    out[i] = sum / denom;
  }
  return out;
}

final Bisector<_StockPoint, DateTime> _dateBisector =
    bisector<_StockPoint, DateTime>((d) => d.date);

/// The fixed callout position of the thumbnail.
final ValueNotifier<int?> _thumbHoveredIndex = ValueNotifier<int?>(88);

/// Live miniature thumbnail for the Line chart with tooltip gallery card.
class const LineWithTooltipThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [LineWithTooltipThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final slice = _allStockData.sublist(_allStockData.length - 130);
    return CustomPaint(
      painter: _LineWithTooltipPainter(
        data: slice,
        movingAvg: null,
        colorScheme: scheme,
        axisCache: null,
        compact: true,
      ),
      foregroundPainter: _LineTooltipPainter(
        data: slice,
        hoveredIndex: _thumbHoveredIndex,
        colorScheme: scheme,
        compact: true,
        devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
      ),
    );
  }
}

/// Interactive Line chart with Canvas speech-bubble tooltip
/// (`@d3/line-with-tooltip/2`).
class const LineWithTooltipPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [LineWithTooltipPage].
  this;

  @override
  State<LineWithTooltipPage> createState() => _LineWithTooltipPageState();
}

class _LineWithTooltipPageState() extends State<LineWithTooltipPage> {
  _TimeWindow _window = _TimeWindow.oneYear;
  bool _showMovingAvg = true;
  final ValueNotifier<int?> _hoveredIndex = ValueNotifier<int?>(null);
  final AxisPaintCache _axisCache = AxisPaintCache();

  static final d3fmt.NumberFormat _priceFmt = d3fmt.format(r'$,.2f');
  static final d3fmt.NumberFormat _pctFmt = d3fmt.format('+.1%');
  static final TimeFormat _dateFmt = utcFormat('%b %d, %Y');

  List<_StockPoint> get _slice =>
      _allStockData.sublist(_allStockData.length - _window.days);

  @override
  void dispose() {
    _hoveredIndex.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final slice = _slice;
    final sma = _showMovingAvg ? _movingAverage(slice, 20) : null;

    return GalleryChartScaffold(
      entry: widget.entry,
      controls: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'Range',
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          for (final w in _TimeWindow.values)
            ChoiceChip(
              label: Text(w.label),
              selected: _window == w,
              onSelected: (_) {
                setState(() => _window = w);
                _hoveredIndex.value = null;
              },
            ),
          FilterChip(
            label: const Text('20-day avg'),
            selected: _showMovingAvg,
            onSelected: (v) => setState(() => _showMovingAvg = v),
          ),
        ],
      ),
      readout: ValueListenableBuilder<int?>(
        valueListenable: _hoveredIndex,
        builder: (context, idx, _) {
          if (idx == null || idx >= slice.length) {
            return Text(
              'Hover or drag across the line to bisect the nearest trading '
              'session and anchor the Canvas callout card.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            );
          }
          final pt = slice[idx];
          final change = (pt.close - slice.first.close) / slice.first.close;
          return Text(
            '${_dateFmt(pt.date)} · Close ${_priceFmt(pt.close)} '
            '(${_pctFmt(change)} vs period start)',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontFamily: 'monospace',
              color: scheme.onSurfaceVariant,
            ),
          );
        },
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          const marginLeft = 56.0;
          const marginRight = 24.0;
          final plotW = math.max<double>(
            20,
            size.width - marginLeft - marginRight,
          );
          final xScale = scaleUtc(
            domain: [slice.first.date, slice.last.date],
            range: [0, plotW],
          );

          void handlePointer(Offset local) {
            final px = (local.dx - marginLeft).clamp(0.0, plotW);
            final hoveredDate = xScale.invert(px);
            final i = _dateBisector.center(slice, hoveredDate);
            _hoveredIndex.value = i.clamp(0, slice.length - 1);
          }

          return MouseRegion(
            onHover: (e) => handlePointer(e.localPosition),
            onExit: (_) => _hoveredIndex.value = null,
            child: GestureDetector(
              onTapDown: (d) => handlePointer(d.localPosition),
              onPanUpdate: (d) => handlePointer(d.localPosition),
              child: CustomPaint(
                size: size,
                painter: _LineWithTooltipPainter(
                  data: slice,
                  movingAvg: sma,
                  colorScheme: scheme,
                  axisCache: _axisCache,
                  compact: false,
                ),
                foregroundPainter: _LineTooltipPainter(
                  data: slice,
                  hoveredIndex: _hoveredIndex,
                  colorScheme: scheme,
                  compact: false,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_array_port (Bisector.center), '
          'flutter_d3_scale_port (scaleUtc, scaleLinear), '
          'flutter_d3_axis_port, flutter_d3_shape_port (line), '
          'flutter_d3_format_port, and flutter_d3_time_format_port '
          '(utcFormat).',
    );
  }
}

/// The plot rectangle and the scales of one painted size.
final class _LinePlot(
  final double marginLeft,
  final double marginTop,
  final double plotW,
  final double plotH,
  final ScaleTime<double> x,
  final ScaleLinear<double> y,
);

_LinePlot _linePlot(
  List<_StockPoint> data,
  Size size, {
  required bool compact,
}) {
  final marginLeft = compact ? 8.0 : 56.0;
  final marginRight = compact ? 8.0 : 24.0;
  final marginTop = compact ? 12.0 : 28.0;
  final marginBottom = compact ? 10.0 : 38.0;

  final plotW = math.max<double>(20, size.width - marginLeft - marginRight);
  final plotH = math.max<double>(20, size.height - marginTop - marginBottom);

  var minY = double.infinity;
  var maxY = double.negativeInfinity;
  for (final d in data) {
    if (d.close < minY) minY = d.close;
    if (d.close > maxY) maxY = d.close;
  }
  final padY = (maxY - minY) * 0.1;

  final x = scaleUtc(
    domain: [data.first.date, data.last.date],
    range: [0, plotW],
  );
  final y = scaleLinear(domain: [minY - padY, maxY + padY], range: [plotH, 0])
    ..nice();
  return _LinePlot(marginLeft, marginTop, plotW, plotH, x, y);
}

/// The polyline through the [count] points `(px(i), py(i))` as segments for
/// `drawRawPoints`, four values each.
Float32List _polylineSegments(
  int count,
  double Function(int i) px,
  double Function(int i) py,
) {
  final segments = Float32List(math.max(0, count - 1) * 4);
  if (count == 0) return segments;
  var prevX = px(0);
  var prevY = py(0);
  for (var i = 1, j = 0; i < count; i++, j += 4) {
    final nextX = px(i);
    final nextY = py(i);
    segments
      ..[j] = prevX
      ..[j + 1] = prevY
      ..[j + 2] = nextX
      ..[j + 3] = nextY;
    prevX = nextX;
    prevY = nextY;
  }
  return segments;
}

/// Paints the axes, the area, the average and the price line; the hover
/// callout is [_LineTooltipPainter], so a hover repaints only that layer.
class _LineWithTooltipPainter({
  required final List<_StockPoint> data,
  required final List<double>? movingAvg,
  required final ColorScheme colorScheme,
  required final AxisPaintCache? axisCache,
  required final bool compact,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final _LinePlot(:marginLeft, :marginTop, :plotW, :plotH, :x, :y) =
        _linePlot(data, size, compact: compact);

    if (!compact) {
      final yAxis = Axis.linear(AxisOrientation.left, y)
        ..ticksCount(6)
        ..tickSizeOuter = 0
        ..tickFormat = (v) => '\$${v.round()}';
      paintAxis(
        canvas,
        yAxis.layout(),
        origin: Offset(marginLeft, marginTop),
        cache: axisCache,
        style: AxisStyle(
          showDomain: false,
          showTicks: false,
          gridColor: colorScheme.outlineVariant.withValues(alpha: 0.45),
          gridLength: plotW,
          labelStyle: TextStyle(
            color: colorScheme.onSurfaceVariant,
            fontSize: 11,
          ),
        ),
      );

      final xAxis = Axis.time(AxisOrientation.bottom, x)
        ..ticksCount(6)
        ..tickSizeOuter = 0;
      paintAxis(
        canvas,
        xAxis.layout(),
        origin: Offset(marginLeft, marginTop + plotH),
        cache: axisCache,
        style: AxisStyle(
          domainColor: colorScheme.outlineVariant,
          labelStyle: TextStyle(
            color: colorScheme.onSurfaceVariant,
            fontSize: 11,
          ),
        ),
      );
    }

    canvas
      ..save()
      ..translate(marginLeft, marginTop);

    // Subtle gradient fill beneath the price curve.
    final areaGen = area<_StockPoint>()
      ..x = ((d, _, _) => x(d.date))
      ..y0 = ((_, _, _) => plotH)
      ..y1 = ((d, _, _) => y(d.close));
    final areaPath = areaGen.toUiPath(data);
    canvas.drawPath(
      areaPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            colorScheme.primary.withValues(alpha: 0.18),
            colorScheme.primary.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromLTWH(0, 0, plotW, plotH)),
    );

    // Optional 20-day moving average.
    if (movingAvg case final sma?) {
      // As straight segments with flat ends in one drawRawPoints call: a
      // stroked path with joins costs far more to render on the web.
      canvas.drawRawPoints(
        ui.PointMode.lines,
        _polylineSegments(sma.length, (i) => x(data[i].date), (i) => y(sma[i])),
        Paint()
          ..color = colorScheme.tertiary.withValues(alpha: 0.72)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..strokeCap = StrokeCap.butt,
      );
    }

    // Main price curve.
    if (compact) {
      final lineGen = line<_StockPoint>()
        ..x = ((d, _, _) => x(d.date))
        ..y = ((d, _, _) => y(d.close));
      canvas.drawPath(
        lineGen.toUiPath(data),
        Paint()
          ..color = colorScheme.primary
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..strokeJoin = StrokeJoin.round,
      );
    } else {
      // The page line as straight segments with flat ends in one
      // drawRawPoints call, as the moving average.
      canvas.drawRawPoints(
        ui.PointMode.lines,
        _polylineSegments(
          data.length,
          (i) => x(data[i].date),
          (i) => y(data[i].close),
        ),
        Paint()
          ..color = colorScheme.primary
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.1
          ..strokeCap = StrokeCap.butt,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _LineWithTooltipPainter oldDelegate) =>
      data != oldDelegate.data ||
      movingAvg != oldDelegate.movingAvg ||
      colorScheme != oldDelegate.colorScheme ||
      compact != oldDelegate.compact;
}

/// Paints the hairline, the focus point and the callout of the hovered day.
class _LineTooltipPainter({
  required final List<_StockPoint> data,
  required final ValueNotifier<int?> hoveredIndex,
  required final ColorScheme colorScheme,
  required final bool compact,

  /// The device pixel ratio of the view, for the alpha of the thumbnail
  /// hairline.
  final double devicePixelRatio = 1,
}) extends CustomPainter {
  this : super(repaint: hoveredIndex);

  static final d3fmt.NumberFormat _priceFmt = d3fmt.format(r'$,.2f');
  static final d3fmt.NumberFormat _pctFmt = d3fmt.format('+.1%');
  static final TimeFormat _dateFmt = utcFormat('%b %d, %Y');

  @override
  void paint(Canvas canvas, Size size) {
    final idx = hoveredIndex.value;
    if (idx == null || idx < 0 || idx >= data.length) return;
    final _LinePlot(:marginLeft, :marginTop, :plotW, :plotH, :x, :y) =
        _linePlot(data, size, compact: compact);

    canvas
      ..save()
      ..translate(marginLeft, marginTop);

    // Callout speech-bubble tooltip.
    final pt = data[idx];
    final px = x(pt.date);
    final py = y(pt.close);

    // Vertical hairline and focus point ring. A thumbnail draws the line as
    // a true hairline (width 0, one device pixel), the cheapest stroke on the
    // web renderer; the alpha scaled by width * devicePixelRatio keeps the
    // ink of the old 1 logical px line.
    canvas
      ..drawLine(
        Offset(px, 0),
        Offset(px, plotH),
        Paint()
          ..color = colorScheme.onSurface.withValues(
            alpha: compact ? (0.22 * devicePixelRatio).clamp(0.0, 1.0) : 0.22,
          )
          ..strokeWidth = compact ? 0 : 1.0,
      )
      ..drawCircle(
        Offset(px, py),
        compact ? 3.2 : 5.2,
        Paint()..color = colorScheme.surfaceContainerLowest,
      )
      ..drawCircle(
        Offset(px, py),
        compact ? 2.2 : 3.6,
        Paint()..color = colorScheme.primary,
      );

    if (compact) {
      // Miniature speech bubble indicator for the card thumbnail.
      final bx = (px - 22).clamp(4.0, plotW - 48);
      final by = math.max<double>(2, py - 24);
      final bubble = RRect.fromRectAndRadius(
        Rect.fromLTWH(bx, by, 44, 16),
        const Radius.circular(4),
      );
      canvas
        ..drawRRect(bubble, Paint()..color = colorScheme.inverseSurface)
        ..drawLine(
          Offset(bx + 8, by + 8),
          Offset(bx + 36, by + 8),
          Paint()
            ..color = colorScheme.onInverseSurface
            ..strokeWidth = 2
            ..strokeCap = StrokeCap.round,
        );
    } else {
      _paintCalloutBubble(
        canvas: canvas,
        anchor: Offset(px, py),
        plotW: plotW,
        plotH: plotH,
        point: pt,
        basePrice: data.first.close,
      );
    }

    canvas.restore();
  }

  void _paintCalloutBubble({
    required Canvas canvas,
    required Offset anchor,
    required double plotW,
    required double plotH,
    required _StockPoint point,
    required double basePrice,
  }) {
    final pct = (point.close - basePrice) / basePrice;
    final dateTp = TextPainter(
      text: TextSpan(
        text: _dateFmt(point.date),
        style: TextStyle(
          color: colorScheme.onSurfaceVariant,
          fontSize: 11,
          fontWeight: FontWeight.w500,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final priceTp = TextPainter(
      text: TextSpan(
        children: [
          TextSpan(
            text: _priceFmt(point.close),
            style: TextStyle(
              color: colorScheme.onSurface,
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              fontFamily: 'monospace',
            ),
          ),
          TextSpan(
            text: '  ${_pctFmt(pct)}',
            style: TextStyle(
              color: pct >= 0
                  ? const Color(0xFF15803D)
                  : const Color(0xFFB91C1C),
              fontSize: 11,
              fontWeight: FontWeight.w600,
              fontFamily: 'monospace',
            ),
          ),
        ],
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    const padX = 11.0;
    const padY = 8.0;
    const notchH = 7.0;
    const gap = 8.0;

    final boxW = math.max(dateTp.width, priceTp.width) + padX * 2;
    final boxH = dateTp.height + 3 + priceTp.height + padY * 2;

    final placeAbove = anchor.dy > boxH + notchH + gap + 6;
    final boxTop = placeAbove
        ? anchor.dy - gap - notchH - boxH
        : anchor.dy + gap + notchH;
    final boxLeft = (anchor.dx - boxW / 2).clamp(2.0, plotW - boxW - 2);
    final notchX = anchor.dx.clamp(boxLeft + 14, boxLeft + boxW - 14);

    // Build unified rounded-rect + triangular notch speech bubble path.
    const r = 8.0;
    final right = boxLeft + boxW;
    final bottom = boxTop + boxH;
    final path = Path();
    if (placeAbove) {
      path
        ..moveTo(boxLeft + r, boxTop)
        ..lineTo(right - r, boxTop)
        ..quadraticBezierTo(right, boxTop, right, boxTop + r)
        ..lineTo(right, bottom - r)
        ..quadraticBezierTo(right, bottom, right - r, bottom)
        ..lineTo(notchX + 6, bottom)
        ..lineTo(notchX, bottom + notchH)
        ..lineTo(notchX - 6, bottom)
        ..lineTo(boxLeft + r, bottom)
        ..quadraticBezierTo(boxLeft, bottom, boxLeft, bottom - r)
        ..lineTo(boxLeft, boxTop + r)
        ..quadraticBezierTo(boxLeft, boxTop, boxLeft + r, boxTop)
        ..close();
    } else {
      path
        ..moveTo(boxLeft + r, boxTop)
        ..lineTo(notchX - 6, boxTop)
        ..lineTo(notchX, boxTop - notchH)
        ..lineTo(notchX + 6, boxTop)
        ..lineTo(right - r, boxTop)
        ..quadraticBezierTo(right, boxTop, right, boxTop + r)
        ..lineTo(right, bottom - r)
        ..quadraticBezierTo(right, bottom, right - r, bottom)
        ..lineTo(boxLeft + r, bottom)
        ..quadraticBezierTo(boxLeft, bottom, boxLeft, bottom - r)
        ..lineTo(boxLeft, boxTop + r)
        ..quadraticBezierTo(boxLeft, boxTop, boxLeft + r, boxTop)
        ..close();
    }

    canvas
      ..drawShadow(path, Colors.black.withValues(alpha: 0.2), 6, false)
      ..drawPath(path, Paint()..color = colorScheme.surfaceContainerLowest)
      ..drawPath(
        path,
        Paint()
          ..color = colorScheme.outlineVariant
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1,
      );

    dateTp.paint(canvas, Offset(boxLeft + padX, boxTop + padY));
    priceTp.paint(
      canvas,
      Offset(boxLeft + padX, boxTop + padY + dateTp.height + 3),
    );
  }

  @override
  bool shouldRepaint(covariant _LineTooltipPainter oldDelegate) =>
      data != oldDelegate.data ||
      hoveredIndex != oldDelegate.hoveredIndex ||
      colorScheme != oldDelegate.colorScheme ||
      compact != oldDelegate.compact ||
      devicePixelRatio != oldDelegate.devicePixelRatio;
}
