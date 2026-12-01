// Original code, not ported from D3: Global temperature trends (@d3/global-temperature-trends).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_axis_port/flutter_d3_axis_port.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:flutter_d3_shape_port/flutter_d3_shape_port.dart';
import 'package:material_ui/material_ui.dart' hide Axis;

final class const _YearAnomaly({
  required final int year,
  required final double anomaly,
});

/// NASA GISS annual global land-ocean temperature anomaly (°C relative to
/// 1951–1980 mean, 1880–2024; modeled after `@d3/global-temperature-trends`).
const List<double> _annualAnomalies = [
  // 1880–1889
  -0.17, -0.09, -0.11, -0.17, -0.28, -0.33, -0.31, -0.36, -0.17, -0.10,
  // 1890–1899
  -0.35, -0.22, -0.27, -0.31, -0.30, -0.23, -0.11, -0.11, -0.27, -0.18,
  // 1900–1909
  -0.08, -0.16, -0.28, -0.37, -0.47, -0.26, -0.22, -0.39, -0.43, -0.48,
  // 1910–1919
  -0.43, -0.44, -0.36, -0.34, -0.15, -0.14, -0.36, -0.46, -0.30, -0.28,
  // 1920–1929
  -0.27, -0.19, -0.28, -0.26, -0.27, -0.22, -0.11, -0.22, -0.20, -0.36,
  // 1930–1939
  -0.16, -0.09, -0.16, -0.29, -0.13, -0.20, -0.15, -0.03, -0.01, -0.02,
  // 1940–1949
  0.12, 0.18, 0.07, 0.09, 0.20, 0.09, -0.07, -0.03, -0.11, -0.11,
  // 1950–1959
  -0.17, -0.07, 0.01, 0.08, -0.13, -0.14, -0.19, 0.05, 0.06, 0.03,
  // 1960–1969
  -0.03, 0.06, 0.03, 0.05, -0.20, -0.11, -0.06, -0.02, -0.08, 0.05,
  // 1970–1979
  0.03, -0.08, 0.01, 0.16, -0.07, -0.01, -0.10, 0.18, 0.07, 0.16,
  // 1980–1989
  0.26, 0.32, 0.14, 0.31, 0.16, 0.12, 0.18, 0.32, 0.39, 0.27,
  // 1990–1999
  0.45, 0.40, 0.22, 0.23, 0.32, 0.45, 0.33, 0.46, 0.61, 0.38,
  // 2000–2009
  0.39, 0.53, 0.63, 0.62, 0.53, 0.68, 0.64, 0.66, 0.54, 0.66,
  // 2010–2019
  0.72, 0.61, 0.65, 0.68, 0.75, 0.90, 1.01, 0.92, 0.85, 0.98,
  // 2020–2024
  1.01, 0.85, 0.89, 1.17, 1.28,
];

final List<_YearAnomaly> _records = [
  for (var i = 0; i < _annualAnomalies.length; i++)
    _YearAnomaly(year: 1880 + i, anomaly: _annualAnomalies[i]),
];

final List<_YearAnomaly> _movingAvg5 = [
  for (var i = 2; i < _records.length - 2; i++)
    _YearAnomaly(
      year: _records[i].year,
      anomaly:
          (_records[i - 2].anomaly +
              _records[i - 1].anomaly +
              _records[i].anomaly +
              _records[i + 1].anomaly +
              _records[i + 2].anomaly) /
          5,
    ),
];

double? _movingAvgForYear(int year) {
  final idx = year - 1882;
  if (idx < 0 || idx >= _movingAvg5.length) return null;
  return _movingAvg5[idx].anomaly;
}

const double _maxAbsAnomaly = 1.28;

ScaleDiverging<Color> _makeColorScale() => scaleDiverging<Color>(
  interpolateRdBu.toUiColorInterpolator(),
  domain: const [_maxAbsAnomaly, 0, -_maxAbsAnomaly],
)..clamp = true;

