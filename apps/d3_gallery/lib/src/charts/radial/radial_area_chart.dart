// Original code, not ported from D3: Radial area chart example (@d3/radial-area-chart/2).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:flutter_d3_shape_port/flutter_d3_shape_port.dart';
import 'package:flutter_d3_time_format_port/flutter_d3_time_format_port.dart';
import 'package:material_ui/material_ui.dart';

final class const _DailyTemp({
  required final DateTime date,
  required final double minMin,
  required final double min,
  required final double avg,
  required final double max,
  required final double maxMax,
});

/// Deterministic San Francisco daily temperatures (°F) over a calendar year,
/// modeled on the SFO climate series in `@d3/radial-area-chart/2`.
final List<_DailyTemp> _sfTemperatures = _generateSfTemperatures();

List<_DailyTemp> _generateSfTemperatures() {
  // Monthly normals (low, avg, high) and record envelopes for San Francisco.
  const monthlyLow = [
    45.7,
    47.9,
    48.5,
    49.4,
    51.3,
    52.8,
    54.0,
    55.0,
    54.9,
    53.0,
    49.3,
    46.1,
  ];
  const monthlyHigh = [
    56.9,
    60.2,
    61.5,
    62.7,
    63.8,
    66.5,
    66.8,
    67.9,
    70.1,
    68.5,
    62.9,
    57.3,
  ];
  const monthlyRecLow = [
    30.0,
    34.0,
    36.0,
    39.0,
    42.0,
    45.0,
    47.0,
    48.0,
    45.0,
    41.0,
    35.0,
    29.0,
  ];
  const monthlyRecHigh = [
    72.0,
    77.0,
    82.0,
    86.0,
    91.0,
    95.0,
    92.0,
    93.0,
    100.0,
    96.0,
    83.0,
    73.0,
  ];

  double interpMonthly(List<double> table, double dayFrac) {
    final pos = (dayFrac * 12.0) % 12.0;
    final i0 = pos.floor() % 12;
    final i1 = (i0 + 1) % 12;
    final t = pos - pos.floor();
    // Cosine interpolation for smooth seasonal transitions.
    final u = (1 - math.cos(t * math.pi)) * 0.5;
    return table[i0] * (1 - u) + table[i1] * u;
  }

  final start = DateTime.utc(2000);
  return List<_DailyTemp>.generate(365, (day) {
    final frac = day / 365.0;
    final tau = frac * math.pi * 2;
    // Subtle deterministic multi-frequency weather fluctuations.
    final ripple1 = math.sin(tau * 11 + 0.4) * 1.1 + math.cos(tau * 23) * 0.7;
    final ripple2 = math.cos(tau * 17 - 0.8) * 1.6 + math.sin(tau * 31) * 0.9;
    final ripple3 = math.sin(tau * 13 + 1.9) * 2.2 + math.cos(tau * 29) * 1.3;

    final low = interpMonthly(monthlyLow, frac) + ripple1 * 0.7;
    final high = interpMonthly(monthlyHigh, frac) + ripple2 * 0.8;
    final avg = (low + high) * 0.5 + math.sin(tau * 19) * 0.4;
    final minMin = math.min(
      low - 3.5,
      interpMonthly(monthlyRecLow, frac) + ripple3 * 0.8,
    );
    final maxMax = math.max(
      high + 4.5,
      interpMonthly(monthlyRecHigh, frac) - ripple3 * 0.9,
    );

    return _DailyTemp(
      date: start.add(Duration(days: day)),
      minMin: minMin,
      min: low,
      avg: avg,
      max: high,
      maxMax: maxMax,
    );
  }, growable: false);
}

const List<String> _monthNames = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// Live miniature thumbnail for the Radial Area chart gallery card.
class const RadialAreaThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [RadialAreaThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _RadialAreaThumbnailPainter(
        gridColor: scheme.outlineVariant.withValues(alpha: 0.55),
        lineColor: const Color(0xFF4682B4),
      ),
    );
  }
}

