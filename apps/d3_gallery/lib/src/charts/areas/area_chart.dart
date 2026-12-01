// Original code, not ported from D3: Area chart example (@d3/area-chart/2).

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

final class const _StockDatum(final DateTime date, final double close);

List<_StockDatum> _generateStockSeries() {
  final start = DateTime.utc(2020, 1, 2);
  final rng = math.Random(108);
  var price = 78.0;
  final points = <_StockDatum>[];
  for (var i = 0; i < 220; i++) {
    final cycle = math.sin(i * 0.065) * 2.4 + math.cos(i * 0.025) * 1.5;
    final drift = 0.42 + (rng.nextDouble() - 0.47) * 5.2;
    price = (price + drift + cycle * 0.35).clamp(52.0, 215.0);
    points.add(_StockDatum(start.add(Duration(days: i * 5)), price));
  }
  return points;
}

final List<_StockDatum> _stockSeries = _generateStockSeries();

enum _AreaCurveMode(final String label, final CurveFactory factory) {
  linear('Linear', curveLinear),
  monotoneX('Monotone X', curveMonotoneX),
  natural('Natural', curveNatural),
  stepAfter('Step after', curveStepAfter),
}

/// Live miniature thumbnail for the Area chart gallery card.
class const AreaChartThumbnail({super.key}) extends StatelessWidget {
  /// Creates an [AreaChartThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _AreaThumbnailPainter(
        fillColor: const Color(0xFF4682B4),
        axisColor: scheme.outlineVariant,
      ),
    );
  }
}

class _AreaThumbnailPainter({
  required final Color fillColor,
  required final Color axisColor,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const pad = 10.0;
    final w = math.max<double>(1, size.width - pad * 2);
    final h = math.max<double>(1, size.height - pad * 2);

    final x = scaleUtc(
      domain: [_stockSeries.first.date, _stockSeries.last.date],
      range: [pad, pad + w],
    );
    final yMax = d3arr.maxBy<_StockDatum, double>(
      _stockSeries,
      (d) => d.close,
    )!;
    final y = scaleLinear(domain: [0, yMax * 1.08], range: [pad + h, pad]);

    final areaGen = area<_StockDatum>()
      ..x = ((d, _, _) => x(d.date))
      ..y0Const(pad + h)
      ..y1 = ((d, _, _) => y(d.close))
      ..curve = curveMonotoneX;

    canvas
      ..drawPath(
        areaGen.toUiPath(_stockSeries),
        Paint()..color = fillColor.withValues(alpha: 0.82),
      )
      ..drawLine(
        Offset(pad, pad + h),
        Offset(pad + w, pad + h),
        Paint()
          ..color = axisColor
          ..strokeWidth = 1,
      );
  }

  @override
  bool shouldRepaint(covariant _AreaThumbnailPainter oldDelegate) =>
      fillColor != oldDelegate.fillColor || axisColor != oldDelegate.axisColor;
}

/// Interactive filled stock price Area chart (`@d3/area-chart/2`).
class const AreaChartPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates an [AreaChartPage].
  this;

  @override
  State<AreaChartPage> createState() => _AreaChartPageState();
}

class _AreaChartPageState() extends State<AreaChartPage> {
  _AreaCurveMode _curveMode = _AreaCurveMode.linear;
  bool _showTopStroke = true;
  final ValueNotifier<int?> _hoveredIndex = ValueNotifier<int?>(null);
  final AxisPaintCache _axisCache = AxisPaintCache();
  final d3fmt.NumberFormat _priceFmt = d3fmt.format(r'$,.2f');
  final d3tfmt.TimeFormat _dateFmt = d3tfmt.utcFormat('%b %d, %Y');
  final d3arr.Bisector<_StockDatum, DateTime> _bisector = d3arr
      .bisector<_StockDatum, DateTime>((d) => d.date);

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
          for (final mode in _AreaCurveMode.values)
            ChoiceChip(
              label: Text(mode.label),
              selected: _curveMode == mode,
              onSelected: (_) => setState(() => _curveMode = mode),
            ),
          const SizedBox(width: 8),
          FilterChip(
            label: const Text('Top stroke'),
            selected: _showTopStroke,
            onSelected: (v) => setState(() => _showTopStroke = v),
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
          final pt = _stockSeries[idx];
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
              domain: [_stockSeries.first.date, _stockSeries.last.date],
              range: [marginLeft, marginLeft + plotW],
            );
            final targetDate = x.invert(local.dx);
            final i = _bisector
                .center(_stockSeries, targetDate)
                .clamp(0, _stockSeries.length - 1);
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
                painter: _AreaChartPainter(
                  curveFactory: _curveMode.factory,
                  showTopStroke: _showTopStroke,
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
          'flutter_d3_shape_port (area, lineY1, curves), '
          'flutter_d3_axis_port, flutter_d3_array_port (Bisector.center), '
          'and flutter_d3_time_format_port.',
    );
  }
}

class _AreaChartPainter({
  required final CurveFactory curveFactory,
  required final bool showTopStroke,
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
      domain: [_stockSeries.first.date, _stockSeries.last.date],
      range: [0, plotWidth],
    );
    final yMax = d3arr.maxBy<_StockDatum, double>(
      _stockSeries,
      (d) => d.close,
    )!;
    final y = scaleLinear(domain: [0, yMax * 1.06], range: [plotHeight, 0])
      ..nice();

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

    final steelBlue = colorScheme.brightness == Brightness.dark
        ? const Color(0xFF60A5FA)
        : const Color(0xFF4682B4);

    canvas
      ..save()
      ..translate(marginLeft, marginTop);

    final areaGen = area<_StockDatum>()
      ..x = ((d, _, _) => x(d.date))
      ..y0Const(y(0))
      ..y1 = ((d, _, _) => y(d.close))
      ..curve = curveFactory;

    canvas.drawPath(
      areaGen.toUiPath(_stockSeries),
      Paint()..color = steelBlue.withValues(alpha: 0.78),
    );

    if (showTopStroke) {
      canvas.drawPath(
        areaGen.lineY1().toUiPath(_stockSeries),
        Paint()
          ..color = steelBlue
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8
          ..strokeJoin = StrokeJoin.round,
      );
    }

    final idx = hoveredIndex.value;
    if (idx != null) {
      final pt = _stockSeries[idx];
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
  bool shouldRepaint(covariant _AreaChartPainter oldDelegate) =>
      curveFactory != oldDelegate.curveFactory ||
      showTopStroke != oldDelegate.showTopStroke ||
      colorScheme != oldDelegate.colorScheme;
}
