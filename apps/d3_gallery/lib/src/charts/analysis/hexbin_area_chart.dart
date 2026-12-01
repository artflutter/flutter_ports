// Original code, not ported from D3: Hexbin area chart (@d3/hexbin-area).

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

final List<_Diamond> _diamonds = _generateDiamonds();

List<_Diamond> _generateDiamonds() {
  final rng = randomLcg(88319);
  final normal = randomNormal.source(rng)();
  const spikes = <double>[0.31, 0.41, 0.51, 0.71, 0.91, 1.02, 1.22, 1.52, 2.02];
  const weights = <double>[
    0.15,
    0.11,
    0.16,
    0.14,
    0.10,
    0.15,
    0.06,
    0.08,
    0.05,
  ];
  final result = <_Diamond>[];
  const count = 1500;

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

enum _AreaColorMode(final String label) {
  solid('Solid fill'),
  density('Density ramp'),
  medianPrice('Median price'),
}

final class _HexAreaBin({required final double cx, required final double cy}) {
  final List<_Diamond> items = <_Diamond>[];

  int get count => items.length;
}

List<_HexAreaBin> _binDiamonds({
  required ScaleLog<double> xScale,
  required ScaleLog<double> yScale,
  required double radius,
}) {
  final dx = radius * math.sqrt(3);
  final dy = radius * 1.5;
  final bins = <int, _HexAreaBin>{};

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
    (bins[key] ??= _HexAreaBin(cx: cx1, cy: cy1)).items.add(d);
  }
  return bins.values.toList(growable: false);
}

Path _hexagonPath(double cx, double cy, double r) {
  final path = Path();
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

/// Static miniature thumbnail for the Hexbin (area) gallery card.
class const HexbinAreaThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [HexbinAreaThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _HexbinAreaThumbnailPainter(colorScheme: scheme),
    );
  }
}

class _HexbinAreaThumbnailPainter({required final ColorScheme colorScheme})
    extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const pad = 8.0;
    final w = math.max<double>(16, size.width - pad * 2);
    final h = math.max<double>(16, size.height - pad * 2);

    final x = scaleLog(domain: [0.2, 3.6], range: [pad, pad + w]);
    final y = scaleLog(domain: [300, 20000], range: [pad + h, pad]);
    final cellRadius = math.max<double>(5, math.min(w, h) / 14);
    final bins = _binDiamonds(xScale: x, yScale: y, radius: cellRadius);
    final maxCount = d3a.maxBy(bins, (b) => b.count) ?? 1;
    final rScale = scaleSqrt(domain: [0, maxCount], range: [1.1, cellRadius]);

    final dark = colorScheme.brightness == Brightness.dark;
    final fillPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = dark ? const Color(0xFF93C5FD) : const Color(0xFF1E293B);

    for (final bin in bins) {
      final r = rScale(bin.count);
      canvas.drawPath(_hexagonPath(bin.cx, bin.cy, r), fillPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _HexbinAreaThumbnailPainter oldDelegate) =>
      colorScheme != oldDelegate.colorScheme;
}

/// Interactive Hexbin area visualization (`@d3/hexbin-area`).
class const HexbinAreaPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [HexbinAreaPage].
  this;

  @override
  State<HexbinAreaPage> createState() => _HexbinAreaPageState();
}

class _HexbinAreaPageState() extends State<HexbinAreaPage> {
  static const double _marginLeft = 64;
  static const double _marginRight = 24;
  static const double _marginTop = 26;
  static const double _marginBottom = 46;

  double _hexRadius = 14;
  _AreaColorMode _colorMode = _AreaColorMode.solid;
  final ValueNotifier<_HexAreaBin?> _hoveredBin = ValueNotifier<_HexAreaBin?>(
    null,
  );
  final AxisPaintCache _axisCache = AxisPaintCache();

