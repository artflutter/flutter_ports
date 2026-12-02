// Original code, not ported from D3: Density contours chart (@d3/density-contours).

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_axis_port/flutter_d3_axis_port.dart';
import 'package:flutter_d3_contour_port/flutter_d3_contour_port.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_random_port/flutter_d3_random_port.dart' as d3rand;
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:material_ui/material_ui.dart' hide Axis;

final class const _FaithfulObs(final double duration, final double waiting);

/// Bimodal Old Faithful eruption duration vs. waiting time observations
/// (n = 272) modeled on the canonical dataset in `@d3/density-contours`.
final List<_FaithfulObs> _faithfulData = () {
  final lcg = d3rand.randomLcg(0.987654);
  final normal = d3rand.randomNormal.source(lcg)();
  final out = <_FaithfulObs>[];
  for (var i = 0; i < 272; i++) {
    final z1 = normal();
    final z2 = normal();
    if (lcg() < 0.36) {
      // Short cluster: duration ~2.03 min, waiting ~54.5 min (correlated).
      final dur = (2.03 + 0.25 * z1).clamp(1.4, 3.1);
      final wait = (54.5 + 5.6 * (0.55 * z1 + 0.835 * z2)).clamp(42.0, 72.0);
      out.add(_FaithfulObs(dur, wait));
    } else {
      // Long cluster: duration ~4.30 min, waiting ~80.0 min (correlated).
      final dur = (4.30 + 0.38 * z1).clamp(3.1, 5.3);
      final wait = (80.0 + 5.9 * (0.52 * z1 + 0.854 * z2)).clamp(64.0, 96.0);
      out.add(_FaithfulObs(dur, wait));
    }
  }
  return out;
}();

ui.Path _densityContourToPath(ContourMultiPolygon contour) {
  final path = ui.Path()..fillType = ui.PathFillType.evenOdd;
  for (final polygon in contour.coordinates) {
    for (final ring in polygon) {
      if (ring.isEmpty) continue;
      path.moveTo(ring[0].$1, ring[0].$2);
      for (var i = 1; i < ring.length; i++) {
        path.lineTo(ring[i].$1, ring[i].$2);
      }
      path.close();
    }
  }
  return path;
}

final class _DensityCache() {
  int _w = -1;
  int _h = -1;
  double _bandwidth = -1;
  int _thresholds = -1;
  List<ContourMultiPolygon> _levels = const [];

  List<ContourMultiPolygon> compute({
    required double plotW,
    required double plotH,
    required double bandwidth,
    required int thresholds,
  }) {
    final w = plotW.round();
    final h = plotH.round();
    if (w == _w &&
        h == _h &&
        bandwidth == _bandwidth &&
        thresholds == _thresholds) {
      return _levels;
    }
    final x = scaleLinear(domain: [1.2, 5.5], range: [0, plotW]);
    final y = scaleLinear(domain: [40, 98], range: [plotH, 0]);
    _levels = contourDensity<_FaithfulObs>(
      x: (d) => x(d.duration),
      y: (d) => y(d.waiting),
      size: (plotW, plotH),
      bandwidth: bandwidth,
      thresholdsCount: thresholds,
    )(_faithfulData);
    _w = w;
    _h = h;
    _bandwidth = bandwidth;
    _thresholds = thresholds;
    return _levels;
  }
}

/// Live miniature thumbnail for the Density contours gallery card.
class const DensityContoursThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [DensityContoursThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _DensityContoursThumbPainter(
        strokeColor: scheme.brightness == Brightness.dark
            ? const Color(0xFF93C5FD)
            : const Color(0xFF1E3A8A),
        dotColor: scheme.onSurface.withValues(alpha: 0.72),
        devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
      ),
    );
  }
}

