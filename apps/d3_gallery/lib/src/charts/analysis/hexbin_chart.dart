// Original code, not ported from D3: Hexbin chart (@d3/hexbin).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_array_port/flutter_d3_array_port.dart' as d3a;
import 'package:flutter_d3_axis_port/flutter_d3_axis_port.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_random_port/flutter_d3_random_port.dart';
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:material_ui/material_ui.dart' hide Axis;

final class const _Diamond(final double carat, final double price);

/// Deterministic diamond dataset modeled after the ggplot2 / Observable
/// `@d3/hexbin` diamonds corpus (carat vs. price in USD).
final List<_Diamond> _diamonds = _generateDiamonds();

List<_Diamond> _generateDiamonds() {
  final rng = randomLcg(42071);
  final normal = randomNormal.source(rng)();
  const spikes = <double>[0.31, 0.41, 0.51, 0.71, 0.91, 1.02, 1.22, 1.52, 2.02];
  const weights = <double>[
    0.16,
    0.11,
    0.16,
    0.14,
    0.09,
    0.15,
    0.06,
    0.08,
    0.05,
  ];
  final result = <_Diamond>[];
  const count = 1400;

  for (var i = 0; i < count; i++) {
    final u = rng();
    double carat;
    if (u < 0.72) {
      var pick = rng();
      var idx = 0;
      for (var w = 0; w < weights.length; w++) {
        pick -= weights[w];
        if (pick <= 0) {
          idx = w;
          break;
        }
      }
      final base = spikes[idx];
      final jitter = normal().abs() * (base < 0.8 ? 0.055 : 0.11);
      carat = (base + jitter - 0.015).clamp(0.20, 3.45);
    } else {
      final logC = -0.35 + normal() * 0.56;
      carat = math.exp(logC).clamp(0.20, 3.60);
    }

    final qualityNoise = normal() * 0.24;
    final price = (4650 * math.pow(carat, 1.66) * math.exp(qualityNoise)).clamp(
      320.0,
      18800.0,
    );
    result.add(_Diamond(carat, price));
  }
  return List<_Diamond>.unmodifiable(result);
}

enum _HexPalette(final String label) {
  buPu('BuPu'),
  viridis('Viridis'),
  ylGnBu('YlGnBu'),
  turbo('Turbo'),
}

Color Function(double) _paletteInterpolator(_HexPalette palette) =>
    switch (palette) {
      _HexPalette.buPu => interpolateBuPu.toUiColorInterpolator(),
      _HexPalette.viridis => interpolateViridis.toUiColorInterpolator(),
      _HexPalette.ylGnBu => interpolateYlGnBu.toUiColorInterpolator(),
      _HexPalette.turbo => interpolateTurbo.toUiColorInterpolator(),
    };

final class _HexBin({required final double cx, required final double cy}) {
  final List<_Diamond> items = <_Diamond>[];

  int get count => items.length;
}

List<_HexBin> _binDiamonds({
  required ScaleLog<double> xScale,
  required ScaleLog<double> yScale,
  required double radius,
}) {
  final dx = radius * math.sqrt(3);
  final dy = radius * 1.5;
  final bins = <int, _HexBin>{};

  for (final d in _diamonds) {
    final px = xScale(d.carat);
    final py = yScale(d.price);
    final pj = (py / dy).round();
    final odd = (pj & 1) != 0;
    final pi = (px / dx - (odd ? 0.5 : 0.0)).round();

    var bestI = pi;
    var bestJ = pj;
    var cx1 = (pi + (odd ? 0.5 : 0.0)) * dx;
    var cy1 = pj * dy;

    final pj2 = pj + (py < cy1 ? -1 : 1);
    final odd2 = (pj2 & 1) != 0;
    final pi2 = odd ? (px < cx1 ? pi : pi + 1) : (px < cx1 ? pi - 1 : pi);
    final cx2 = (pi2 + (odd2 ? 0.5 : 0.0)) * dx;
    final cy2 = pj2 * dy;

    final d1 = (px - cx1) * (px - cx1) + (py - cy1) * (py - cy1);
    final d2 = (px - cx2) * (px - cx2) + (py - cy2) * (py - cy2);
    if (d2 < d1) {
      bestI = pi2;
      bestJ = pj2;
      cx1 = cx2;
      cy1 = cy2;
    }

    final key = (bestI + 2048) * 8192 + (bestJ + 2048);
    (bins[key] ??= _HexBin(cx: cx1, cy: cy1)).items.add(d);
  }
  return bins.values.toList(growable: false);
}

