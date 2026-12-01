// Original code, not ported from D3: Line chart with missing data (@d3/line-chart-missing-data/2).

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

final class const _GapPoint(final DateTime date, final double? close);

List<_GapPoint> _generateSeriesWithGaps() {
  final start = DateTime.utc(2023, 1, 2);
  final rng = math.Random(108);
  var price = 142.0;
  final points = <_GapPoint>[];
  for (var i = 0; i < 160; i++) {
    final wave = math.sin(i * 0.09) * 2.4 + math.cos(i * 0.04) * 1.5;
    final drift = 0.22 + (rng.nextDouble() - 0.47) * 4.2;
    price = (price + drift + wave * 0.25).clamp(108.0, 248.0);
    final isGap =
        (i >= 24 && i <= 35) || (i >= 74 && i <= 92) || (i >= 122 && i <= 130);
    points.add(
      _GapPoint(start.add(Duration(days: i * 3)), isGap ? null : price),
    );
  }
  return points;
}

final List<_GapPoint> _gapSeries = _generateSeriesWithGaps();
final List<_GapPoint> _definedSeries = [
  for (final p in _gapSeries)
    if (p.close != null) p,
];

enum _GapCurveMode(final String label, final CurveFactory factory) {
  linear('Linear', curveLinear),
  monotoneX('Monotone X', curveMonotoneX),
  stepAfter('Step after', curveStepAfter),
}

void _drawDashedPath(
  Canvas canvas,
  Path path,
  Paint paint, {
  double dash = 5,
  double gap = 4,
}) {
  final dashed = Path();
  for (final metric in path.computeMetrics()) {
    var distance = 0.0;
    while (distance < metric.length) {
      final end = math.min<double>(distance + dash, metric.length);
      dashed.addPath(metric.extractPath(distance, end), Offset.zero);
      distance += dash + gap;
    }
  }
  canvas.drawPath(dashed, paint);
}

double? _interpolatedValueAt(int index) {
  final current = _gapSeries[index].close;
  if (current != null) return current;
  var left = index - 1;
  while (left >= 0 && _gapSeries[left].close == null) {
    left--;
  }
  var right = index + 1;
  while (right < _gapSeries.length && _gapSeries[right].close == null) {
    right++;
  }
  if (left < 0 || right >= _gapSeries.length) return null;
  final p0 = _gapSeries[left];
  final p1 = _gapSeries[right];
  final t =
      (_gapSeries[index].date.millisecondsSinceEpoch -
          p0.date.millisecondsSinceEpoch) /
      (p1.date.millisecondsSinceEpoch - p0.date.millisecondsSinceEpoch);
  return p0.close! + (p1.close! - p0.close!) * t;
}

/// Live miniature thumbnail for the Line chart with missing data gallery card.
class const LineMissingDataThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [LineMissingDataThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _LineMissingDataThumbnailPainter(
        strokeColor: const Color(0xFF4682B4),
        bridgeColor: scheme.outline,
        axisColor: scheme.outlineVariant,
      ),
    );
  }
}