class _RadialAreaThumbnailPainter({
  required final Color gridColor,
  required final Color lineColor,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final outerR = math.min(size.width, size.height) * 0.44;
    final innerR = outerR * 0.22;

    final x = scaleUtc(
      domain: [DateTime.utc(2000), DateTime.utc(2001)],
      range: [0, math.pi * 2],
    );
    final y = scaleLinear(domain: [20, 105], range: [innerR, outerR]);

    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2);

    final gridPaint = Paint()
      ..style = PaintingStyle.stroke
      ..color = gridColor
      ..strokeWidth = 0.7;
    for (final t in const [40, 60, 80, 100]) {
      canvas.drawCircle(Offset.zero, y(t), gridPaint);
    }

    final outerBand = areaRadial<_DailyTemp>()
      ..curve = curveLinearClosed
      ..angle = ((d, _, _) => x(d.date))
      ..innerRadius = ((d, _, _) => y(d.minMin))
      ..outerRadius = ((d, _, _) => y(d.maxMax));

    final innerBand = areaRadial<_DailyTemp>()
      ..curve = curveLinearClosed
      ..angle = ((d, _, _) => x(d.date))
      ..innerRadius = ((d, _, _) => y(d.min))
      ..outerRadius = ((d, _, _) => y(d.max));

    final avgLine = lineRadial<_DailyTemp>()
      ..curve = curveLinearClosed
      ..angle = ((d, _, _) => x(d.date))
      ..radius = ((d, _, _) => y(d.avg));

    canvas
      ..drawPath(
        outerBand.toUiPath(_sfTemperatures),
        Paint()..color = lineColor.withValues(alpha: 0.22),
      )
      ..drawPath(
        innerBand.toUiPath(_sfTemperatures),
        Paint()..color = lineColor.withValues(alpha: 0.35),
      )
      ..drawPath(
        avgLine.toUiPath(_sfTemperatures),
        Paint()
          ..style = PaintingStyle.stroke
          ..color = lineColor
          ..strokeWidth = 1.5,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(covariant _RadialAreaThumbnailPainter oldDelegate) =>
      gridColor != oldDelegate.gridColor || lineColor != oldDelegate.lineColor;
}

/// Interactive Radial Area chart visualization (`@d3/radial-area-chart/2`).
class const RadialAreaPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [RadialAreaPage].
  this;

  @override
  State<RadialAreaPage> createState() => _RadialAreaPageState();
}

class _RadialAreaPageState() extends State<RadialAreaPage> {
  bool _showExtremes = true;
  bool _smoothCurve = false;
  final ValueNotifier<int?> _hoveredDay = ValueNotifier<int?>(null);
  final TimeFormat _dateFmt = utcFormat('%b %d');
  final d3fmt.NumberFormat _tempFmt = d3fmt.format('.1f');

