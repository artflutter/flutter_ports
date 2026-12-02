// Original code, not ported from D3: Styled axes (@d3/styled-axes).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_axis_port/flutter_d3_axis_port.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:flutter_d3_shape_port/flutter_d3_shape_port.dart';
import 'package:flutter_d3_time_format_port/flutter_d3_time_format_port.dart';
import 'package:material_ui/material_ui.dart' hide Axis;

final class const _YieldPoint(final DateTime date, final double yieldPct);

/// 10-year Treasury yield-inspired monthly macro series (2018–2025).
final List<_YieldPoint> _yieldData = _buildYieldData();

List<_YieldPoint> _buildYieldData() {
  const values = <double>[
    2.58,
    2.86,
    2.74,
    2.95,
    2.83,
    2.85,
    2.96,
    2.86,
    3.05,
    3.15,
    3.01,
    2.69,
    2.63,
    2.72,
    2.41,
    2.51,
    2.14,
    2,
    2.02,
    1.50,
    1.68,
    1.69,
    1.78,
    1.92,
    1.51,
    1.13,
    0.70,
    0.64,
    0.65,
    0.66,
    0.55,
    0.72,
    0.69,
    0.88,
    0.84,
    0.93,
    1.09,
    1.44,
    1.74,
    1.65,
    1.58,
    1.45,
    1.24,
    1.30,
    1.52,
    1.55,
    1.43,
    1.52,
    1.79,
    1.83,
    2.32,
    2.89,
    2.85,
    2.98,
    2.67,
    3.15,
    3.83,
    4.10,
    3.68,
    3.88,
    3.52,
    3.92,
    3.48,
    3.44,
    3.64,
    3.81,
    3.97,
    4.09,
    4.59,
    4.88,
    4.37,
    3.88,
    3.99,
    4.25,
    4.20,
    4.68,
    4.51,
    4.36,
    4.09,
    3.91,
    3.81,
    4.28,
    4.18,
    4.58,
  ];
  return [
    for (var i = 0; i < values.length; i++)
      _YieldPoint(DateTime.utc(2018 + (i ~/ 12), (i % 12) + 1), values[i]),
  ];
}

enum _AxisPreset(final String label, final String description) {
  editorial(
    'Editorial (NYT)',
    'Domainless dashed horizontal rules, right-aligned unit on top tick, '
        'minimal bottom ticks.',
  ),
  minimal(
    'Minimal',
    'Subtle hairline baseline, airy tick spacing, no vertical spine.',
  ),
  technical(
    'Technical',
    'Crisp framed box axes, monospace tabular numerals, major & minor rules.',
  ),
}

void _drawDashedHLine(
  Canvas canvas,
  double x0,
  double x1,
  double y,
  Paint paint, {
  double dash = 3.5,
  double gap = 3.5,
}) {
  var x = x0;
  while (x < x1) {
    final next = math.min(x + dash, x1);
    canvas.drawLine(Offset(x, y), Offset(next, y), paint);
    x += dash + gap;
  }
}

/// Live miniature thumbnail for the Styled axes gallery card.
class const StyledAxesThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [StyledAxesThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _StyledAxesPainter(
        preset: _AxisPreset.editorial,
        dashedGrid: true,
        showArea: true,
        colorScheme: scheme,
        axisCache: null,
        compact: true,
        devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
      ),
    );
  }
}

/// Interactive Styled axes showcase (`@d3/styled-axes`).
class const StyledAxesPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [StyledAxesPage].
  this;

  @override
  State<StyledAxesPage> createState() => _StyledAxesPageState();
}

class _StyledAxesPageState() extends State<StyledAxesPage> {
  _AxisPreset _preset = _AxisPreset.editorial;
  bool _dashedGrid = true;
  bool _showArea = true;
  final AxisPaintCache _axisCache = AxisPaintCache();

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
            'Style',
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          for (final p in _AxisPreset.values)
            ChoiceChip(
              label: Text(p.label),
              selected: _preset == p,
              onSelected: (_) => setState(() => _preset = p),
            ),
          FilterChip(
            label: const Text('Dashed grid'),
            selected: _dashedGrid,
            onSelected: (v) => setState(() => _dashedGrid = v),
          ),
          FilterChip(
            label: const Text('Area tint'),
            selected: _showArea,
            onSelected: (v) => setState(() => _showArea = v),
          ),
        ],
      ),
      readout: Text(
        '${_preset.label} · ${_preset.description}',
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: scheme.onSurfaceVariant),
      ),
      chart: CustomPaint(
        painter: _StyledAxesPainter(
          preset: _preset,
          dashedGrid: _dashedGrid,
          showArea: _showArea,
          colorScheme: scheme,
          axisCache: _axisCache,
          compact: false,
        ),
      ),
      notes:
          'Built with flutter_d3_axis_port (Axis.time, Axis.linear, '
          'AxisLayout, paintAxis, AxisStyle), flutter_d3_scale_port, '
          'flutter_d3_shape_port, flutter_d3_format_port, and '
          'flutter_d3_time_format_port.',
    );
  }
}

