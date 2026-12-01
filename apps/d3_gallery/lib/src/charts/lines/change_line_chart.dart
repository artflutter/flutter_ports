// Original code, not ported from D3: Change line chart (@d3/change-line-chart/2).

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

final class const _EquityPoint(final DateTime date, final double close);

List<_EquityPoint> _generateEquitySeries() {
  final start = DateTime.utc(2020, 1, 6);
  final rng = math.Random(2025);
  var price = 74.0;
  final points = <_EquityPoint>[];
  for (var i = 0; i < 240; i++) {
    final t = i / 240.0;
    // Realistic multi-year trend with a 2022 drawdown and subsequent rally.
    final drawdown = -math.exp(-math.pow((t - 0.54) / 0.13, 2)) * 0.65;
    final rally = math.sin(i * 0.06) * 0.9 + math.cos(i * 0.025) * 0.6;
    final step =
        0.55 + drawdown + rally * 0.35 + (rng.nextDouble() - 0.48) * 3.8;
    price = (price + step).clamp(52.0, 245.0);
    points.add(_EquityPoint(start.add(Duration(days: i * 7)), price));
  }
  return points;
}

final List<_EquityPoint> _equityData = _generateEquitySeries();

final class const _BaselinePreset(final String label, final int index);

final List<_BaselinePreset> _baselinePresets = [
  const _BaselinePreset('Start', 0),
  const _BaselinePreset('2021', 52),
  const _BaselinePreset('2022 Dip', 128),
  const _BaselinePreset('Midpoint', 120),
  const _BaselinePreset('2023', 156),
];

/// Live miniature thumbnail for the Change line chart gallery card.
class const ChangeLineThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [ChangeLineThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _ChangeLineThumbnailPainter(
        strokeColor: const Color(0xFF4682B4),
        baselineColor: scheme.onSurface.withValues(alpha: 0.45),
      ),
    );
  }
}

class _ChangeLineThumbnailPainter({
  required final Color strokeColor,
  required final Color baselineColor,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const pad = 10.0;
    final w = math.max<double>(1, size.width - pad * 2);
    final h = math.max<double>(1, size.height - pad * 2);

    final base = _equityData[84].close;
    final x = scaleUtc(
      domain: [_equityData.first.date, _equityData.last.date],
      range: [pad, pad + w],
    );
    final ext = d3arr.extentBy<_EquityPoint, double>(
      _equityData,
      (d) => d.close / base,
    )!;
    final y = scaleLog(
      domain: [ext.$1 * 0.92, ext.$2 * 1.08],
      range: [pad + h, pad],
    );

    final zeroY = y(1.0);
    final lineGen = line<_EquityPoint>()
      ..x = ((d, _, _) => x(d.date))
      ..y = ((d, _, _) => y(d.close / base));

    canvas
      ..drawLine(
        Offset(pad, zeroY),
        Offset(pad + w, zeroY),
        Paint()
          ..color = baselineColor
          ..strokeWidth = 1.1,
      )
      ..drawPath(
        lineGen.toUiPath(_equityData),
        Paint()
          ..color = strokeColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.9
          ..strokeJoin = StrokeJoin.round,
      );
  }

  @override
  bool shouldRepaint(covariant _ChangeLineThumbnailPainter oldDelegate) =>
      strokeColor != oldDelegate.strokeColor ||
      baselineColor != oldDelegate.baselineColor;
}

/// Interactive relative change line chart (`@d3/change-line-chart/2`).
class const ChangeLinePage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [ChangeLinePage].
  this;

  @override
  State<ChangeLinePage> createState() => _ChangeLinePageState();
}

class _ChangeLinePageState() extends State<ChangeLinePage> {
  int _baselineIndex = 84;
  bool _showSemanticFill = true;
  final ValueNotifier<int?> _hoveredIndex = ValueNotifier<int?>(null);
  final AxisPaintCache _axisCache = AxisPaintCache();
  final d3fmt.NumberFormat _priceFmt = d3fmt.format(r'$,.2f');
  final d3fmt.NumberFormat _pctFmt = d3fmt.format('+.1%');
  final d3tfmt.TimeFormat _dateFmt = d3tfmt.utcFormat('%b %d, %Y');
  final d3arr.Bisector<_EquityPoint, DateTime> _bisector = d3arr
      .bisector<_EquityPoint, DateTime>((d) => d.date);

