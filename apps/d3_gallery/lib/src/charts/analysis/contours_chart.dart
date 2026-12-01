// Original code, not ported from D3: Goldstein–Price contours chart (@d3/contours).

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_axis_port/flutter_d3_axis_port.dart';
import 'package:flutter_d3_contour_port/flutter_d3_contour_port.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:material_ui/material_ui.dart' hide Axis;

const int _gridW = 120;
const int _gridH = 90;
const double _xMin = -2;
const double _xMax = 2;
const double _yMin = -2;
const double _yMax = 1;

/// Evaluates the classic Goldstein–Price mathematical test function at
/// `(x, y)`.
///
/// Has its global minimum `f(0, -1) = 3`.
double _goldsteinPrice(double x, double y) {
  final a = x + y + 1.0;
  final b = 2.0 * x - 3.0 * y;
  final term1 =
      1.0 +
      a *
          a *
          (19.0 -
              14.0 * x +
              3.0 * x * x -
              14.0 * y +
              6.0 * x * y +
              3.0 * y * y);
  final term2 =
      30.0 +
      b *
          b *
          (18.0 -
              32.0 * x +
              12.0 * x * x +
              48.0 * y -
              36.0 * x * y +
              27.0 * y * y);
  return term1 * term2;
}

/// Samples the Goldstein–Price function on a [w] × [h] grid where row `0`
/// corresponds to `y = _yMax` (top) and row `h - 1` to `y = _yMin` (bottom).
Float64List _sampleGoldsteinPrice(int w, int h) {
  final values = Float64List(w * h);
  for (var j = 0; j < h; j++) {
    final y = _yMax - (j + 0.5) / h * (_yMax - _yMin);
    for (var i = 0; i < w; i++) {
      final x = _xMin + (i + 0.5) / w * (_xMax - _xMin);
      values[j * w + i] = _goldsteinPrice(x, y);
    }
  }
  return values;
}

/// Precomputed Goldstein–Price grid of the detail page.
final Float64List _gpGrid = _sampleGoldsteinPrice(_gridW, _gridH);

List<double> _logThresholds(int count) {
  const minExp = 1.0;
  const maxExp = 20.0;
  return [
    for (var i = 0; i < count; i++)
      math.pow(2.0, minExp + (maxExp - minExp) * (i / (count - 1))).toDouble(),
  ];
}

enum _SurfacePalette(final String label) {
  magma('Magma'),
  viridis('Viridis'),
  turbo('Turbo'),
  plasma('Plasma'),
}

Color Function(double) _paletteColor(_SurfacePalette palette) =>
    switch (palette) {
      _SurfacePalette.magma => interpolateMagma.toUiColorInterpolator(),
      _SurfacePalette.viridis => interpolateViridis.toUiColorInterpolator(),
      _SurfacePalette.turbo => interpolateTurbo.toUiColorInterpolator(),
      _SurfacePalette.plasma => interpolatePlasma.toUiColorInterpolator(),
    };

ui.Path _gridContourToPath(ContourMultiPolygon contour, double sx, double sy) {
  final path = ui.Path()..fillType = ui.PathFillType.evenOdd;
  for (final polygon in contour.coordinates) {
    for (final ring in polygon) {
      if (ring.isEmpty) continue;
      path.moveTo(ring[0].$1 * sx, ring[0].$2 * sy);
      for (var i = 1; i < ring.length; i++) {
        path.lineTo(ring[i].$1 * sx, ring[i].$2 * sy);
      }
      path.close();
    }
  }
  return path;
}

/// Live miniature thumbnail for the Goldstein–Price contours gallery card.
class const ContoursThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [ContoursThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _ContoursThumbPainter());
  }
}

