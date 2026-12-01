// Original code, not ported from D3: Area chart with missing data example (@d3/area-chart-missing-data/2).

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

final class const _NullableDatum(final DateTime date, final double? close);

List<_NullableDatum> _generateMissingSeries() {
  final start = DateTime.utc(2021, 1, 4);
  final rng = math.Random(77);
  var price = 122.0;
  final points = <_NullableDatum>[];
  for (var i = 0; i < 190; i++) {
    final wave = math.sin(i * 0.08) * 2.0 + math.cos(i * 0.03) * 1.2;
    final drift = 0.25 + (rng.nextDouble() - 0.48) * 4.8;
    price = (price + drift + wave * 0.3).clamp(74.0, 210.0);
    final isGap =
        (i >= 32 && i <= 45) || (i >= 88 && i <= 104) || (i >= 142 && i <= 152);
    points.add(
      _NullableDatum(start.add(Duration(days: i * 4)), isGap ? null : price),
    );
  }
  return points;
}

final List<_NullableDatum> _missingSeries = _generateMissingSeries();
final List<_NullableDatum> _definedOnly = _missingSeries
    .where((d) => d.close != null)
    .toList();

enum _GapCurveMode(final String label, final CurveFactory factory) {
  linear('Linear', curveLinear),
  monotoneX('Monotone X', curveMonotoneX),
  step('Step', curveStep),
}

/// Live miniature thumbnail for the Area chart with missing data gallery card.
class const AreaMissingDataThumbnail({super.key}) extends StatelessWidget {
  /// Creates an [AreaMissingDataThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _AreaMissingThumbnailPainter(
        fillColor: const Color(0xFF4682B4),
        bridgeColor: scheme.outlineVariant.withValues(alpha: 0.65),
        axisColor: scheme.outlineVariant,
      ),
    );
  }
}