class _DensityContoursThumbPainter({
  required final Color strokeColor,
  required final Color dotColor,

  /// The device pixel ratio of the view, for the alpha of the hairlines.
  required final double devicePixelRatio,
}) extends CustomPainter {
  static const double _refW = 240;
  static const double _refH = 140;
  static final ScaleLinear<double> _x = scaleLinear(
    domain: [1.2, 5.5],
    range: [0, _refW],
  );
  static final ScaleLinear<double> _y = scaleLinear(
    domain: [40, 98],
    range: [_refH, 0],
  );
  static final List<ContourMultiPolygon> _levels = contourDensity<_FaithfulObs>(
    x: (d) => _x(d.duration),
    y: (d) => _y(d.waiting),
    size: (_refW, _refH),
    bandwidth: 14,
    thresholdsCount: 14,
  )(_faithfulData);

  // The levels are fixed in the reference box: their paths are built once.
  // Every fourth level is a major line; the others share a minor paint.
  static final (ui.Path, ui.Path, List<ui.Path>) _paths = () {
    final major = ui.Path();
    final minor = ui.Path();
    final fills = <ui.Path>[];
    for (var i = 0; i < _levels.length; i++) {
      final path = _densityContourToPath(_levels[i]);
      fills.add(path);
      (i % 4 == 0 ? major : minor).addPath(path, Offset.zero);
    }
    return (major, minor, fills);
  }();

  static double _dotUnit = -1;
  static ui.Path _dots = ui.Path();

  /// One path holds every sampled observation dot of radius `1.2 / unit`.
  static ui.Path _dotsFor(double unit) {
    if (unit == _dotUnit) return _dots;
    final r = 1.2 / unit;
    final path = ui.Path();
    for (var i = 0; i < _faithfulData.length; i += 2) {
      final d = _faithfulData[i];
      path.addOval(
        Rect.fromCircle(
          center: Offset(_x(d.duration), _y(d.waiting)),
          radius: r,
        ),
      );
    }
    _dotUnit = unit;
    return _dots = path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    const pad = 8.0;
    final w = math.max<double>(1, size.width - pad * 2);
    final h = math.max<double>(1, size.height - pad * 2);
    final sx = w / _refW;
    final sy = h / _refH;
    final unit = math.min(sx, sy);

    canvas
      ..save()
      ..translate(pad, pad)
      ..scale(sx, sy);

    final (major, minor, fills) = _paths;
    final fillPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = strokeColor.withValues(alpha: 0.045);
    for (final path in fills) {
      canvas.drawPath(path, fillPaint);
    }
    // A hairline (width 0, one device pixel) is the cheapest stroke on the
    // web renderer; the alpha scaled by width * devicePixelRatio keeps the
    // ink of the old 0.75 logical px stroke.
    final ink = 0.75 * devicePixelRatio;
    final linePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0
      ..color = strokeColor.withValues(alpha: (0.3 * ink).clamp(0.0, 1.0));
    canvas.drawPath(minor, linePaint);
    linePaint.color = strokeColor.withValues(
      alpha: (0.65 * ink).clamp(0.0, 1.0),
    );
    canvas
      ..drawPath(major, linePaint)
      ..drawPath(_dotsFor(unit), Paint()..color = dotColor)
      ..restore();
  }

  @override
  bool shouldRepaint(covariant _DensityContoursThumbPainter oldDelegate) =>
      strokeColor != oldDelegate.strokeColor ||
      dotColor != oldDelegate.dotColor ||
      devicePixelRatio != oldDelegate.devicePixelRatio;
}

/// Interactive Density contours visualization (`@d3/density-contours`).
class const DensityContoursPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [DensityContoursPage].
  this;

  @override
  State<DensityContoursPage> createState() => _DensityContoursPageState();
}

class _DensityContoursPageState() extends State<DensityContoursPage> {
  double _bandwidth = 24;
  int _thresholds = 24;
  bool _showFill = true;
  bool _showPoints = true;
  final ValueNotifier<int?> _hoveredIndex = ValueNotifier<int?>(null);
  final AxisPaintCache _axisCache = AxisPaintCache();