class _ContoursThumbPainter() extends CustomPainter {
  // The card is ~150 dp wide: a coarser grid gives the same bands with
  // shorter rings.
  static const int _thumbW = 60;
  static const int _thumbH = 45;
  static final List<double> _thresholds = _logThresholds(16);
  static final List<ContourMultiPolygon> _levels = contours(
    size: (_thumbW, _thumbH),
    thresholdsValues: _thresholds,
  )(_sampleGoldsteinPrice(_thumbW, _thumbH));
  static final Color Function(double) _interp = interpolateMagma
      .toUiColorInterpolator();
  static final ScaleLog<double> _colorScale = scaleLog(
    domain: [_thresholds.first, _thresholds.last],
    range: [0.0, 1.0],
  )..clamp = true;
  static final List<Color> _colors = [
    for (final c in _levels) _interp(_colorScale(c.value)),
  ];
  static Size? _pathSize;
  static List<ui.Path> _paths = const [];

  @override
  void paint(Canvas canvas, Size size) {
    if (_pathSize != size) {
      final sx = size.width / _thumbW;
      final sy = size.height / _thumbH;
      _paths = [for (final c in _levels) _gridContourToPath(c, sx, sy)];
      _pathSize = size;
    }
    final fillPaint = Paint()..style = PaintingStyle.fill;

    canvas
      ..save()
      ..clipRRect(
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(6)),
      )
      ..drawRect(Offset.zero & size, Paint()..color = _interp(0));

    // The thin white separators between levels are invisible at card size.
    for (var i = 0; i < _paths.length; i++) {
      fillPaint.color = _colors[i];
      canvas.drawPath(_paths[i], fillPaint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ContoursThumbPainter oldDelegate) => false;
}

/// Interactive Goldstein–Price contours visualization (`@d3/contours`).
class const ContoursPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [ContoursPage].
  this;

  @override
  State<ContoursPage> createState() => _ContoursPageState();
}

class _ContoursPageState() extends State<ContoursPage> {
  _SurfacePalette _palette = _SurfacePalette.magma;
  int _levelCount = 20;
  bool _smooth = true;
  late List<double> _thresholds = _logThresholds(_levelCount);
  late List<ContourMultiPolygon> _levels = _computeContours();
  final ValueNotifier<(double, double)?> _hoveredCoord =
      ValueNotifier<(double, double)?>(null);
  final AxisPaintCache _axisCache = AxisPaintCache();
  final d3fmt.NumberFormat _coordFmt = d3fmt.format('+.2f');
  final d3fmt.NumberFormat _valFmt = d3fmt.format(',.1f');
  final d3fmt.NumberFormat _sciFmt = d3fmt.format('.2e');

  List<ContourMultiPolygon> _computeContours() => contours(
    size: (_gridW, _gridH),
    smooth: _smooth,
    thresholdsValues: _thresholds,
  )(_gpGrid);

  @override
  void dispose() {
    _hoveredCoord.dispose();
    super.dispose();
  }

