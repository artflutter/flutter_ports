// Original code, not ported from D3: Line chart example (@d3/line-chart/2).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_array_port/flutter_d3_array_port.dart' as d3arr;
import 'package:flutter_d3_axis_port/flutter_d3_axis_port.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:flutter_d3_shape_port/flutter_d3_shape_port.dart';
import 'package:flutter_d3_time_format_port/flutter_d3_time_format_port.dart'
    as d3tfmt;
import 'package:material_ui/material_ui.dart' hide Axis;

final class const _PricePoint(final DateTime date, final double close);

List<_PricePoint> _generateSeries() {
  final start = DateTime.utc(2024, 1, 2);
  final rng = math.Random(42);
  var price = 148.0;
  final points = <_PricePoint>[];
  for (var i = 0; i < 180; i++) {
    final wave = math.sin(i * 0.085) * 2.1 + math.cos(i * 0.03) * 1.4;
    final drift = 0.24 + (rng.nextDouble() - 0.48) * 4.4;
    price = (price + drift + wave * 0.25).clamp(112.0, 265.0);
    points.add(_PricePoint(start.add(Duration(days: i * 3)), price));
  }
  return points;
}

final List<_PricePoint> _seriesData = _generateSeries();

enum _LineCurveMode(final String label, final CurveFactory factory) {
  linear('Linear', curveLinear),
  monotoneX('Monotone X', curveMonotoneX),
  natural('Natural', curveNatural),
  stepAfter('Step after', curveStepAfter),
}

/// Live miniature thumbnail for the Line chart gallery card.
class const LineChartThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [LineChartThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _LineThumbnailPainter(
        strokeColor: const Color(0xFF4682B4),
        axisColor: scheme.outlineVariant,
        devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
      ),
    );
  }
}

class _LineThumbnailPainter({
  required final Color strokeColor,
  required final Color axisColor,

  /// The device pixel ratio of the view, for the alpha of the axis hairline.
  required final double devicePixelRatio,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const pad = 10.0;
    final w = math.max<double>(1, size.width - pad * 2);
    final h = math.max<double>(1, size.height - pad * 2);

    final x = scaleUtc(
      domain: [_seriesData.first.date, _seriesData.last.date],
      range: [pad, pad + w],
    );
    final extent = d3arr.extentBy<_PricePoint, double>(
      _seriesData,
      (d) => d.close,
    )!;
    final y = scaleLinear(
      domain: [extent.$1 * 0.96, extent.$2 * 1.03],
      range: [pad + h, pad],
    );

    final lineGen = line<_PricePoint>()
      ..x = ((d, _, _) => x(d.date))
      ..y = ((d, _, _) => y(d.close))
      ..curve = curveMonotoneX;

    final areaGen = area<_PricePoint>()
      ..x = ((d, _, _) => x(d.date))
      ..y0Const(pad + h)
      ..y1 = ((d, _, _) => y(d.close))
      ..curve = curveMonotoneX;

    canvas
      ..drawPath(
        areaGen.toUiPath(_seriesData),
        Paint()..color = strokeColor.withValues(alpha: 0.12),
      )
      ..drawPath(
        lineGen.toUiPath(_seriesData),
        Paint()
          ..color = strokeColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8
          ..strokeJoin = StrokeJoin.round,
      )
      // The axis is a hairline (width 0, one device pixel), the cheapest
      // stroke on the web renderer; the alpha scaled by width *
      // devicePixelRatio keeps the ink of the old 1 logical px line.
      ..drawLine(
        Offset(pad, pad + h),
        Offset(pad + w, pad + h),
        Paint()
          ..color = axisColor.withValues(
            alpha: (axisColor.a * devicePixelRatio).clamp(0.0, 1.0),
          )
          ..strokeWidth = 0,
      );
  }

  @override
  bool shouldRepaint(covariant _LineThumbnailPainter oldDelegate) =>
      strokeColor != oldDelegate.strokeColor ||
      axisColor != oldDelegate.axisColor ||
      devicePixelRatio != oldDelegate.devicePixelRatio;
}