  @override
  void dispose() {
    _hoveredIndex.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final basePoint = _equityData[_baselineIndex];

    return GalleryChartScaffold(
      entry: widget.entry,
      controls: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Baseline',
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              for (final preset in _baselinePresets)
                ChoiceChip(
                  label: Text(preset.label),
                  selected: _baselineIndex == preset.index,
                  onSelected: (_) =>
                      setState(() => _baselineIndex = preset.index),
                ),
              const SizedBox(width: 8),
              FilterChip(
                label: const Text('Gain/loss tint'),
                selected: _showSemanticFill,
                onSelected: (v) => setState(() => _showSemanticFill = v),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Text(
                'Base date: ${_dateFmt(basePoint.date)} '
                '(${_priceFmt(basePoint.close)})',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Slider(
                  value: _baselineIndex.toDouble(),
                  max: (_equityData.length - 1).toDouble(),
                  onChanged: (v) => setState(() => _baselineIndex = v.round()),
                ),
              ),
            ],
          ),
        ],
      ),
      readout: ValueListenableBuilder<int?>(
        valueListenable: _hoveredIndex,
        builder: (context, idx, _) {
          if (idx == null) {
            return Text(
              'Scrub the baseline slider or hover over the chart to compare '
              'relative percentage change on a logarithmic scale.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            );
          }
          final pt = _equityData[idx];
          final change = pt.close / basePoint.close - 1.0;
          final isUp = change >= 0;
          final deltaColor = isUp
              ? const Color(0xFF16A34A)
              : const Color(0xFFDC2626);
          return Wrap(
            spacing: 14,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                _dateFmt(pt.date),
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              Text(
                _priceFmt(pt.close),
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.onSurfaceVariant,
                ),
              ),
              Text(
                '${_pctFmt(change)} vs ${_dateFmt(basePoint.date)}',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  color: deltaColor,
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
            const marginLeft = 64.0;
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
              domain: [_equityData.first.date, _equityData.last.date],
              range: [marginLeft, marginLeft + plotW],
            );
            final targetDate = x.invert(local.dx);
            final i = _bisector
                .center(_equityData, targetDate)
                .clamp(0, _equityData.length - 1);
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
                painter: _ChangeLinePainter(
                  baselineIndex: _baselineIndex,
                  showSemanticFill: _showSemanticFill,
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
          'Uses scaleLog so doubling (+100%) and halving (−50%) span identical '
          'vertical distances around the 0% reference rule, formatted via '
          'd3-format ("+.0%").',
    );
  }
}

class _ChangeLinePainter({
  required final int baselineIndex,
  required final bool showSemanticFill,
  required final ValueNotifier<int?> hoveredIndex,
  required final ColorScheme colorScheme,
  required final AxisPaintCache axisCache,
}) extends CustomPainter {
  this : super(repaint: hoveredIndex);

  static final d3fmt.NumberFormat _axisPctFmt = d3fmt.format('+.0%');

  static String _formatRatioTick(num v) {
    final diff = v.toDouble() - 1.0;
    if (diff.abs() < 1e-6) return '0%';
    return _axisPctFmt(diff);
  }

  @override
  void paint(Canvas canvas, Size size) {
    const marginLeft = 64.0;
    const marginRight = 24.0;
    const marginTop = 26.0;
    const marginBottom = 38.0;

    final plotWidth = math.max<double>(
      40,
      size.width - marginLeft - marginRight,
    );
    final plotHeight = math.max<double>(
      40,
      size.height - marginTop - marginBottom,
    );

    final basePoint = _equityData[baselineIndex];
    final basePrice = basePoint.close;

    final x = scaleUtc(
      domain: [_equityData.first.date, _equityData.last.date],
      range: [0, plotWidth],
    );
    final ext = d3arr.extentBy<_EquityPoint, double>(
      _equityData,
      (d) => d.close / basePrice,
    )!;
    final low = math.min<double>(ext.$1 * 0.92, 0.85);
    final high = math.max<double>(ext.$2 * 1.08, 1.15);
    final y = scaleLog(domain: [low, high], range: [plotHeight, 0]);

    // Choose clean multiplicative ticks on the log scale (like Observable).
    const candidates = <double>[
      0.2,
      0.25,
      0.3,
      0.4,
      0.5,
      0.6,
      0.7,
      0.8,
      0.9,
      1,
      1.2,
      1.4,
      1.6,
      1.8,
      2,
      2.5,
      3,
      4,
      5,
    ];
    final tickVals = <num>[
      for (final c in candidates)
        if (c >= low && c <= high) c,
    ];

    final domainColor = colorScheme.onSurface.withValues(alpha: 0.65);
    final gridColor = colorScheme.outlineVariant.withValues(alpha: 0.5);
    final labelStyle = TextStyle(
      color: colorScheme.onSurface.withValues(alpha: 0.8),
      fontSize: 11,
      fontFamily: 'sans-serif',
    );

    final leftAxis = Axis.log(AxisOrientation.left, y)
      ..tickValues = tickVals
      ..tickSizeOuter = 0
      ..tickFormat = _formatRatioTick;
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
    final zeroY = y(1.0);
    final baseX = x(basePoint.date);

    canvas
      ..save()
      ..translate(marginLeft, marginTop);

    if (showSemanticFill) {
      final areaGen = area<_EquityPoint>()
        ..x = ((d, _, _) => x(d.date))
        ..y0Const(zeroY)
        ..y1 = ((d, _, _) => y(d.close / basePrice));
      final areaPath = areaGen.toUiPath(_equityData);

      canvas
        ..save()
        ..clipRect(Rect.fromLTRB(0, 0, plotWidth, zeroY))
        ..drawPath(
          areaPath,
          Paint()..color = const Color(0xFF16A34A).withValues(alpha: 0.14),
        )
        ..restore()
        ..save()
        ..clipRect(Rect.fromLTRB(0, zeroY, plotWidth, plotHeight))
        ..drawPath(
          areaPath,
          Paint()..color = const Color(0xFFDC2626).withValues(alpha: 0.14),
        )
        ..restore();
    }

    // Crisp 0% reference rule.
    canvas.drawLine(
      Offset(0, zeroY),
      Offset(plotWidth, zeroY),
      Paint()
        ..color = colorScheme.onSurface.withValues(alpha: 0.65)
        ..strokeWidth = 1.3,
    );

    // Vertical dashed marker for the selected baseline date.
    final dashPaint = Paint()
      ..color = colorScheme.primary.withValues(alpha: 0.6)
      ..strokeWidth = 1.2;
    for (var dy = 0.0; dy < plotHeight; dy += 8) {
      canvas.drawLine(
        Offset(baseX, dy),
        Offset(baseX, math.min<double>(dy + 4, plotHeight)),
        dashPaint,
      );
    }

    final lineGen = line<_EquityPoint>()
      ..x = ((d, _, _) => x(d.date))
      ..y = ((d, _, _) => y(d.close / basePrice));

    canvas
      ..drawPath(
        lineGen.toUiPath(_equityData),
        Paint()
          ..color = lineColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.1
          ..strokeJoin = StrokeJoin.round,
      )
      ..drawCircle(
        Offset(baseX, zeroY),
        5.5,
        Paint()..color = colorScheme.surfaceContainerLowest,
      )
      ..drawCircle(
        Offset(baseX, zeroY),
        5.5,
        Paint()
          ..color = colorScheme.primary
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );

    final idx = hoveredIndex.value;
    if (idx != null) {
      final pt = _equityData[idx];
      final px = x(pt.date);
      final py = y(pt.close / basePrice);
      final isUp = pt.close >= basePrice;
      final dotColor = isUp ? const Color(0xFF16A34A) : const Color(0xFFDC2626);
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
        ..drawCircle(Offset(px, py), 4.2, Paint()..color = dotColor);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ChangeLinePainter oldDelegate) =>
      baselineIndex != oldDelegate.baselineIndex ||
      showSemanticFill != oldDelegate.showSemanticFill ||
      colorScheme != oldDelegate.colorScheme;
}