  void _update({int? levelCount, bool? smooth}) {
    setState(() {
      if (levelCount != null) {
        _levelCount = levelCount;
        _thresholds = _logThresholds(_levelCount);
      }
      if (smooth != null) _smooth = smooth;
      _levels = _computeContours();
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);

    return GalleryChartScaffold(
      entry: widget.entry,
      controls: Wrap(
        spacing: 12,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final p in _SurfacePalette.values)
            ChoiceChip(
              label: Text(p.label),
              selected: _palette == p,
              onSelected: (_) => setState(() => _palette = p),
            ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Log levels',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(
                width: 135,
                child: Slider(
                  value: _levelCount.toDouble(),
                  min: 10,
                  max: 34,
                  divisions: 24,
                  onChanged: (v) => _update(levelCount: v.round()),
                ),
              ),
              Text(
                '$_levelCount',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          FilterChip(
            label: const Text('Smooth'),
            selected: _smooth,
            onSelected: (v) => _update(smooth: v),
          ),
        ],
      ),
      readout: ValueListenableBuilder<(double, double)?>(
        valueListenable: _hoveredCoord,
        builder: (context, pt, _) {
          if (pt == null) {
            return Text(
              'Hover across the Goldstein–Price domain [-2, 2] × [-2, 1] to '
              'evaluate f(x, y) live · Global minimum f(0, -1) = 3 · '
              'Log-spaced thresholds 2¹ … 2²⁰.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            );
          }
          final (mx, my) = pt;
          final fVal = _goldsteinPrice(mx, my);
          final log2Val = math.log(math.max<double>(1e-9, fVal)) / math.ln2;
          final fStr = fVal >= 10000 ? _sciFmt(fVal) : _valFmt(fVal);
          return Wrap(
            spacing: 16,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '(x, y) = (${_coordFmt(mx)}, ${_coordFmt(my)})',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'f(x, y) = $fStr',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'log₂ f = ${log2Val.toStringAsFixed(2)}',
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
            const marginLeft = 48.0;
            const marginRight = 24.0;
            const marginTop = 20.0;
            const marginBottom = 36.0;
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
              _hoveredCoord.value = null;
              return;
            }
            final x = scaleLinear(domain: [_xMin, _xMax], range: [0, plotW]);
            final y = scaleLinear(domain: [_yMin, _yMax], range: [plotH, 0]);
            _hoveredCoord.value = (x.invert(lx), y.invert(ly));
          }

          return MouseRegion(
            onHover: (e) => updateHover(e.localPosition),
            onExit: (_) => _hoveredCoord.value = null,
            child: GestureDetector(
              onPanUpdate: (d) => updateHover(d.localPosition),
              onTapDown: (d) => updateHover(d.localPosition),
              child: CustomPaint(
                size: size,
                foregroundPainter: _ContoursHoverPainter(
                  hoveredCoord: _hoveredCoord,
                ),
                child: RepaintBoundary(
                  child: CustomPaint(
                    size: size,
                    painter: _ContoursChartPainter(
                      levels: _levels,
                      thresholds: _thresholds,
                      palette: _palette,
                      colorScheme: scheme,
                      axisCache: _axisCache,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_contour_port (contours marching squares with '
          'explicit log-spaced thresholds), flutter_d3_scale_port (scaleLog & '
          'scaleLinear), flutter_d3_scale_chromatic_port (interpolateMagma, '
          'interpolateViridis, interpolateTurbo, interpolatePlasma), and '
          'flutter_d3_axis_port.',
    );
  }
}

class _ContoursChartPainter({
  required final List<ContourMultiPolygon> levels,
  required final List<double> thresholds,
  required final _SurfacePalette palette,
  required final ColorScheme colorScheme,
  required final AxisPaintCache axisCache,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const marginLeft = 48.0;
    const marginRight = 24.0;
    const marginTop = 20.0;
    const marginBottom = 36.0;

    final plotW = math.max<double>(40, size.width - marginLeft - marginRight);
    final plotH = math.max<double>(40, size.height - marginTop - marginBottom);

    final x = scaleLinear(domain: [_xMin, _xMax], range: [0, plotW]);
    final y = scaleLinear(domain: [_yMin, _yMax], range: [plotH, 0]);

    final interp = _paletteColor(palette);
    final colorScale = scaleLog(
      domain: [thresholds.first, thresholds.last],
      range: [0.0, 1.0],
    )..clamp = true;

    final sx = plotW / _gridW;
    final sy = plotH / _gridH;

    canvas
      ..save()
      ..translate(marginLeft, marginTop)
      ..clipRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, 0, plotW, plotH),
          const Radius.circular(8),
        ),
      )
      ..drawRect(Rect.fromLTWH(0, 0, plotW, plotH), Paint()..color = interp(0));

    final fillPaint = Paint()..style = PaintingStyle.fill;
    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.65
      ..color = Colors.white.withValues(alpha: 0.28);

    // The level lines do not cross, so one stroke over all fills draws the
    // same lines as one stroke after each fill.
    final strokePath = ui.Path();
    for (final c in levels) {
      final path = _gridContourToPath(c, sx, sy);
      fillPaint.color = interp(colorScale(c.value));
      canvas.drawPath(path, fillPaint);
      strokePath.addPath(path, Offset.zero);
    }
    canvas.drawPath(strokePath, strokePaint);

    // Highlight global minimum at (0, -1), f = 3.
    final minPt = Offset(x(0), y(-1));
    canvas
      ..drawCircle(
        minPt,
        6.5,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.9)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      )
      ..drawCircle(minPt, 2.5, Paint()..color = Colors.white);

    TextPainter(
        text: const TextSpan(
          text: 'min (0, -1) = 3',
          style: TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontFamily: 'monospace',
            fontWeight: FontWeight.w700,
            shadows: [Shadow(blurRadius: 4)],
          ),
        ),
        textDirection: TextDirection.ltr,
      )
      ..layout()
      ..paint(canvas, Offset(minPt.dx + 9, minPt.dy - 7));

    canvas
      ..restore()
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(marginLeft, marginTop, plotW, plotH),
          const Radius.circular(8),
        ),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = colorScheme.outlineVariant,
      );

    final domainColor = colorScheme.onSurface.withValues(alpha: 0.7);
    final labelStyle = TextStyle(
      color: colorScheme.onSurface.withValues(alpha: 0.85),
      fontSize: 11,
      fontFamily: 'sans-serif',
    );
    final leftAxis = Axis.linear(AxisOrientation.left, y)
      ..ticksCount(6)
      ..tickSizeOuter = 0;
    final bottomAxis = Axis.linear(AxisOrientation.bottom, x)
      ..ticksCount(8)
      ..tickSizeOuter = 0;

    paintAxis(
      canvas,
      leftAxis.layout(),
      origin: const Offset(marginLeft, marginTop),
      cache: axisCache,
      style: AxisStyle(
        domainColor: domainColor,
        showDomain: false,
        labelStyle: labelStyle,
      ),
    );
    paintAxis(
      canvas,
      bottomAxis.layout(),
      origin: Offset(marginLeft, marginTop + plotH),
      cache: axisCache,
      style: AxisStyle(
        domainColor: domainColor,
        showDomain: false,
        labelStyle: labelStyle,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant _ContoursChartPainter oldDelegate) =>
      levels != oldDelegate.levels ||
      thresholds != oldDelegate.thresholds ||
      palette != oldDelegate.palette ||
      colorScheme != oldDelegate.colorScheme;
}

/// Crosshair over the contours, repainted alone on each pointer move.
class _ContoursHoverPainter({
  required final ValueNotifier<(double, double)?> hoveredCoord,
}) extends CustomPainter {
  this : super(repaint: hoveredCoord);

  @override
  void paint(Canvas canvas, Size size) {
    final hovered = hoveredCoord.value;
    if (hovered == null) return;
    const marginLeft = 48.0;
    const marginRight = 24.0;
    const marginTop = 20.0;
    const marginBottom = 36.0;

    final plotW = math.max<double>(40, size.width - marginLeft - marginRight);
    final plotH = math.max<double>(40, size.height - marginTop - marginBottom);
    final x = scaleLinear(domain: [_xMin, _xMax], range: [0, plotW]);
    final y = scaleLinear(domain: [_yMin, _yMax], range: [plotH, 0]);
    final px = x(hovered.$1);
    final py = y(hovered.$2);
    final crossPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.72)
      ..strokeWidth = 1.0;
    canvas
      ..save()
      ..translate(marginLeft, marginTop)
      ..clipRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, 0, plotW, plotH),
          const Radius.circular(8),
        ),
      )
      ..drawLine(Offset(px, 0), Offset(px, plotH), crossPaint)
      ..drawLine(Offset(0, py), Offset(plotW, py), crossPaint)
      ..drawCircle(Offset(px, py), 5, Paint()..color = Colors.black54)
      ..drawCircle(Offset(px, py), 3.2, Paint()..color = Colors.white)
      ..restore();
  }

  @override
  bool shouldRepaint(covariant _ContoursHoverPainter oldDelegate) =>
      hoveredCoord != oldDelegate.hoveredCoord;
}