/// Live miniature thumbnail for the Global temperature trends gallery card.
class const GlobalTempTrendsThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [GlobalTempTrendsThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _GlobalTempTrendsThumbnailPainter(
        baselineColor: scheme.outlineVariant,
      ),
    );
  }
}

class _GlobalTempTrendsThumbnailPainter({required final Color baselineColor})
    extends CustomPainter {
  static final ScaleDiverging<Color> _colorScale = _makeColorScale();

  @override
  void paint(Canvas canvas, Size size) {
    const pad = 8.0;
    final w = math.max<double>(1, size.width - pad * 2);
    final h = math.max<double>(1, size.height - pad * 2);
    final x = scaleLinear(domain: [1880, 2024], range: [pad, pad + w]);
    final y = scaleLinear(domain: [-0.6, 1.4], range: [pad + h, pad]);

    canvas.drawLine(
      Offset(pad, y(0)),
      Offset(pad + w, y(0)),
      Paint()
        ..color = baselineColor
        ..strokeWidth = 1,
    );

    final dotPaint = Paint()..style = PaintingStyle.fill;
    for (final r in _records) {
      dotPaint.color = _colorScale(r.anomaly);
      canvas.drawCircle(Offset(x(r.year), y(r.anomaly)), 1.9, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _GlobalTempTrendsThumbnailPainter oldDelegate) =>
      baselineColor != oldDelegate.baselineColor;
}

/// Interactive NASA GISS global surface temperature anomaly chart
/// (`@d3/global-temperature-trends`).
class const GlobalTempTrendsPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [GlobalTempTrendsPage].
  this;

  @override
  State<GlobalTempTrendsPage> createState() => _GlobalTempTrendsPageState();
}

class _GlobalTempTrendsPageState() extends State<GlobalTempTrendsPage> {
  static const double _marginLeft = 58;
  static const double _marginRight = 28;
  static const double _marginTop = 28;
  static const double _marginBottom = 46;

  bool _showMovingAverage = true;
  bool _showEraBands = true;
  final ValueNotifier<int?> _hoveredIndex = ValueNotifier<int?>(null);
  final AxisPaintCache _axisCache = AxisPaintCache();
  final d3fmt.NumberFormat _tempFmt = d3fmt.format('+.2f');
  final ScaleDiverging<Color> _colorScale = _makeColorScale();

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
        spacing: 12,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          FilterChip(
            label: const Text('5-year moving average'),
            selected: _showMovingAverage,
            onSelected: (v) => setState(() => _showMovingAverage = v),
          ),
          FilterChip(
            label: const Text('1951–1980 baseline band'),
            selected: _showEraBands,
            onSelected: (v) => setState(() => _showEraBands = v),
          ),
          _DivergingLegend(
            colorScale: _colorScale,
            textStyle: Theme.of(context).textTheme.labelSmall,
          ),
        ],
      ),
      readout: ValueListenableBuilder<int?>(
        valueListenable: _hoveredIndex,
        builder: (context, idx, _) {
          if (idx == null) {
            return Text(
              'Move pointer across 1880–2024 to inspect annual global '
              'temperature anomalies relative to the 1951–1980 average.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            );
          }
          final r = _records[idx];
          final avg = _movingAvgForYear(r.year);
          final color = _colorScale(r.anomaly);
          return Wrap(
            spacing: 14,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: scheme.onSurface.withValues(alpha: 0.4),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${r.year}',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              Text(
                '${_tempFmt(r.anomaly)} °C',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (avg != null)
                Text(
                  '5-yr avg ${_tempFmt(avg)} °C',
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

          void findNearest(Offset local) {
            final plotW = math.max<double>(
              40,
              size.width - _marginLeft - _marginRight,
            );
            final plotH = math.max<double>(
              40,
              size.height - _marginTop - _marginBottom,
            );
            final px = local.dx - _marginLeft;
            final py = local.dy - _marginTop;
            if (px < -12 || px > plotW + 12 || py < -12 || py > plotH + 12) {
              _hoveredIndex.value = null;
              return;
            }
            final x = scaleLinear(domain: [1880, 2024], range: [0, plotW]);
            final year = x.invert(px).round().clamp(1880, 2024);
            _hoveredIndex.value = year - 1880;
          }

          return MouseRegion(
            onHover: (e) => findNearest(e.localPosition),
            onExit: (_) => _hoveredIndex.value = null,
            child: GestureDetector(
              onTapDown: (d) => findNearest(d.localPosition),
              child: CustomPaint(
                size: size,
                painter: _GlobalTempTrendsPainter(
                  showMovingAverage: _showMovingAverage,
                  showEraBands: _showEraBands,
                  colorScale: _colorScale,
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
          'Built with flutter_d3_scale_port (scaleLinear, scaleDiverging), '
          'flutter_d3_scale_chromatic_port (interpolateRdBu), '
          'flutter_d3_shape_port (line, curveMonotoneX, toUiPath), '
          'flutter_d3_axis_port, and flutter_d3_format_port.',
    );
  }
}

class const _DivergingLegend({
  required final ScaleDiverging<Color> colorScale,
  required final TextStyle? textStyle,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final stops = [
      for (var i = 0; i <= 10; i++)
        colorScale(-_maxAbsAnomaly + (2 * _maxAbsAnomaly) * (i / 10)),
    ];
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('Cooler', style: textStyle),
        const SizedBox(width: 6),
        Container(
          width: 96,
          height: 10,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            gradient: LinearGradient(colors: stops),
          ),
        ),
        const SizedBox(width: 6),
        Text('Warmer', style: textStyle),
      ],
    );
  }
}

class _GlobalTempTrendsPainter({
  required final bool showMovingAverage,
  required final bool showEraBands,
  required final ScaleDiverging<Color> colorScale,
  required final ValueNotifier<int?> hoveredIndex,
  required final ColorScheme colorScheme,
  required final AxisPaintCache axisCache,
}) extends CustomPainter {
  this : super(repaint: hoveredIndex);

  static const double _marginLeft = 58;
  static const double _marginRight = 28;
  static const double _marginTop = 28;
  static const double _marginBottom = 46;

  static final d3fmt.NumberFormat _yearFmt = d3fmt.format('.0f');
  static final d3fmt.NumberFormat _anomFmt = d3fmt.format('+.1f');

  @override
  void paint(Canvas canvas, Size size) {
    final plotW = math.max<double>(40, size.width - _marginLeft - _marginRight);
    final plotH = math.max<double>(
      40,
      size.height - _marginTop - _marginBottom,
    );

    final x = scaleLinear(domain: [1880, 2024], range: [0, plotW]);
    final y = scaleLinear(domain: [-0.6, 1.4], range: [plotH, 0])..nice();

    // Optional 1951–1980 reference period band.
    if (showEraBands) {
      final bLeft = _marginLeft + x(1951);
      final bRight = _marginLeft + x(1980);
      canvas.drawRect(
        Rect.fromLTRB(bLeft, _marginTop, bRight, _marginTop + plotH),
        Paint()
          ..color = colorScheme.surfaceContainerHigh.withValues(alpha: 0.6),
      );
      TextPainter(
          text: TextSpan(
            text: '1951–1980 baseline',
            style: TextStyle(
              color: colorScheme.onSurfaceVariant.withValues(alpha: 0.75),
              fontSize: 9.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          textDirection: TextDirection.ltr,
        )
        ..layout()
        ..paint(canvas, Offset(bLeft + 5, _marginTop + 6));
    }

    final domainColor = colorScheme.onSurface.withValues(alpha: 0.65);
    final gridColor = colorScheme.outlineVariant.withValues(alpha: 0.45);
    final labelStyle = TextStyle(
      color: colorScheme.onSurface.withValues(alpha: 0.8),
      fontSize: 11,
      fontFamily: 'sans-serif',
    );

    final bottomAxis = Axis.bottom(AxisScale.linear(x))
      ..ticksCount(9)
      ..tickSizeOuter = 0
      ..tickFormat = _yearFmt.call;
    final leftAxis = Axis.left(AxisScale.linear(y))
      ..ticksCount(7)
      ..tickSizeOuter = 0
      ..tickFormat = ((v) => v == 0 ? '0.0°C' : '${_anomFmt(v)}°C');

    paintAxis(
      canvas,
      leftAxis.layout(),
      origin: const Offset(_marginLeft, _marginTop),
      cache: axisCache,
      style: AxisStyle(
        domainColor: domainColor,
        labelStyle: labelStyle,
        gridColor: gridColor,
        gridLength: plotW,
      ),
    );
    paintAxis(
      canvas,
      bottomAxis.layout(),
      origin: Offset(_marginLeft, _marginTop + plotH),
      cache: axisCache,
      style: AxisStyle(
        domainColor: domainColor,
        labelStyle: labelStyle,
        gridColor: gridColor,
        gridLength: plotH,
      ),
    );

    // Emphasized 0.0 °C baseline.
    final zeroY = _marginTop + y(0);
    canvas.drawLine(
      Offset(_marginLeft, zeroY),
      Offset(_marginLeft + plotW, zeroY),
      Paint()
        ..color = colorScheme.onSurface.withValues(alpha: 0.55)
        ..strokeWidth = 1.4,
    );

    // Axis titles.
    final titleStyle = TextStyle(
      color: colorScheme.onSurface,
      fontSize: 11.5,
      fontWeight: FontWeight.w700,
    );
    TextPainter(
        text: TextSpan(text: '↑ Temperature anomaly (°C)', style: titleStyle),
        textDirection: TextDirection.ltr,
      )
      ..layout()
      ..paint(canvas, const Offset(_marginLeft - 24, 6));

    final xTitle = TextPainter(
      text: TextSpan(text: 'Year →', style: titleStyle),
      textDirection: TextDirection.ltr,
    )..layout();
    xTitle.paint(
      canvas,
      Offset(_marginLeft + plotW - xTitle.width, _marginTop + plotH + 26),
    );

    // Optional 5-year moving average curve via d3-shape line().
    if (showMovingAverage) {
      final trendLine = line<_YearAnomaly>()
        ..x = ((d, _, _) => _marginLeft + x(d.year))
        ..y = ((d, _, _) => _marginTop + y(d.anomaly))
        ..curve = curveMonotoneX;
      canvas.drawPath(
        trendLine.toUiPath(_movingAvg5),
        Paint()
          ..style = PaintingStyle.stroke
          ..color = colorScheme.onSurface.withValues(alpha: 0.78)
          ..strokeWidth = 2.0
          ..strokeCap = StrokeCap.round,
      );
    }

    final hovered = hoveredIndex.value;
    if (hovered != null) {
      final r = _records[hovered];
      final hx = _marginLeft + x(r.year);
      canvas.drawLine(
        Offset(hx, _marginTop),
        Offset(hx, _marginTop + plotH),
        Paint()
          ..color = colorScheme.primary.withValues(alpha: 0.45)
          ..strokeWidth = 1.1,
      );
    }

    final fillPaint = Paint()..style = PaintingStyle.fill;
    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..color = colorScheme.onSurface.withValues(alpha: 0.35)
      ..strokeWidth = 0.85;

    for (var i = 0; i < _records.length; i++) {
      final r = _records[i];
      final center = Offset(_marginLeft + x(r.year), _marginTop + y(r.anomaly));
      final isHovered = hovered == i;
      fillPaint.color = colorScale(r.anomaly);
      final radius = isHovered ? 6.2 : 3.6;
      canvas
        ..drawCircle(center, radius, fillPaint)
        ..drawCircle(
          center,
          radius,
          isHovered
              ? (Paint()
                  ..style = PaintingStyle.stroke
                  ..color = colorScheme.onSurface
                  ..strokeWidth = 2.0)
              : strokePaint,
        );
    }
  }

  @override
  bool shouldRepaint(covariant _GlobalTempTrendsPainter oldDelegate) =>
      showMovingAverage != oldDelegate.showMovingAverage ||
      showEraBands != oldDelegate.showEraBands ||
      colorScheme != oldDelegate.colorScheme;
}