class _LineMissingDataThumbnailPainter({
  required final Color strokeColor,
  required final Color bridgeColor,
  required final Color axisColor,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const pad = 10.0;
    final w = math.max<double>(1, size.width - pad * 2);
    final h = math.max<double>(1, size.height - pad * 2);

    final x = scaleUtc(
      domain: [_gapSeries.first.date, _gapSeries.last.date],
      range: [pad, pad + w],
    );
    final ext = d3arr.extentBy<_GapPoint, double>(
      _definedSeries,
      (d) => d.close!,
    )!;
    final y = scaleLinear(
      domain: [ext.$1 * 0.96, ext.$2 * 1.03],
      range: [pad + h, pad],
    );

    final bridgeGen = line<_GapPoint>()
      ..x = ((d, _, _) => x(d.date))
      ..y = ((d, _, _) => y(d.close!));

    final definedGen = line<_GapPoint>()
      ..defined = ((d, _, _) => d.close != null)
      ..x = ((d, _, _) => x(d.date))
      ..y = ((d, _, _) => y(d.close ?? 0));

    _drawDashedPath(
      canvas,
      bridgeGen.toUiPath(_definedSeries),
      Paint()
        ..color = bridgeColor.withValues(alpha: 0.6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
      dash: 3,
      gap: 3,
    );

    canvas
      ..drawPath(
        definedGen.toUiPath(_gapSeries),
        Paint()
          ..color = strokeColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.9
          ..strokeJoin = StrokeJoin.round,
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
  bool shouldRepaint(covariant _LineMissingDataThumbnailPainter oldDelegate) =>
      strokeColor != oldDelegate.strokeColor ||
      bridgeColor != oldDelegate.bridgeColor ||
      axisColor != oldDelegate.axisColor;
}

/// Interactive line chart with missing data (`@d3/line-chart-missing-data/2`).
class const LineMissingDataPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [LineMissingDataPage].
  this;

  @override
  State<LineMissingDataPage> createState() => _LineMissingDataPageState();
}

class _LineMissingDataPageState() extends State<LineMissingDataPage> {
  _GapCurveMode _curveMode = _GapCurveMode.linear;
  bool _showBridge = true;
  bool _highlightGapBands = true;
  final ValueNotifier<int?> _hoveredIndex = ValueNotifier<int?>(null);
  final AxisPaintCache _axisCache = AxisPaintCache();
  final d3fmt.NumberFormat _priceFmt = d3fmt.format(r'$,.2f');
  final d3tfmt.TimeFormat _dateFmt = d3tfmt.utcFormat('%b %d, %Y');
  final d3arr.Bisector<_GapPoint, DateTime> _bisector = d3arr
      .bisector<_GapPoint, DateTime>((d) => d.date);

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
          for (final mode in _GapCurveMode.values)
            ChoiceChip(
              label: Text(mode.label),
              selected: _curveMode == mode,
              onSelected: (_) => setState(() => _curveMode = mode),
            ),
          const SizedBox(width: 8),
          FilterChip(
            label: const Text('Interpolate gaps'),
            selected: _showBridge,
            onSelected: (v) => setState(() => _showBridge = v),
          ),
          FilterChip(
            label: const Text('Shade gaps'),
            selected: _highlightGapBands,
            onSelected: (v) => setState(() => _highlightGapBands = v),
          ),
        ],
      ),
      readout: ValueListenableBuilder<int?>(
        valueListenable: _hoveredIndex,
        builder: (context, idx, _) {
          if (idx == null) {
            return Text(
              'Move pointer across the chart to inspect defined points and '
              'missing-data gaps.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            );
          }
          final pt = _gapSeries[idx];
          final close = pt.close;
          final interp = _interpolatedValueAt(idx);
          return Wrap(
            spacing: 12,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                _dateFmt(pt.date),
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              if (close != null)
                Text(
                  'Close ${_priceFmt(close)}',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontFamily: 'monospace',
                    color: scheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                )
              else ...[
                Text(
                  'Missing data (gap)',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: scheme.error,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (_showBridge && interp != null)
                  Text(
                    'Interpolated ${_priceFmt(interp)}',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      fontFamily: 'monospace',
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
              ],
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
              domain: [_gapSeries.first.date, _gapSeries.last.date],
              range: [marginLeft, marginLeft + plotW],
            );
            final targetDate = x.invert(local.dx);
            final i = _bisector
                .center(_gapSeries, targetDate)
                .clamp(0, _gapSeries.length - 1);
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
                painter: _LineMissingDataPainter(
                  curveFactory: _curveMode.factory,
                  showBridge: _showBridge,
                  highlightGapBands: _highlightGapBands,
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
          'Uses Line.defined in flutter_d3_shape_port to break the stroke '
          'across null/NaN observations while optionally drawing a dashed '
          'linear interpolation over defined points underneath.',
    );
  }
}

class _LineMissingDataPainter({
  required final CurveFactory curveFactory,
  required final bool showBridge,
  required final bool highlightGapBands,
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
      domain: [_gapSeries.first.date, _gapSeries.last.date],
      range: [0, plotWidth],
    );
    final ext = d3arr.extentBy<_GapPoint, double>(
      _definedSeries,
      (d) => d.close!,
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

    // Optional shaded bands marking missing-data spans.
    if (highlightGapBands) {
      final bandPaint = Paint()
        ..color = colorScheme.errorContainer.withValues(alpha: 0.22);
      int? gapStart;
      for (var i = 0; i < _gapSeries.length; i++) {
        final missing = _gapSeries[i].close == null;
        if (missing && gapStart == null) {
          gapStart = math.max(0, i - 1);
        } else if (!missing && gapStart != null) {
          final x0 = x(_gapSeries[gapStart].date);
          final x1 = x(_gapSeries[i].date);
          canvas.drawRect(Rect.fromLTRB(x0, 0, x1, plotHeight), bandPaint);
          gapStart = null;
        }
      }
      if (gapStart != null) {
        final x0 = x(_gapSeries[gapStart].date);
        final x1 = x(_gapSeries.last.date);
        canvas.drawRect(Rect.fromLTRB(x0, 0, x1, plotHeight), bandPaint);
      }
    }

    // Optional dashed linear interpolation across missing segments.
    if (showBridge) {
      final bridgeGen = line<_GapPoint>()
        ..x = ((d, _, _) => x(d.date))
        ..y = ((d, _, _) => y(d.close!));
      _drawDashedPath(
        canvas,
        bridgeGen.toUiPath(_definedSeries),
        Paint()
          ..color = colorScheme.onSurfaceVariant.withValues(alpha: 0.5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round,
      );
    }

    final definedGen = line<_GapPoint>()
      ..defined = ((d, _, _) => d.close != null)
      ..x = ((d, _, _) => x(d.date))
      ..y = ((d, _, _) => y(d.close ?? 0))
      ..curve = curveFactory;

    canvas.drawPath(
      definedGen.toUiPath(_gapSeries),
      Paint()
        ..color = lineColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );

    final idx = hoveredIndex.value;
    if (idx != null) {
      final pt = _gapSeries[idx];
      final px = x(pt.date);
      canvas.drawLine(
        Offset(px, 0),
        Offset(px, plotHeight),
        Paint()
          ..color = colorScheme.outline
          ..strokeWidth = 1,
      );
      if (pt.close case final close?) {
        final py = y(close);
        canvas
          ..drawCircle(
            Offset(px, py),
            6,
            Paint()..color = colorScheme.surfaceContainerLowest,
          )
          ..drawCircle(
            Offset(px, py),
            4.2,
            Paint()..color = colorScheme.primary,
          );
      } else if (showBridge) {
        final interp = _interpolatedValueAt(idx);
        if (interp != null) {
          final py = y(interp);
          canvas
            ..drawCircle(
              Offset(px, py),
              5,
              Paint()..color = colorScheme.surfaceContainerLowest,
            )
            ..drawCircle(
              Offset(px, py),
              5,
              Paint()
                ..color = colorScheme.error
                ..style = PaintingStyle.stroke
                ..strokeWidth = 2,
            );
        }
      }
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _LineMissingDataPainter oldDelegate) =>
      curveFactory != oldDelegate.curveFactory ||
      showBridge != oldDelegate.showBridge ||
      highlightGapBands != oldDelegate.highlightGapBands ||
      colorScheme != oldDelegate.colorScheme;
}