  @override
  void dispose() {
    _hoveredDay.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 500,
      controls: Wrap(
        spacing: 10,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          FilterChip(
            label: const Text('Record min / max band'),
            selected: _showExtremes,
            onSelected: (v) => setState(() => _showExtremes = v),
          ),
          FilterChip(
            label: const Text('Smooth spline'),
            selected: _smoothCurve,
            onSelected: (v) => setState(() => _smoothCurve = v),
          ),
        ],
      ),
      readout: ValueListenableBuilder<int?>(
        valueListenable: _hoveredDay,
        builder: (context, dayIdx, _) {
          if (dayIdx == null) {
            return Text(
              'Move pointer around the circle to inspect San Francisco daily '
              'temperature ranges (°F) across all 365 days.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            );
          }
          final d = _sfTemperatures[dayIdx];
          return Wrap(
            spacing: 14,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                _dateFmt(d.date),
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              Text(
                'Avg ${_tempFmt(d.avg)}°F',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'Normal ${_tempFmt(d.min)}–${_tempFmt(d.max)}°F',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.onSurface,
                ),
              ),
              if (_showExtremes)
                Text(
                  'Record ${_tempFmt(d.minMin)}–${_tempFmt(d.maxMax)}°F',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    fontFamily: 'monospace',
                    color: scheme.onSurfaceVariant,
                  ),
                ),
            ],
          );
        },
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);

          void hitTest(Offset local) {
            final cx = size.width / 2;
            final cy = size.height / 2;
            final dx = local.dx - cx;
            final dy = local.dy - cy;
            final dist = math.sqrt(dx * dx + dy * dy);
            final outerR = math.min(size.width, size.height) * 0.42;
            final innerR = outerR * 0.22;
            if (dist < innerR * 0.6 || dist > outerR + 24) {
              _hoveredDay.value = null;
              return;
            }
            var angle = math.atan2(dy, dx) + math.pi / 2;
            if (angle < 0) angle += math.pi * 2;
            final day = ((angle / (math.pi * 2)) * _sfTemperatures.length)
                .floor()
                .clamp(0, _sfTemperatures.length - 1);
            _hoveredDay.value = day;
          }

          return MouseRegion(
            onHover: (e) => hitTest(e.localPosition),
            onExit: (_) => _hoveredDay.value = null,
            child: GestureDetector(
              onTapDown: (d) => hitTest(d.localPosition),
              onPanUpdate: (d) => hitTest(d.localPosition),
              child: CustomPaint(
                size: size,
                painter: _RadialAreaPainter(
                  showExtremes: _showExtremes,
                  smoothCurve: _smoothCurve,
                  hoveredDay: _hoveredDay,
                  colorScheme: scheme,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_shape_port (areaRadial, lineRadial, '
          'curveLinearClosed, curveCatmullRomClosed), flutter_d3_scale_port '
          '(scaleUtc, scaleLinear), flutter_d3_time_format_port (utcFormat), '
          'and flutter_d3_format_port.',
    );
  }
}

class _RadialAreaPainter({
  required final bool showExtremes,
  required final bool smoothCurve,
  required final ValueNotifier<int?> hoveredDay,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  this : super(repaint: hoveredDay);

  @override
  void paint(Canvas canvas, Size size) {
    final outerR = math.min(size.width, size.height) * 0.42;
    final innerR = outerR * 0.22;

    final x = scaleUtc(
      domain: [DateTime.utc(2000), DateTime.utc(2001)],
      range: [0, math.pi * 2],
    );
    final y = scaleLinear(domain: [20, 105], range: [innerR, outerR]);

    final isDark = colorScheme.brightness == Brightness.dark;
    final baseColor = isDark
        ? const Color(0xFF60A5FA)
        : const Color(0xFF4682B4);
    final gridColor = colorScheme.outlineVariant.withValues(alpha: 0.6);
    final textColor = colorScheme.onSurface.withValues(alpha: 0.8);
    final curveFactory = smoothCurve
        ? curveCatmullRomClosed.call
        : curveLinearClosed;

    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2);

    // Month radial spokes and labels around the outer ring.
    final spokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..color = gridColor
      ..strokeWidth = 0.8;
    for (var m = 0; m < 12; m++) {
      final monthDate = DateTime.utc(2000, m + 1);
      final angle = x(monthDate) - math.pi / 2;
      final cosA = math.cos(angle);
      final sinA = math.sin(angle);
      canvas.drawLine(
        Offset(cosA * innerR, sinA * innerR),
        Offset(cosA * outerR, sinA * outerR),
        spokePaint,
      );

      final labelR = outerR + 14;
      final tp = TextPainter(
        text: TextSpan(
          text: _monthNames[m],
          style: TextStyle(
            color: textColor,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset(cosA * labelR - tp.width / 2, sinA * labelR - tp.height / 2),
      );
    }

    // Concentric circular temperature gridlines.
    final circlePaint = Paint()
      ..style = PaintingStyle.stroke
      ..color = gridColor
      ..strokeWidth = 0.8;
    for (final tick in y.ticks(5)) {
      final r = y(tick);
      if (r < innerR - 1 || r > outerR + 1) continue;
      canvas.drawCircle(Offset.zero, r, circlePaint);
    }

    // Record min-max area band.
    if (showExtremes) {
      final outerBand = areaRadial<_DailyTemp>()
        ..curve = curveFactory
        ..angle = ((d, _, _) => x(d.date))
        ..innerRadius = ((d, _, _) => y(d.minMin))
        ..outerRadius = ((d, _, _) => y(d.maxMax));
      canvas.drawPath(
        outerBand.toUiPath(_sfTemperatures),
        Paint()..color = baseColor.withValues(alpha: isDark ? 0.22 : 0.18),
      );
    }

    // Normal daily low-high area band.
    final innerBand = areaRadial<_DailyTemp>()
      ..curve = curveFactory
      ..angle = ((d, _, _) => x(d.date))
      ..innerRadius = ((d, _, _) => y(d.min))
      ..outerRadius = ((d, _, _) => y(d.max));
    canvas.drawPath(
      innerBand.toUiPath(_sfTemperatures),
      Paint()..color = baseColor.withValues(alpha: isDark ? 0.38 : 0.32),
    );

    // Daily average radial line.
    final avgLine = lineRadial<_DailyTemp>()
      ..curve = curveFactory
      ..angle = ((d, _, _) => x(d.date))
      ..radius = ((d, _, _) => y(d.avg));
    canvas.drawPath(
      avgLine.toUiPath(_sfTemperatures),
      Paint()
        ..style = PaintingStyle.stroke
        ..color = baseColor
        ..strokeWidth = 2.0,
    );

    // Temperature tick labels along 12 o'clock with halo background.
    for (final tick in y.ticks(5)) {
      final r = y(tick);
      if (r < innerR - 1 || r > outerR + 1) continue;
      final label = '${tick.round()}°F';
      final tp = TextPainter(
        text: TextSpan(
          text: label,
          style: TextStyle(
            color: textColor,
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final pos = Offset(-tp.width / 2, -r - tp.height / 2);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(pos.dx - 3, pos.dy - 1, tp.width + 6, tp.height + 2),
          const Radius.circular(3),
        ),
        Paint()
          ..color = colorScheme.surfaceContainerLowest.withValues(alpha: 0.85),
      );
      tp.paint(canvas, pos);
    }

    // Hover radial indicator and dot on the average curve.
    final hovered = hoveredDay.value;
    if (hovered != null) {
      final d = _sfTemperatures[hovered];
      final angle = x(d.date) - math.pi / 2;
      final cosA = math.cos(angle);
      final sinA = math.sin(angle);
      final avgR = y(d.avg);
      final minR = y(d.min);
      final maxR = y(d.max);

      canvas
        ..drawLine(
          Offset(cosA * innerR, sinA * innerR),
          Offset(cosA * outerR, sinA * outerR),
          Paint()
            ..color = colorScheme.primary.withValues(alpha: 0.55)
            ..strokeWidth = 1.2,
        )
        ..drawLine(
          Offset(cosA * minR, sinA * minR),
          Offset(cosA * maxR, sinA * maxR),
          Paint()
            ..color = colorScheme.primary
            ..strokeWidth = 3.5
            ..strokeCap = StrokeCap.round,
        )
        ..drawCircle(
          Offset(cosA * avgR, sinA * avgR),
          5,
          Paint()..color = colorScheme.primary,
        )
        ..drawCircle(
          Offset(cosA * avgR, sinA * avgR),
          5,
          Paint()
            ..style = PaintingStyle.stroke
            ..color = colorScheme.surfaceContainerLowest
            ..strokeWidth = 2,
        );
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _RadialAreaPainter oldDelegate) =>
      showExtremes != oldDelegate.showExtremes ||
      smoothCurve != oldDelegate.smoothCurve ||
      colorScheme != oldDelegate.colorScheme;
}