class _StyledAxesPainter({
  required final _AxisPreset preset,
  required final bool dashedGrid,
  required final bool showArea,
  required final ColorScheme colorScheme,
  required final AxisPaintCache? axisCache,
  required final bool compact,

  /// The device pixel ratio of the view: the thumbnail gridlines are
  /// hairlines whose alpha keeps the ink of their logical width.
  final double devicePixelRatio = 1,
}) extends CustomPainter {
  static final d3fmt.NumberFormat _pctFmt = d3fmt.format('.1f');
  static final TimeFormat _yearFmt = utcFormat('%Y');

  @override
  void paint(Canvas canvas, Size size) {
    final isEditorial = preset == _AxisPreset.editorial;
    final isTechnical = preset == _AxisPreset.technical;

    final marginLeft = compact ? 8.0 : (isEditorial ? 24.0 : 54.0);
    final marginRight = compact ? 8.0 : (isEditorial ? 82.0 : 28.0);
    final marginTop = compact ? 10.0 : 32.0;
    final marginBottom = compact ? 10.0 : 40.0;

    final plotW = math.max<double>(20, size.width - marginLeft - marginRight);
    final plotH = math.max<double>(20, size.height - marginTop - marginBottom);

    final x = scaleUtc(
      domain: [_yieldData.first.date, _yieldData.last.date],
      range: [0, plotW],
    );
    final y = scaleLinear(domain: [0, 5.5], range: [plotH, 0]);

    const yTicks = <double>[0, 1, 2, 3, 4, 5];

    if (compact) {
      // Crisp dashed editorial gridlines + line preview for card thumbnail.
      // A hairline (width 0, one device pixel) is the cheapest stroke on the
      // web renderer; the alpha scaled by width * devicePixelRatio keeps the
      // ink of the old 0.75 logical px stroke.
      final gridPaint = Paint()
        ..color = colorScheme.outlineVariant.withValues(
          alpha: (0.7 * 0.75 * devicePixelRatio).clamp(0.0, 1.0),
        )
        ..strokeWidth = 0;
      for (final tick in const [1.0, 2.5, 4.0, 5.0]) {
        _drawDashedHLine(
          canvas,
          marginLeft,
          marginLeft + plotW,
          marginTop + y(tick),
          gridPaint,
          dash: 2.5,
          gap: 2.5,
        );
      }
    } else {
      // Custom Y-axis layout & gridlines tailored per editorial preset.
      final yAxis =
          Axis.linear(
              isEditorial ? AxisOrientation.right : AxisOrientation.left,
              y,
            )
            ..tickValues = yTicks
            ..tickSizeOuter = 0
            ..tickFormat = (v) => '${_pctFmt(v)}%';

      final yLayout = yAxis.layout();

      // Draw horizontal gridlines across the plot width.
      final gridPaint = Paint()
        ..color = colorScheme.onSurface.withValues(
          alpha: isTechnical ? 0.14 : 0.18,
        )
        ..strokeWidth = isTechnical ? 0.8 : 0.9;

      for (final tick in yLayout.ticks) {
        final gy = marginTop + tick.position;
        if (tick.value == 0) {
          // Stronger baseline at 0%.
          canvas.drawLine(
            Offset(marginLeft, gy),
            Offset(marginLeft + plotW, gy),
            Paint()
              ..color = colorScheme.onSurface.withValues(alpha: 0.45)
              ..strokeWidth = 1.2,
          );
        } else if (dashedGrid && !isTechnical) {
          _drawDashedHLine(
            canvas,
            marginLeft,
            marginLeft + plotW,
            gy,
            gridPaint,
          );
        } else {
          canvas.drawLine(
            Offset(marginLeft, gy),
            Offset(marginLeft + plotW, gy),
            gridPaint,
          );
        }
      }

      // Draw Y labels: editorial puts domainless right-aligned labels sitting
      // above the dashed rule with a unit annotation on the top tick.
      if (isEditorial) {
        for (var i = 0; i < yLayout.ticks.length; i++) {
          final tick = yLayout.ticks[i];
          final isTop = i == yLayout.ticks.length - 1;
          final text = isTop ? '${tick.label} yield' : tick.label;
          final tp = TextPainter(
            text: TextSpan(
              text: text,
              style: TextStyle(
                color: isTop
                    ? colorScheme.onSurface
                    : colorScheme.onSurfaceVariant,
                fontSize: 11.5,
                fontWeight: isTop ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
            textDirection: TextDirection.ltr,
          )..layout();
          tp.paint(
            canvas,
            Offset(
              marginLeft + plotW + 8,
              marginTop + tick.position - tp.height / 2,
            ),
          );
        }
      } else {
        paintAxis(
          canvas,
          yLayout,
          origin: Offset(marginLeft, marginTop),
          cache: axisCache,
          style: AxisStyle(
            showDomain: isTechnical,
            showTicks: isTechnical,
            domainColor: colorScheme.onSurface.withValues(alpha: 0.55),
            labelStyle: TextStyle(
              color: colorScheme.onSurfaceVariant,
              fontSize: 11,
              fontFamily: isTechnical ? 'monospace' : null,
            ),
          ),
        );
      }

      // Bottom time axis.
      final xAxis = Axis.time(AxisOrientation.bottom, x)
        ..ticksCount(7)
        ..tickSizeOuter = 0
        ..tickPadding = isEditorial ? 8 : 6
        ..tickFormat = _yearFmt.call;

      paintAxis(
        canvas,
        xAxis.layout(),
        origin: Offset(marginLeft, marginTop + plotH),
        cache: axisCache,
        style: AxisStyle(
          showDomain: !isEditorial,
          showTicks: !isEditorial || isTechnical,
          domainColor: colorScheme.onSurface.withValues(alpha: 0.55),
          tickColor: colorScheme.onSurface.withValues(alpha: 0.45),
          labelStyle: TextStyle(
            color: colorScheme.onSurfaceVariant,
            fontSize: 11.5,
            fontWeight: isEditorial ? FontWeight.w600 : FontWeight.w400,
            fontFamily: isTechnical ? 'monospace' : null,
          ),
        ),
      );

      // Technical frame border.
      if (isTechnical) {
        canvas.drawRect(
          Rect.fromLTWH(marginLeft, marginTop, plotW, plotH),
          Paint()
            ..color = colorScheme.onSurface.withValues(alpha: 0.3)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.0,
        );
      }
    }

    // Plot curve and optional area tint.
    canvas
      ..save()
      ..translate(marginLeft, marginTop);

    final accent = isEditorial
        ? const Color(0xFFB91C1C)
        : (isTechnical ? colorScheme.tertiary : colorScheme.primary);

    if (showArea) {
      final areaGen = area<_YieldPoint>()
        ..x = ((d, _, _) => x(d.date))
        ..y0 = ((_, _, _) => plotH)
        ..y1 = ((d, _, _) => y(d.yieldPct));
      canvas.drawPath(
        areaGen.toUiPath(_yieldData),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              accent.withValues(alpha: 0.16),
              accent.withValues(alpha: 0.01),
            ],
          ).createShader(Rect.fromLTWH(0, 0, plotW, plotH)),
      );
    }

    final lineGen = line<_YieldPoint>()
      ..x = ((d, _, _) => x(d.date))
      ..y = ((d, _, _) => y(d.yieldPct));
    canvas.drawPath(
      lineGen.toUiPath(_yieldData),
      Paint()
        ..color = accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = compact ? 1.7 : 2.3
        ..strokeJoin = StrokeJoin.round,
    );

    if (!compact) {
      final last = _yieldData.last;
      final lx = x(last.date);
      final ly = y(last.yieldPct);
      canvas.drawCircle(Offset(lx, ly), 3.8, Paint()..color = accent);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _StyledAxesPainter oldDelegate) =>
      preset != oldDelegate.preset ||
      dashedGrid != oldDelegate.dashedGrid ||
      showArea != oldDelegate.showArea ||
      colorScheme != oldDelegate.colorScheme ||
      devicePixelRatio != oldDelegate.devicePixelRatio;
}