class _AreaMissingThumbnailPainter({
  required final Color fillColor,
  required final Color bridgeColor,
  required final Color axisColor,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const pad = 10.0;
    final w = math.max<double>(1, size.width - pad * 2);
    final h = math.max<double>(1, size.height - pad * 2);

    final x = scaleUtc(
      domain: [_missingSeries.first.date, _missingSeries.last.date],
      range: [pad, pad + w],
    );
    final yMax = d3arr.maxBy<_NullableDatum, double>(
      _definedOnly,
      (d) => d.close!,
    )!;
    final y = scaleLinear(domain: [0, yMax * 1.08], range: [pad + h, pad]);

    final bridgeGen = area<_NullableDatum>()
      ..x = ((d, _, _) => x(d.date))
      ..y0Const(pad + h)
      ..y1 = ((d, _, _) => y(d.close!));

    final definedGen = area<_NullableDatum>()
      ..defined = ((d, _, _) => d.close != null)
      ..x = ((d, _, _) => x(d.date))
      ..y0Const(pad + h)
      ..y1 = ((d, _, _) => y(d.close ?? 0));

    canvas
      ..drawPath(bridgeGen.toUiPath(_definedOnly), Paint()..color = bridgeColor)
      ..drawPath(
        definedGen.toUiPath(_missingSeries),
        Paint()..color = fillColor.withValues(alpha: 0.85),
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
  bool shouldRepaint(covariant _AreaMissingThumbnailPainter oldDelegate) =>
      fillColor != oldDelegate.fillColor ||
      bridgeColor != oldDelegate.bridgeColor ||
      axisColor != oldDelegate.axisColor;
}

/// Interactive Area chart with `area.defined` missing-data gaps
/// (`@d3/area-chart-missing-data/2`).
class const AreaMissingDataPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates an [AreaMissingDataPage].
  this;

  @override
  State<AreaMissingDataPage> createState() => _AreaMissingDataPageState();
}

class _AreaMissingDataPageState() extends State<AreaMissingDataPage> {
  bool _showBridge = true;
  _GapCurveMode _curveMode = _GapCurveMode.linear;
  final ValueNotifier<int?> _hoveredIndex = ValueNotifier<int?>(null);
  final AxisPaintCache _axisCache = AxisPaintCache();
  final d3fmt.NumberFormat _priceFmt = d3fmt.format(r'$,.2f');
  final d3tfmt.TimeFormat _dateFmt = d3tfmt.utcFormat('%b %d, %Y');
  final d3arr.Bisector<_NullableDatum, DateTime> _bisector = d3arr
      .bisector<_NullableDatum, DateTime>((d) => d.date);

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
          FilterChip(
            label: const Text('Interpolated bridge'),
            selected: _showBridge,
            onSelected: (v) => setState(() => _showBridge = v),
          ),
          const SizedBox(width: 8),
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
        ],
      ),
      readout: ValueListenableBuilder<int?>(
        valueListenable: _hoveredIndex,
        builder: (context, idx, _) {
          if (idx == null) {
            return Text(
              'Hover across the chart to inspect measured values and missing '
              'observation gaps.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            );
          }
          final pt = _missingSeries[idx];
          return Row(
            children: [
              Text(
                _dateFmt(pt.date),
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(width: 12),
              if (pt.close case final value?)
                Text(
                  'Close ${_priceFmt(value)}',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontFamily: 'monospace',
                    color: scheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                )
              else
                Text(
                  'Missing observation (gap)',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: scheme.error,
                    fontWeight: FontWeight.w600,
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
              domain: [_missingSeries.first.date, _missingSeries.last.date],
              range: [marginLeft, marginLeft + plotW],
            );
            final target = x.invert(local.dx);
            final i = _bisector
                .center(_missingSeries, target)
                .clamp(0, _missingSeries.length - 1);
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
                painter: _AreaMissingDataPainter(
                  showBridge: _showBridge,
                  curveFactory: _curveMode.factory,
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
          'Built with flutter_d3_shape_port (area.defined) to break the '
          'primary steelblue area across null observations while optionally '
          'drawing a light gray interpolated bridge behind the gaps.',
    );
  }
}

class _AreaMissingDataPainter({
  required final bool showBridge,
  required final CurveFactory curveFactory,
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
      domain: [_missingSeries.first.date, _missingSeries.last.date],
      range: [0, plotWidth],
    );
    final yMax = d3arr.maxBy<_NullableDatum, double>(
      _definedOnly,
      (d) => d.close!,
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
    final bridgeColor = colorScheme.brightness == Brightness.dark
        ? const Color(0xFF334155)
        : const Color(0xFFCBD5E1);

    canvas
      ..save()
      ..translate(marginLeft, marginTop);

    if (showBridge) {
      final bridgeArea = area<_NullableDatum>()
        ..x = ((d, _, _) => x(d.date))
        ..y0Const(y(0))
        ..y1 = ((d, _, _) => y(d.close!))
        ..curve = curveFactory;
      canvas.drawPath(
        bridgeArea.toUiPath(_definedOnly),
        Paint()..color = bridgeColor,
      );
    }

    final definedArea = area<_NullableDatum>()
      ..defined = ((d, _, _) => d.close != null)
      ..x = ((d, _, _) => x(d.date))
      ..y0Const(y(0))
      ..y1 = ((d, _, _) => y(d.close ?? 0))
      ..curve = curveFactory;

    canvas
      ..drawPath(
        definedArea.toUiPath(_missingSeries),
        Paint()..color = steelBlue.withValues(alpha: 0.85),
      )
      ..drawPath(
        definedArea.lineY1().toUiPath(_missingSeries),
        Paint()
          ..color = steelBlue
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );

    final idx = hoveredIndex.value;
    if (idx != null) {
      final pt = _missingSeries[idx];
      final px = x(pt.date);
      canvas.drawLine(
        Offset(px, 0),
        Offset(px, plotHeight),
        Paint()
          ..color = pt.close == null ? colorScheme.error : colorScheme.outline
          ..strokeWidth = 1,
      );
      if (pt.close case final value?) {
        final py = y(value);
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
      }
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _AreaMissingDataPainter oldDelegate) =>
      showBridge != oldDelegate.showBridge ||
      curveFactory != oldDelegate.curveFactory ||
      colorScheme != oldDelegate.colorScheme;
}