Path _hexagonPath(double cx, double cy, double r) =>
    _addHexagon(Path(), cx, cy, r);

/// Adds one closed hexagon of radius [r] around `(cx, cy)` to [path].
Path _addHexagon(Path path, double cx, double cy, double r) {
  for (var k = 0; k < 6; k++) {
    final angle = k * math.pi / 3 - math.pi / 2;
    final x = cx + r * math.cos(angle);
    final y = cy + r * math.sin(angle);
    if (k == 0) {
      path.moveTo(x, y);
    } else {
      path.lineTo(x, y);
    }
  }
  return path..close();
}

/// Static miniature thumbnail for the Hexbin gallery card.
class const HexbinThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [HexbinThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(painter: _HexbinThumbnailPainter(colorScheme: scheme));
  }
}

class _HexbinThumbnailPainter({required final ColorScheme colorScheme})
    extends CustomPainter {
  static Size? _cachedSize;
  static Map<Color, Path> _pathsByColor = const {};

  /// One path per fill color: the bins and their colors depend on the size
  /// only.
  static Map<Color, Path> _pathsFor(Size size) {
    if (size == _cachedSize) return _pathsByColor;
    const pad = 8.0;
    final w = math.max<double>(16, size.width - pad * 2);
    final h = math.max<double>(16, size.height - pad * 2);

    final x = scaleLog(domain: [0.2, 3.6], range: [pad, pad + w]);
    final y = scaleLog(domain: [300, 20000], range: [pad + h, pad]);
    final radius = math.max<double>(4.2, math.min(w, h) / 17);
    final bins = _binDiamonds(xScale: x, yScale: y, radius: radius);
    final maxCount = d3a.maxBy(bins, (b) => b.count) ?? 1;

    final color = scaleSequential(
      interpolateBuPu.toUiColorInterpolator(),
      domain: [0, maxCount],
    )..clamp = true;

    final paths = <Color, Path>{};
    for (final bin in bins) {
      _addHexagon(
        paths[color(bin.count)] ??= Path(),
        bin.cx,
        bin.cy,
        radius * 0.96,
      );
    }
    _cachedSize = size;
    return _pathsByColor = paths;
  }

  @override
  void paint(Canvas canvas, Size size) {
    // The hexagons do not touch, so the fill order does not show; the thin
    // separators around them are invisible at card size.
    final fillPaint = Paint()..style = PaintingStyle.fill;
    for (final MapEntry(key: color, value: path) in _pathsFor(size).entries) {
      fillPaint.color = color;
      canvas.drawPath(path, fillPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _HexbinThumbnailPainter oldDelegate) => false;
}

/// Interactive Hexbin density visualization (`@d3/hexbin`).
class const HexbinPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [HexbinPage].
  this;

  @override
  State<HexbinPage> createState() => _HexbinPageState();
}

class _HexbinPageState() extends State<HexbinPage> {
  static const double _marginLeft = 64;
  static const double _marginRight = 24;
  static const double _marginTop = 26;
  static const double _marginBottom = 46;

  double _hexRadius = 11;
  _HexPalette _palette = _HexPalette.buPu;
  final ValueNotifier<_HexBin?> _hoveredBin = ValueNotifier<_HexBin?>(null);
  final AxisPaintCache _axisCache = AxisPaintCache();

  static final d3fmt.NumberFormat _priceFmt = d3fmt.format(r'$,.0f');
  static final d3fmt.NumberFormat _caratFmt = d3fmt.format('.2f');
  static final d3fmt.NumberFormat _pctFmt = d3fmt.format('.1%');

  @override
  void dispose() {
    _hoveredBin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 480,
      controls: Wrap(
        spacing: 14,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Hex radius: ${_hexRadius.round()} px',
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(fontFamily: 'monospace'),
              ),
              SizedBox(
                width: 150,
                child: Slider(
                  value: _hexRadius,
                  min: 6,
                  max: 24,
                  divisions: 18,
                  onChanged: (v) {
                    _hoveredBin.value = null;
                    setState(() => _hexRadius = v);
                  },
                ),
              ),
            ],
          ),
          SegmentedButton<_HexPalette>(
            segments: [
              for (final p in _HexPalette.values)
                ButtonSegment<_HexPalette>(value: p, label: Text(p.label)),
            ],
            selected: {_palette},
            onSelectionChanged: (v) => setState(() => _palette = v.first),
          ),
        ],
      ),
      readout: ValueListenableBuilder<_HexBin?>(
        valueListenable: _hoveredBin,
        builder: (context, bin, _) {
          if (bin == null) {
            return Text(
              'Hover any hexagon to inspect density, centroid carat & price '
              '(${_diamonds.length} diamonds on log–log scales).',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            );
          }
          final meanCarat = d3a.meanBy(bin.items, (d) => d.carat) ?? 0;
          final medPrice = d3a.medianBy(bin.items, (d) => d.price) ?? 0;
          final share = bin.count / _diamonds.length;
          return Wrap(
            spacing: 14,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '${bin.count} diamonds (${_pctFmt(share)})',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'Centroid: ${_caratFmt(meanCarat)} ct · '
                'Median price: ${_priceFmt(medPrice)}',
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
          final plotW = math.max<double>(
            40,
            size.width - _marginLeft - _marginRight,
          );
          final plotH = math.max<double>(
            40,
            size.height - _marginTop - _marginBottom,
          );
          final xScale = scaleLog(domain: [0.2, 3.6], range: [0, plotW]);
          final yScale = scaleLog(domain: [300, 20000], range: [plotH, 0]);
          final bins = _binDiamonds(
            xScale: xScale,
            yScale: yScale,
            radius: _hexRadius,
          );

          void hitTest(Offset local) {
            final px = local.dx - _marginLeft;
            final py = local.dy - _marginTop;
            if (px < -_hexRadius ||
                px > plotW + _hexRadius ||
                py < -_hexRadius ||
                py > plotH + _hexRadius) {
              _hoveredBin.value = null;
              return;
            }
            _HexBin? hit;
            var bestD2 = (_hexRadius * 1.15) * (_hexRadius * 1.15);
            for (final bin in bins) {
              final dx = bin.cx - px;
              final dy = bin.cy - py;
              final d2 = dx * dx + dy * dy;
              if (d2 < bestD2) {
                bestD2 = d2;
                hit = bin;
              }
            }
            _hoveredBin.value = hit;
          }

          return MouseRegion(
            onHover: (e) => hitTest(e.localPosition),
            onExit: (_) => _hoveredBin.value = null,
            child: GestureDetector(
              onTapDown: (d) => hitTest(d.localPosition),
              child: CustomPaint(
                size: size,
                foregroundPainter: _HexbinHoverPainter(
                  radius: _hexRadius,
                  hoveredBin: _hoveredBin,
                  colorScheme: scheme,
                ),
                child: RepaintBoundary(
                  child: CustomPaint(
                    size: size,
                    painter: _HexbinPainter(
                      bins: bins,
                      xScale: xScale,
                      yScale: yScale,
                      radius: _hexRadius,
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
          'Built with flutter_d3_scale_port (scaleLog, scaleSequential), '
          'flutter_d3_scale_chromatic_port (interpolateBuPu, '
          'interpolateViridis, interpolateYlGnBu, interpolateTurbo), '
          'flutter_d3_axis_port, and flutter_d3_array_port.',
    );
  }
}

class _HexbinPainter({
  required final List<_HexBin> bins,
  required final ScaleLog<double> xScale,
  required final ScaleLog<double> yScale,
  required final double radius,
  required final _HexPalette palette,
  required final ColorScheme colorScheme,
  required final AxisPaintCache axisCache,
}) extends CustomPainter {
  static const double _marginLeft = 64;
  static const double _marginRight = 24;
  static const double _marginTop = 26;
  static const double _marginBottom = 46;

  static final d3fmt.NumberFormat _priceFmt = d3fmt.format(r'$,.0f');

  @override
  void paint(Canvas canvas, Size size) {
    final plotW = math.max<double>(40, size.width - _marginLeft - _marginRight);
    final plotH = math.max<double>(
      40,
      size.height - _marginTop - _marginBottom,
    );

    final domainColor = colorScheme.onSurface.withValues(alpha: 0.65);
    final gridColor = colorScheme.outlineVariant.withValues(alpha: 0.45);
    final labelStyle = TextStyle(
      color: colorScheme.onSurface.withValues(alpha: 0.8),
      fontSize: 11,
      fontFamily: 'sans-serif',
    );

    final bottomAxis = Axis.bottom(AxisScale.log(xScale))
      ..tickValues = const [0.2, 0.3, 0.5, 0.7, 1.0, 1.5, 2.0, 3.0]
      ..tickSizeOuter = 0
      ..tickFormat = ((v) => v == v.roundToDouble() ? '${v.toInt()}' : '$v');

    final leftAxis = Axis.left(AxisScale.log(yScale))
      ..tickValues = const [300, 500, 1000, 2000, 5000, 10000, 20000]
      ..tickSizeOuter = 0
      ..tickFormat = _priceFmt.call;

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

    final maxCount = d3a.maxBy(bins, (b) => b.count) ?? 1;
    final interpolator = _paletteInterpolator(palette);
    final colorScale = scaleSequential(interpolator, domain: [0, maxCount])
      ..clamp = true;

    canvas
      ..save()
      ..clipRect(Rect.fromLTWH(_marginLeft, _marginTop, plotW, plotH))
      ..translate(_marginLeft, _marginTop);

    final fillPaint = Paint()..style = PaintingStyle.fill;
    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..color = colorScheme.surfaceContainerLowest.withValues(alpha: 0.8);

    for (final bin in bins) {
      final path = _hexagonPath(bin.cx, bin.cy, radius);
      fillPaint.color = colorScale(bin.count);
      canvas
        ..drawPath(path, fillPaint)
        ..drawPath(path, strokePaint);
    }
    canvas.restore();

    // Axis titles.
    final titleStyle = TextStyle(
      color: colorScheme.onSurface,
      fontSize: 11.5,
      fontWeight: FontWeight.w700,
    );
    TextPainter(
        text: TextSpan(text: '↑ Price (USD, log)', style: titleStyle),
        textDirection: TextDirection.ltr,
      )
      ..layout()
      ..paint(canvas, const Offset(_marginLeft - 24, 6));

    final xTitle = TextPainter(
      text: TextSpan(text: 'Carat (log) →', style: titleStyle),
      textDirection: TextDirection.ltr,
    )..layout();
    xTitle.paint(
      canvas,
      Offset(_marginLeft + plotW - xTitle.width, _marginTop + plotH + 26),
    );

    // Continuous color density legend in bottom-right corner of plot.
    _paintLegend(canvas, plotW, plotH, maxCount, interpolator);
  }

  void _paintLegend(
    Canvas canvas,
    double plotW,
    double plotH,
    int maxCount,
    Color Function(double) interpolator,
  ) {
    const legendW = 140.0;
    const legendH = 10.0;
    final lx = _marginLeft + plotW - legendW - 14;
    final ly = _marginTop + plotH - 36;

    final bg = _legendBox(plotW, plotH);
    canvas
      ..drawRRect(
        bg,
        Paint()..color = colorScheme.surfaceContainerLow.withValues(alpha: 0.9),
      )
      ..drawRRect(
        bg,
        Paint()
          ..style = PaintingStyle.stroke
          ..color = colorScheme.outlineVariant,
      );

    TextPainter(
        text: TextSpan(
          text: 'Diamonds per hex',
          style: TextStyle(
            color: colorScheme.onSurface,
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
      )
      ..layout()
      ..paint(canvas, Offset(lx, ly - 14));

    const steps = 28;
    const stepW = legendW / steps;
    for (var i = 0; i < steps; i++) {
      final t = i / (steps - 1);
      canvas.drawRect(
        Rect.fromLTWH(lx + i * stepW, ly, stepW + 0.5, legendH),
        Paint()..color = interpolator(t),
      );
    }

    final tickStyle = TextStyle(
      color: colorScheme.onSurfaceVariant,
      fontSize: 9.5,
      fontFamily: 'monospace',
    );
    TextPainter(
        text: TextSpan(text: '1', style: tickStyle),
        textDirection: TextDirection.ltr,
      )
      ..layout()
      ..paint(canvas, Offset(lx, ly + legendH + 2));

    final maxLabel = TextPainter(
      text: TextSpan(text: '$maxCount', style: tickStyle),
      textDirection: TextDirection.ltr,
    )..layout();
    maxLabel.paint(
      canvas,
      Offset(lx + legendW - maxLabel.width, ly + legendH + 2),
    );
  }

  /// The rounded box of the density legend.
  static RRect _legendBox(double plotW, double plotH) {
    const legendW = 140.0;
    final lx = _marginLeft + plotW - legendW - 14;
    final ly = _marginTop + plotH - 36;
    return RRect.fromRectAndRadius(
      Rect.fromLTWH(lx - 10, ly - 18, legendW + 20, 44),
      const Radius.circular(8),
    );
  }

  @override
  bool shouldRepaint(covariant _HexbinPainter oldDelegate) =>
      bins != oldDelegate.bins ||
      radius != oldDelegate.radius ||
      palette != oldDelegate.palette ||
      colorScheme != oldDelegate.colorScheme;
}

/// Outline of the hovered hexagon, repainted alone on each pointer move.
class _HexbinHoverPainter({
  required final double radius,
  required final ValueNotifier<_HexBin?> hoveredBin,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  this : super(repaint: hoveredBin);

  static const double _marginLeft = 64;
  static const double _marginRight = 24;
  static const double _marginTop = 26;
  static const double _marginBottom = 46;

  @override
  void paint(Canvas canvas, Size size) {
    final hovered = hoveredBin.value;
    if (hovered == null) return;
    final plotW = math.max<double>(40, size.width - _marginLeft - _marginRight);
    final plotH = math.max<double>(
      40,
      size.height - _marginTop - _marginBottom,
    );
    // The legend stays over the hovered outline, as in one painter: the
    // clip is the plot minus the legend box.
    canvas
      ..save()
      ..clipPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(Rect.fromLTWH(_marginLeft, _marginTop, plotW, plotH))
          ..addRRect(_HexbinPainter._legendBox(plotW, plotH)),
      )
      ..translate(_marginLeft, _marginTop)
      ..drawPath(
        _hexagonPath(hovered.cx, hovered.cy, radius),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..color = colorScheme.onSurface,
      )
      ..drawCircle(
        Offset(hovered.cx, hovered.cy),
        2.6,
        Paint()..color = colorScheme.onSurface,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(covariant _HexbinHoverPainter oldDelegate) =>
      radius != oldDelegate.radius ||
      hoveredBin != oldDelegate.hoveredBin ||
      colorScheme != oldDelegate.colorScheme;
}