/// Interactive time-series Line chart (`@d3/line-chart/2`).
class const LineChartPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [LineChartPage].
  this;

  @override
  State<LineChartPage> createState() => _LineChartPageState();
}

class _LineChartPageState() extends State<LineChartPage> {
  _LineCurveMode _curveMode = _LineCurveMode.monotoneX;
  bool _showAreaFill = true;
  final ValueNotifier<int?> _hoveredIndex = ValueNotifier<int?>(null);
  final AxisPaintCache _axisCache = AxisPaintCache();
  final d3fmt.NumberFormat _priceFmt = d3fmt.format(r'$,.2f');
  final d3tfmt.TimeFormat _dateFmt = d3tfmt.utcFormat('%b %d, %Y');
  final d3arr.Bisector<_PricePoint, DateTime> _bisector = d3arr
      .bisector<_PricePoint, DateTime>((d) => d.date);

  @override
  void dispose() {
    _hoveredIndex.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return GalleryChartScaffold(
      entry: widget.entry,
      controls: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'Curve',
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          for (final mode in _LineCurveMode.values)
            ChoiceChip(
              label: Text(mode.label),
              selected: _curveMode == mode,
              onSelected: (_) => setState(() => _curveMode = mode),
            ),
          const SizedBox(width: 8),
          FilterChip(
            label: const Text('Area wash'),
            selected: _showAreaFill,
            onSelected: (v) => setState(() => _showAreaFill = v),
          ),
        ],
      ),
      readout: ValueListenableBuilder<int?>(
        valueListenable: _hoveredIndex,
        builder: (context, idx, _) {
          if (idx == null) {
            return Text(
              'Move pointer across the chart to bisect the nearest closing '
              'price via d3-array Bisector.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            );
          }
          final pt = _seriesData[idx];
          return Row(
            children: [
              Text(
                _dateFmt(pt.date),
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(width: 12),
              Text(
                'Close ${_priceFmt(pt.close)}',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          );
        },
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          void updateHover(Offset local) {
            const marginLeft = 58.0;
            const marginRight = 24.0;
            final plotW = math.max<double>(
              1,
              size.width - marginLeft - marginRight,
            );
            if (local.dx < marginLeft || local.dx > marginLeft + plotW) {
              _hoveredIndex.value = null;
              return;
            }
            final x = scaleUtc(
              domain: [_seriesData.first.date, _seriesData.last.date],
              range: [marginLeft, marginLeft + plotW],
            );
            final targetDate = x.invert(local.dx);
            final i = _bisector
                .center(_seriesData, targetDate)
                .clamp(0, _seriesData.length - 1);
            _hoveredIndex.value = i;
          }

          return MouseRegion(
            onHover: (e) => updateHover(e.localPosition),
            onExit: (_) => _hoveredIndex.value = null,
            child: GestureDetector(
              onPanUpdate: (d) => updateHover(d.localPosition),
              onTapDown: (d) => updateHover(d.localPosition),
              child: CustomPaint(
                size: size,
                painter: _LineChartPainter(
                  curveFactory: _curveMode.factory,
                  showAreaFill: _showAreaFill,
                  hoveredIndex: _hoveredIndex,
                  colorScheme: scheme,
                  axisCache: _axisCache,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_scale_port (scaleUtc, scaleLinear), '
          'flutter_d3_shape_port (line, area, curves), flutter_d3_axis_port, '
          'flutter_d3_array_port (Bisector.center), and '
          'flutter_d3_time_format_port.',
    );
  }
}

class _LineChartPainter({
  required final CurveFactory curveFactory,
  required final bool showAreaFill,
  required final ValueNotifier<int?> hoveredIndex,
  required final ColorScheme colorScheme,
  required final AxisPaintCache axisCache,
}) extends CustomPainter {
  this : super(repaint: hoveredIndex);

  static final d3fmt.NumberFormat _yFmt = d3fmt.format(r'$,.0f');

  @override
  void paint(Canvas canvas, Size size) {
    const marginLeft = 58.0;
    const marginRight = 24.0;
    const marginTop = 24.0;
    const marginBottom = 38.0;

    final plotWidth = math.max<double>(
      40,
      size.width - marginLeft - marginRight,
    );
    final plotHeight = math.max<double>(
      40,
      size.height - marginTop - marginBottom,
    );

    final x = scaleUtc(
      domain: [_seriesData.first.date, _seriesData.last.date],
      range: [0, plotWidth],
    );
    final ext = d3arr.extentBy<_PricePoint, double>(
      _seriesData,
      (d) => d.close,
    )!;
    final y = scaleLinear(
      domain: [ext.$1 - 8, ext.$2 + 8],
      range: [plotHeight, 0],
    )..nice();

    final domainColor = colorScheme.onSurface.withValues(alpha: 0.65);
    final gridColor = colorScheme.outlineVariant.withValues(alpha: 0.55);
    final labelStyle = TextStyle(
      color: colorScheme.onSurface.withValues(alpha: 0.8),
      fontSize: 11,
      fontFamily: 'sans-serif',
    );

    final leftAxis = Axis.linear(AxisOrientation.left, y)
      ..ticksCount(6)
      ..tickSizeOuter = 0
      ..tickFormat = _yFmt.call;
    final bottomAxis = Axis.time(AxisOrientation.bottom, x)
      ..ticksCount(math.max(4, (plotWidth / 110).floor()))
      ..tickSizeOuter = 0;

    paintAxis(
      canvas,
      leftAxis.layout(),
      origin: const Offset(marginLeft, marginTop),
      cache: axisCache,
      style: AxisStyle(
        domainColor: domainColor,
        showDomain: false,
        showTicks: false,
        labelStyle: labelStyle,
        gridColor: gridColor,
        gridLength: plotWidth,
      ),
    );
    paintAxis(
      canvas,
      bottomAxis.layout(),
      origin: Offset(marginLeft, marginTop + plotHeight),
      cache: axisCache,
      style: AxisStyle(domainColor: domainColor, labelStyle: labelStyle),
    );

    final lineColor = colorScheme.brightness == Brightness.dark
        ? const Color(0xFF60A5FA)
        : const Color(0xFF4682B4);

    canvas
      ..save()
      ..translate(marginLeft, marginTop);

    if (showAreaFill) {
      final areaGen = area<_PricePoint>()
        ..x = ((d, _, _) => x(d.date))
        ..y0Const(plotHeight)
        ..y1 = ((d, _, _) => y(d.close))
        ..curve = curveFactory;
      canvas.drawPath(
        areaGen.toUiPath(_seriesData),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              lineColor.withValues(alpha: 0.24),
              lineColor.withValues(alpha: 0.01),
            ],
          ).createShader(Rect.fromLTWH(0, 0, plotWidth, plotHeight)),
      );
    }

    final lineGen = line<_PricePoint>()
      ..x = ((d, _, _) => x(d.date))
      ..y = ((d, _, _) => y(d.close))
      ..curve = curveFactory;

    canvas.drawPath(
      lineGen.toUiPath(_seriesData),
      Paint()
        ..color = lineColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );

    final idx = hoveredIndex.value;
    if (idx != null) {
      final pt = _seriesData[idx];
      final px = x(pt.date);
      final py = y(pt.close);
      canvas
        ..drawLine(
          Offset(px, 0),
          Offset(px, plotHeight),
          Paint()
            ..color = colorScheme.outline
            ..strokeWidth = 1,
        )
        ..drawCircle(
          Offset(px, py),
          6,
          Paint()..color = colorScheme.surfaceContainerLowest,
        )
        ..drawCircle(Offset(px, py), 4.2, Paint()..color = colorScheme.primary);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _LineChartPainter oldDelegate) =>
      curveFactory != oldDelegate.curveFactory ||
      showAreaFill != oldDelegate.showAreaFill ||
      colorScheme != oldDelegate.colorScheme;
}