  static final d3fmt.NumberFormat _priceFmt = d3fmt.format(r'$,.0f');
  static final d3fmt.NumberFormat _caratFmt = d3fmt.format('.2f');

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
                'Max hex radius: ${_hexRadius.round()} px',
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(fontFamily: 'monospace'),
              ),
              SizedBox(
                width: 150,
                child: Slider(
                  value: _hexRadius,
                  min: 8,
                  max: 26,
                  divisions: 18,
                  onChanged: (v) {
                    _hoveredBin.value = null;
                    setState(() => _hexRadius = v);
                  },
                ),
              ),
            ],
          ),
          SegmentedButton<_AreaColorMode>(
            segments: [
              for (final m in _AreaColorMode.values)
                ButtonSegment<_AreaColorMode>(value: m, label: Text(m.label)),
            ],
            selected: {_colorMode},
            onSelectionChanged: (v) => setState(() => _colorMode = v.first),
          ),
        ],
      ),
      readout: ValueListenableBuilder<_HexAreaBin?>(
        valueListenable: _hoveredBin,
        builder: (context, bin, _) {
          if (bin == null) {
            return Text(
              'Hexagon area encodes point count via scaleSqrt (radius ∝ √n). '
              'Hover any bin to inspect count and diamond summary.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            );
          }
          final meanCarat = d3a.meanBy(bin.items, (d) => d.carat) ?? 0;
          final medPrice = d3a.medianBy(bin.items, (d) => d.price) ?? 0;
          return Wrap(
            spacing: 14,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '${bin.count} diamonds',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'Mean carat: ${_caratFmt(meanCarat)} ct · '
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
            _HexAreaBin? hit;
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
                painter: _HexbinAreaPainter(
                  bins: bins,
                  xScale: xScale,
                  yScale: yScale,
                  cellRadius: _hexRadius,
                  colorMode: _colorMode,
                  hoveredBin: _hoveredBin,
                  colorScheme: scheme,
                  axisCache: _axisCache,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_scale_port (scaleLog, scaleSqrt, '
          'scaleSequential), flutter_d3_scale_chromatic_port '
          '(interpolateYlGnBu, interpolateViridis), flutter_d3_axis_port, '
          'and flutter_d3_array_port.',
    );
  }
}

class _HexbinAreaPainter({
  required final List<_HexAreaBin> bins,
  required final ScaleLog<double> xScale,
  required final ScaleLog<double> yScale,
  required final double cellRadius,
  required final _AreaColorMode colorMode,
  required final ValueNotifier<_HexAreaBin?> hoveredBin,
  required final ColorScheme colorScheme,
  required final AxisPaintCache axisCache,
}) extends CustomPainter {
  this : super(repaint: hoveredBin);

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
    final radiusScale = scaleSqrt(
      domain: [0, maxCount],
      range: [1.6, cellRadius * 0.96],
    );

    final dark = colorScheme.brightness == Brightness.dark;
    final solidColor = dark ? const Color(0xFF93C5FD) : const Color(0xFF1E293B);
    final densityColor = scaleSequential(
      interpolateYlGnBu.toUiColorInterpolator(),
      domain: [0, maxCount],
    )..clamp = true;
    final priceColor = scaleSequentialLog(
      interpolateViridis.toUiColorInterpolator(),
      domain: [350, 18000],
    )..clamp = true;

    canvas
      ..save()
      ..clipRect(Rect.fromLTWH(_marginLeft, _marginTop, plotW, plotH))
      ..translate(_marginLeft, _marginTop);

    final fillPaint = Paint()..style = PaintingStyle.fill;
    final hovered = hoveredBin.value;

    for (final bin in bins) {
      final r = radiusScale(bin.count);
      final path = _hexagonPath(bin.cx, bin.cy, r);
      fillPaint.color = switch (colorMode) {
        _AreaColorMode.solid => solidColor,
        _AreaColorMode.density => densityColor(bin.count),
        _AreaColorMode.medianPrice => priceColor(
          d3a.medianBy(bin.items, (d) => d.price) ?? 1000,
        ),
      };
      canvas.drawPath(path, fillPaint);
    }

    if (hovered != null) {
      final cellPath = _hexagonPath(hovered.cx, hovered.cy, cellRadius);
      final scaledPath = _hexagonPath(
        hovered.cx,
        hovered.cy,
        radiusScale(hovered.count),
      );
      canvas
        ..drawPath(
          cellPath,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2
            ..color = colorScheme.primary.withValues(alpha: 0.65),
        )
        ..drawPath(
          scaledPath,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.0
            ..color = colorScheme.primary,
        );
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

    // Area-size legend in bottom-right corner.
    _paintSizeLegend(canvas, plotW, plotH, maxCount, radiusScale, solidColor);
  }

  void _paintSizeLegend(
    Canvas canvas,
    double plotW,
    double plotH,
    int maxCount,
    ScalePow<double> radiusScale,
    Color sampleColor,
  ) {
    final samples = <int>[
      math.max(1, (maxCount * 0.1).round()),
      math.max(2, (maxCount * 0.45).round()),
      maxCount,
    ];
    const boxW = 152.0;
    const boxH = 56.0;
    final lx = _marginLeft + plotW - boxW - 14;
    final ly = _marginTop + plotH - boxH - 12;

    final bg = RRect.fromRectAndRadius(
      Rect.fromLTWH(lx, ly, boxW, boxH),
      const Radius.circular(8),
    );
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
          text: 'Area = count (scaleSqrt)',
          style: TextStyle(
            color: colorScheme.onSurface,
            fontSize: 9.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
      )
      ..layout()
      ..paint(canvas, Offset(lx + 10, ly + 6));

    final fillPaint = Paint()..color = sampleColor.withValues(alpha: 0.82);
    final lblStyle = TextStyle(
      color: colorScheme.onSurfaceVariant,
      fontSize: 9.5,
      fontFamily: 'monospace',
    );
    var cx = lx + 22;
    final cy = ly + 36;
    for (final s in samples) {
      final r = math.min<double>(11, radiusScale(s));
      canvas.drawPath(_hexagonPath(cx, cy, r), fillPaint);
      final tp = TextPainter(
        text: TextSpan(text: '$s', style: lblStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(cx + r + 4, cy - tp.height / 2));
      cx += r * 2 + tp.width + 14;
    }
  }

  @override
  bool shouldRepaint(covariant _HexbinAreaPainter oldDelegate) =>
      bins != oldDelegate.bins ||
      cellRadius != oldDelegate.cellRadius ||
      colorMode != oldDelegate.colorMode ||
      colorScheme != oldDelegate.colorScheme;
}