  /// Shared across mounts: reopening the page at the same size and options
  /// reuses the levels.
  static final _DensityCache _densityCache = _DensityCache();
  final d3fmt.NumberFormat _durFmt = d3fmt.format('.2f');
  final d3fmt.NumberFormat _waitFmt = d3fmt.format('.1f');

  @override
  void dispose() {
    _hoveredIndex.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);

    return GalleryChartScaffold(
      entry: widget.entry,
      controls: Wrap(
        spacing: 14,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Bandwidth',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(
                width: 140,
                child: Slider(
                  value: _bandwidth,
                  min: 8,
                  max: 48,
                  divisions: 40,
                  onChanged: (v) =>
                      setState(() => _bandwidth = v.roundToDouble()),
                ),
              ),
              Text(
                '${_bandwidth.round()} px',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Levels',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(
                width: 120,
                child: Slider(
                  value: _thresholds.toDouble(),
                  min: 8,
                  max: 36,
                  divisions: 28,
                  onChanged: (v) => setState(() => _thresholds = v.round()),
                ),
              ),
              Text(
                '$_thresholds',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          FilterChip(
            label: const Text('Tint fill'),
            selected: _showFill,
            onSelected: (v) => setState(() => _showFill = v),
          ),
          FilterChip(
            label: const Text('Observations'),
            selected: _showPoints,
            onSelected: (v) => setState(() => _showPoints = v),
          ),
        ],
      ),
      readout: ValueListenableBuilder<int?>(
        valueListenable: _hoveredIndex,
        builder: (context, idx, _) {
          if (idx == null) {
            return Text(
              'Hover any point in the bimodal Old Faithful scatter to inspect '
              'eruption duration and waiting time (${_faithfulData.length} '
              'observations, bandwidth ${_bandwidth.round()} px).',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            );
          }
          final obs = _faithfulData[idx];
          final mode = obs.duration < 3.1 ? 'Short mode' : 'Long mode';
          return Wrap(
            spacing: 16,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Observation #${idx + 1} ($mode)',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'Duration ${_durFmt(obs.duration)} min',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'Waiting ${_waitFmt(obs.waiting)} min',
                style: theme.textTheme.bodySmall?.copyWith(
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
          void updateHover(Offset local) {
            const marginLeft = 56.0;
            const marginRight = 24.0;
            const marginTop = 26.0;
            const marginBottom = 42.0;
            final plotW = math.max<double>(
              40,
              size.width - marginLeft - marginRight,
            );
            final plotH = math.max<double>(
              40,
              size.height - marginTop - marginBottom,
            );
            final lx = local.dx - marginLeft;
            final ly = local.dy - marginTop;
            if (lx < 0 || lx > plotW || ly < 0 || ly > plotH) {
              _hoveredIndex.value = null;
              return;
            }
            final x = scaleLinear(domain: [1.2, 5.5], range: [0, plotW]);
            final y = scaleLinear(domain: [40, 98], range: [plotH, 0]);
            var bestDist2 = 28.0 * 28.0;
            int? bestIdx;
            for (var i = 0; i < _faithfulData.length; i++) {
              final d = _faithfulData[i];
              final dx = x(d.duration) - lx;
              final dy = y(d.waiting) - ly;
              final d2 = dx * dx + dy * dy;
              if (d2 < bestDist2) {
                bestDist2 = d2;
                bestIdx = i;
              }
            }
            _hoveredIndex.value = bestIdx;
          }

          return MouseRegion(
            onHover: (e) => updateHover(e.localPosition),
            onExit: (_) => _hoveredIndex.value = null,
            child: GestureDetector(
              onTapDown: (d) => updateHover(d.localPosition),
              child: CustomPaint(
                size: size,
                foregroundPainter: _DensityHoverPainter(
                  hoveredIndex: _hoveredIndex,
                  colorScheme: scheme,
                ),
                child: RepaintBoundary(
                  child: CustomPaint(
                    size: size,
                    painter: _DensityContoursPainter(
                      bandwidth: _bandwidth,
                      thresholds: _thresholds,
                      showFill: _showFill,
                      showPoints: _showPoints,
                      colorScheme: scheme,
                      axisCache: _axisCache,
                      densityCache: _densityCache,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_contour_port (contourDensity 2D kernel '
          'density estimator), flutter_d3_scale_port (scaleLinear), '
          'flutter_d3_scale_chromatic_port (interpolateBlues / '
          'interpolatePuBu), flutter_d3_axis_port, and flutter_d3_random_port.',
    );
  }
}

class _DensityContoursPainter({
  required final double bandwidth,
  required final int thresholds,
  required final bool showFill,
  required final bool showPoints,
  required final ColorScheme colorScheme,
  required final AxisPaintCache axisCache,
  required final _DensityCache densityCache,
}) extends CustomPainter {
  static final Color Function(double) _blues = interpolateBlues
      .toUiColorInterpolator();
  static final Color Function(double) _gnBu = interpolateGnBu
      .toUiColorInterpolator();

  @override
  void paint(Canvas canvas, Size size) {
    const marginLeft = 56.0;
    const marginRight = 24.0;
    const marginTop = 26.0;
    const marginBottom = 42.0;

    final plotW = math.max<double>(40, size.width - marginLeft - marginRight);
    final plotH = math.max<double>(40, size.height - marginTop - marginBottom);

    final x = scaleLinear(domain: [1.2, 5.5], range: [0, plotW]);
    final y = scaleLinear(domain: [40, 98], range: [plotH, 0]);

    final domainColor = colorScheme.onSurface.withValues(alpha: 0.65);
    final gridColor = colorScheme.outlineVariant.withValues(alpha: 0.45);
    final labelStyle = TextStyle(
      color: colorScheme.onSurface.withValues(alpha: 0.8),
      fontSize: 11,
      fontFamily: 'sans-serif',
    );

    final leftAxis = Axis.linear(AxisOrientation.left, y)
      ..ticksCount(6)
      ..tickSizeOuter = 0;
    final bottomAxis = Axis.linear(AxisOrientation.bottom, x)
      ..ticksCount(math.max(5, (plotW / 80).floor()))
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
        gridLength: plotW,
      ),
    );
    paintAxis(
      canvas,
      bottomAxis.layout(),
      origin: Offset(marginLeft, marginTop + plotH),
      cache: axisCache,
      style: AxisStyle(domainColor: domainColor, labelStyle: labelStyle),
    );

    TextPainter(
        text: TextSpan(
          text: '↑ Waiting time (min)',
          style: labelStyle.copyWith(fontWeight: FontWeight.w600),
        ),
        textDirection: TextDirection.ltr,
      )
      ..layout()
      ..paint(canvas, const Offset(marginLeft, 6));

    final xTitle = TextPainter(
      text: TextSpan(
        text: 'Eruption duration (min) →',
        style: labelStyle.copyWith(fontWeight: FontWeight.w600),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    xTitle.paint(
      canvas,
      Offset(marginLeft + plotW - xTitle.width, size.height - 16),
    );

    final levels = densityCache.compute(
      plotW: plotW,
      plotH: plotH,
      bandwidth: bandwidth,
      thresholds: thresholds,
    );

    final isDark = colorScheme.brightness == Brightness.dark;
    final interp = isDark ? _gnBu : _blues;
    final contourStrokeBase = isDark
        ? const Color(0xFF93C5FD)
        : const Color(0xFF1E3A8A);

    canvas
      ..save()
      ..translate(marginLeft, marginTop)
      ..clipRect(Rect.fromLTWH(0, 0, plotW, plotH));

    final fillPaint = Paint()..style = PaintingStyle.fill;
    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round;

    final maxVal = levels.isEmpty
        ? 1.0
        : math.max<double>(1e-9, levels.last.value);
    // The level lines do not cross: the major and the minor lines each go
    // into one path, stroked once after the fills.
    final majorPath = ui.Path();
    final minorPath = ui.Path();
    for (var i = 0; i < levels.length; i++) {
      final c = levels[i];
      final path = _densityContourToPath(c);
      final t = (c.value / maxVal).clamp(0.0, 1.0);
      if (showFill) {
        fillPaint.color = interp(0.18 + 0.72 * t)
            .withValues(alpha: isDark ? 0.10 : 0.08);
        canvas.drawPath(path, fillPaint);
      }
      (i % 5 == 0 ? majorPath : minorPath).addPath(path, Offset.zero);
    }
    strokePaint
      ..color = contourStrokeBase.withValues(alpha: isDark ? 0.34 : 0.28)
      ..strokeWidth = 0.75;
    canvas.drawPath(minorPath, strokePaint);
    strokePaint
      ..color = contourStrokeBase.withValues(alpha: isDark ? 0.75 : 0.65)
      ..strokeWidth = 1.35;
    canvas.drawPath(majorPath, strokePaint);

    if (showPoints) {
      final haloPaint = Paint()
        ..color = colorScheme.surfaceContainerLowest.withValues(alpha: 0.75);
      final dotPaint = Paint()
        ..color = colorScheme.onSurface.withValues(alpha: isDark ? 0.78 : 0.72);
      for (final d in _faithfulData) {
        final center = Offset(x(d.duration), y(d.waiting));
        canvas
          ..drawCircle(center, 3.1, haloPaint)
          ..drawCircle(center, 2.1, dotPaint);
      }
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _DensityContoursPainter oldDelegate) =>
      bandwidth != oldDelegate.bandwidth ||
      thresholds != oldDelegate.thresholds ||
      showFill != oldDelegate.showFill ||
      showPoints != oldDelegate.showPoints ||
      colorScheme != oldDelegate.colorScheme;
}

/// Crosshair and marker of the hovered observation, repainted alone on each
/// pointer move.
class _DensityHoverPainter({
  required final ValueNotifier<int?> hoveredIndex,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  this : super(repaint: hoveredIndex);

  @override
  void paint(Canvas canvas, Size size) {
    final idx = hoveredIndex.value;
    if (idx == null) return;
    const marginLeft = 56.0;
    const marginRight = 24.0;
    const marginTop = 26.0;
    const marginBottom = 42.0;

    final plotW = math.max<double>(40, size.width - marginLeft - marginRight);
    final plotH = math.max<double>(40, size.height - marginTop - marginBottom);
    final x = scaleLinear(domain: [1.2, 5.5], range: [0, plotW]);
    final y = scaleLinear(domain: [40, 98], range: [plotH, 0]);

    final obs = _faithfulData[idx];
    final pt = Offset(x(obs.duration), y(obs.waiting));
    final linePaint = Paint()
      ..color = colorScheme.outline.withValues(alpha: 0.55)
      ..strokeWidth = 0.9;
    canvas
      ..save()
      ..translate(marginLeft, marginTop)
      ..clipRect(Rect.fromLTWH(0, 0, plotW, plotH))
      ..drawLine(Offset(pt.dx, 0), Offset(pt.dx, plotH), linePaint)
      ..drawLine(Offset(0, pt.dy), Offset(plotW, pt.dy), linePaint)
      ..drawCircle(pt, 7, Paint()..color = colorScheme.surfaceContainerLowest)
      ..drawCircle(pt, 4.8, Paint()..color = colorScheme.primary)
      ..restore();
  }

  @override
  bool shouldRepaint(covariant _DensityHoverPainter oldDelegate) =>
      hoveredIndex != oldDelegate.hoveredIndex ||
      colorScheme != oldDelegate.colorScheme;
}
