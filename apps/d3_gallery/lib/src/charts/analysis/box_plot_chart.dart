// Original code, not ported from D3: Box plot chart (@d3/box-plot/2).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_array_port/flutter_d3_array_port.dart' as d3arr;
import 'package:flutter_d3_axis_port/flutter_d3_axis_port.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_random_port/flutter_d3_random_port.dart' as d3rand;
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:material_ui/material_ui.dart' hide Axis;

final class const _Diamond(final double carat, final double price);

final class const _BoxBin({
  required final double x0,
  required final double x1,
  required final int count,
  required final double q1,
  required final double median,
  required final double q3,
  required final double r0,
  required final double r1,
  required final List<_Diamond> outliers,
});

/// Deterministic synthetic diamond dataset (n = 1,400) modeled on the
/// canonical ggplot2 / Observable `@d3/box-plot/2` diamonds price-vs-carat
/// distribution with realistic spread and outliers.
final List<_Diamond> _diamonds = () {
  final lcg = d3rand.randomLcg(0.271828);
  final normal = d3rand.randomNormal.source(lcg)();
  final out = <_Diamond>[];
  for (var i = 0; i < 1400; i++) {
    // Skewed carat weights concentrated between 0.3 and 2.5 carats.
    final u = lcg();
    final carat = (0.22 + 2.38 * math.pow(u, 1.45)).clamp(0.2, 2.6);
    final basePrice = 3400.0 * math.pow(carat, 1.62) + 280.0;
    final logSpread = normal() * 0.24;
    var price = basePrice * math.exp(logSpread);
    // Inject realistic clarity/cut outliers in ~4% of stones.
    final rOut = lcg();
    if (rOut < 0.028) {
      price *= 1.55 + lcg() * 0.55;
    } else if (rOut > 0.985) {
      price *= 0.48 + lcg() * 0.14;
    }
    out.add(_Diamond(carat, price.clamp(320.0, 19500.0)));
  }
  return out;
}();

/// Bins diamonds by carat and computes Tukey box-and-whisker quartiles via
/// `d3-array` [d3arr.binBy] and [d3arr.quantile].
List<_BoxBin> _computeBoxBins(int thresholdCount) {
  final binner = d3arr.binBy<_Diamond>((d) => d.carat)
    ..thresholdsCountConst(thresholdCount);
  final bins = binner(_diamonds);
  final result = <_BoxBin>[];
  for (final bin in bins) {
    if (bin.isEmpty) continue;
    final prices = [for (final d in bin) d.price];
    final minVal = d3arr.min<double>(prices)!;
    final maxVal = d3arr.max<double>(prices)!;
    final q1 = d3arr.quantile(prices, 0.25)!;
    final q2 = d3arr.quantile(prices, 0.50)!;
    final q3 = d3arr.quantile(prices, 0.75)!;
    final iqr = q3 - q1;
    final r0 = math.max<double>(minVal, q1 - iqr * 1.5);
    final r1 = math.min<double>(maxVal, q3 + iqr * 1.5);
    final outliers = [
      for (final d in bin)
        if (d.price < r0 || d.price > r1) d,
    ];
    result.add(
      _BoxBin(
        x0: bin.x0,
        x1: bin.x1,
        count: bin.length,
        q1: q1,
        median: q2,
        q3: q3,
        r0: r0,
        r1: r1,
        outliers: outliers,
      ),
    );
  }
  return result;
}

/// Live miniature thumbnail for the Box plot gallery card.
class const BoxPlotThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [BoxPlotThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _BoxPlotThumbPainter(
        boxColor: scheme.brightness == Brightness.dark
            ? const Color(0xFF475569)
            : const Color(0xFFCBD5E1),
        inkColor: scheme.onSurface.withValues(alpha: 0.8),
        axisColor: scheme.outlineVariant,
      ),
    );
  }
}

class _BoxPlotThumbPainter({
  required final Color boxColor,
  required final Color inkColor,
  required final Color axisColor,
}) extends CustomPainter {
  static final List<_BoxBin> _bins = _computeBoxBins(9);

  @override
  void paint(Canvas canvas, Size size) {
    const pad = 10.0;
    final w = math.max<double>(1, size.width - pad * 2);
    final h = math.max<double>(1, size.height - pad * 2);

    final x = scaleLinear(
      domain: [_bins.first.x0, _bins.last.x1],
      range: [pad, pad + w],
    );
    var maxY = 0.0;
    for (final b in _bins) {
      if (b.r1 > maxY) maxY = b.r1;
      for (final o in b.outliers) {
        if (o.price > maxY) maxY = o.price;
      }
    }
    final y = scaleLinear(domain: [0, maxY * 1.05], range: [pad + h, pad]);

    final whiskerPaint = Paint()
      ..color = inkColor.withValues(alpha: 0.75)
      ..strokeWidth = 1.1;
    final boxPaint = Paint()..color = boxColor;
    final medianPaint = Paint()
      ..color = inkColor
      ..strokeWidth = 1.8;
    final dotPaint = Paint()..color = inkColor.withValues(alpha: 0.35);

    for (final b in _bins) {
      final xLeft = x(b.x0) + 1.5;
      final xRight = x(b.x1) - 1.5;
      final cx = (xLeft + xRight) / 2;
      canvas
        ..drawLine(Offset(cx, y(b.r0)), Offset(cx, y(b.r1)), whiskerPaint)
        ..drawRect(Rect.fromLTRB(xLeft, y(b.q3), xRight, y(b.q1)), boxPaint)
        ..drawLine(
          Offset(xLeft, y(b.median)),
          Offset(xRight, y(b.median)),
          medianPaint,
        );
      for (var i = 0; i < b.outliers.length && i < 6; i++) {
        canvas.drawCircle(Offset(cx, y(b.outliers[i].price)), 1.5, dotPaint);
      }
    }
    canvas.drawLine(
      Offset(pad, pad + h),
      Offset(pad + w, pad + h),
      Paint()
        ..color = axisColor
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(covariant _BoxPlotThumbPainter oldDelegate) =>
      boxColor != oldDelegate.boxColor ||
      inkColor != oldDelegate.inkColor ||
      axisColor != oldDelegate.axisColor;
}

/// Interactive Box plot visualization (`@d3/box-plot/2`).
class const BoxPlotPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [BoxPlotPage].
  this;

  @override
  State<BoxPlotPage> createState() => _BoxPlotPageState();
}

class _BoxPlotPageState() extends State<BoxPlotPage> {
  int _binCount = 14;
  bool _showOutliers = true;
  late List<_BoxBin> _bins = _computeBoxBins(_binCount);
  final ValueNotifier<int?> _hoveredBin = ValueNotifier<int?>(null);
  final AxisPaintCache _axisCache = AxisPaintCache();
  final d3fmt.NumberFormat _priceFmt = d3fmt.format(r'$,.0f');
  final d3fmt.NumberFormat _caratFmt = d3fmt.format('.2f');

  @override
  void dispose() {
    _hoveredBin.dispose();
    super.dispose();
  }

  void _setBinCount(int count) {
    if (count == _binCount) return;
    setState(() {
      _binCount = count;
      _bins = _computeBoxBins(_binCount);
      _hoveredBin.value = null;
    });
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
                'Target bins',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(
                width: 150,
                child: Slider(
                  value: _binCount.toDouble(),
                  min: 6,
                  max: 24,
                  divisions: 18,
                  onChanged: (v) => _setBinCount(v.round()),
                ),
              ),
              Text(
                '${_bins.length} bins',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          FilterChip(
            label: const Text('Outliers (1.5×IQR)'),
            selected: _showOutliers,
            onSelected: (v) => setState(() => _showOutliers = v),
          ),
        ],
      ),
      readout: ValueListenableBuilder<int?>(
        valueListenable: _hoveredBin,
        builder: (context, idx, _) {
          if (idx == null || idx >= _bins.length) {
            return Text(
              'Hover any carat bin to inspect median, IQR (Q1–Q3), 1.5×IQR '
              'whiskers, and outlier count across ${_diamonds.length} '
              'diamonds.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            );
          }
          final b = _bins[idx];
          return Wrap(
            spacing: 14,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '${_caratFmt(b.x0)}–${_caratFmt(b.x1)} ct (n=${b.count})',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'Median ${_priceFmt(b.median)}',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'IQR ${_priceFmt(b.q1)}–${_priceFmt(b.q3)}',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.onSurfaceVariant,
                ),
              ),
              Text(
                'Whiskers ${_priceFmt(b.r0)}–${_priceFmt(b.r1)} · '
                '${b.outliers.length} outliers',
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
            const marginLeft = 64.0;
            const marginRight = 24.0;
            final plotW = math.max<double>(
              1,
              size.width - marginLeft - marginRight,
            );
            if (_bins.isEmpty ||
                local.dx < marginLeft ||
                local.dx > marginLeft + plotW) {
              _hoveredBin.value = null;
              return;
            }
            final x = scaleLinear(
              domain: [_bins.first.x0, _bins.last.x1],
              range: [marginLeft, marginLeft + plotW],
            );
            final carat = x.invert(local.dx);
            int? match;
            for (var i = 0; i < _bins.length; i++) {
              final b = _bins[i];
              if (carat >= b.x0 && (carat < b.x1 || i == _bins.length - 1)) {
                match = i;
                break;
              }
            }
            _hoveredBin.value = match;
          }

          return MouseRegion(
            onHover: (e) => updateHover(e.localPosition),
            onExit: (_) => _hoveredBin.value = null,
            child: GestureDetector(
              onTapDown: (d) => updateHover(d.localPosition),
              child: CustomPaint(
                size: size,
                painter: _BoxPlotPainter(
                  bins: _bins,
                  showOutliers: _showOutliers,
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
          'Built with flutter_d3_array_port (binBy & quantile for Q1, median, '
          'Q3, and 1.5×IQR fences), flutter_d3_scale_port (scaleLinear), '
          'flutter_d3_axis_port, and flutter_d3_format_port.',
    );
  }
}

class _BoxPlotPainter({
  required final List<_BoxBin> bins,
  required final bool showOutliers,
  required final ValueNotifier<int?> hoveredBin,
  required final ColorScheme colorScheme,
  required final AxisPaintCache axisCache,
}) extends CustomPainter {
  this : super(repaint: hoveredBin);

  static final d3fmt.NumberFormat _yFmt = d3fmt.format(r'$,.0f');

  @override
  void paint(Canvas canvas, Size size) {
    if (bins.isEmpty) return;
    const marginLeft = 64.0;
    const marginRight = 24.0;
    const marginTop = 28.0;
    const marginBottom = 42.0;

    final plotW = math.max<double>(40, size.width - marginLeft - marginRight);
    final plotH = math.max<double>(40, size.height - marginTop - marginBottom);

    final x = scaleLinear(
      domain: [bins.first.x0, bins.last.x1],
      range: [0, plotW],
    );
    var maxPrice = 0.0;
    for (final b in bins) {
      if (b.r1 > maxPrice) maxPrice = b.r1;
      if (showOutliers) {
        for (final o in b.outliers) {
          if (o.price > maxPrice) maxPrice = o.price;
        }
      }
    }
    final y = scaleLinear(domain: [0, maxPrice * 1.04], range: [plotH, 0])
      ..nice();

    final domainColor = colorScheme.onSurface.withValues(alpha: 0.65);
    final gridColor = colorScheme.outlineVariant.withValues(alpha: 0.5);
    final labelStyle = TextStyle(
      color: colorScheme.onSurface.withValues(alpha: 0.8),
      fontSize: 11,
      fontFamily: 'sans-serif',
    );

    final leftAxis = Axis.linear(AxisOrientation.left, y)
      ..ticksCount(6)
      ..tickSizeOuter = 0
      ..tickFormat = _yFmt.call;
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
          text: '↑ Price (USD)',
          style: labelStyle.copyWith(fontWeight: FontWeight.w600),
        ),
        textDirection: TextDirection.ltr,
      )
      ..layout()
      ..paint(canvas, const Offset(marginLeft, 6));

    final xTitle = TextPainter(
      text: TextSpan(
        text: 'Carat weight →',
        style: labelStyle.copyWith(fontWeight: FontWeight.w600),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    xTitle.paint(
      canvas,
      Offset(marginLeft + plotW - xTitle.width, size.height - 16),
    );

    final isDark = colorScheme.brightness == Brightness.dark;
    final defaultFill = isDark
        ? const Color(0xFF334155)
        : const Color(0xFFD9E2EC);
    final highlightFill = colorScheme.primary.withValues(alpha: 0.28);
    final ink = colorScheme.onSurface;
    final hovered = hoveredBin.value;

    canvas
      ..save()
      ..translate(marginLeft, marginTop);

    for (var i = 0; i < bins.length; i++) {
      final b = bins[i];
      final rawLeft = x(b.x0);
      final rawRight = x(b.x1);
      final span = rawRight - rawLeft;
      final inset = math.min<double>(6, span * 0.16);
      final left = rawLeft + inset;
      final right = math.max<double>(left + 2, rawRight - inset);
      final cx = (left + right) / 2;
      final isHovered = hovered == i;

      if (isHovered) {
        canvas.drawRect(
          Rect.fromLTRB(rawLeft, 0, rawRight, plotH),
          Paint()..color = colorScheme.primary.withValues(alpha: 0.06),
        );
      }

      final whiskerColor = isHovered
          ? colorScheme.primary
          : ink.withValues(alpha: 0.72);
      final whiskerPaint = Paint()
        ..color = whiskerColor
        ..strokeWidth = isHovered ? 1.8 : 1.2;

      final yR0 = y(b.r0);
      final yR1 = y(b.r1);
      final yQ1 = y(b.q1);
      final yQ3 = y(b.q3);
      final yMed = y(b.median);
      final capHalf = math.min<double>(6, (right - left) * 0.26);

      // Whisker stem & caps.
      canvas
        ..drawLine(Offset(cx, yR0), Offset(cx, yR1), whiskerPaint)
        ..drawLine(
          Offset(cx - capHalf, yR0),
          Offset(cx + capHalf, yR0),
          whiskerPaint,
        )
        ..drawLine(
          Offset(cx - capHalf, yR1),
          Offset(cx + capHalf, yR1),
          whiskerPaint,
        );

      // IQR box.
      final boxRect = Rect.fromLTRB(left, yQ3, right, yQ1);
      canvas
        ..drawRect(
          boxRect,
          Paint()..color = isHovered ? highlightFill : defaultFill,
        )
        ..drawRect(
          boxRect,
          Paint()
            ..color = isHovered
                ? colorScheme.primary
                : ink.withValues(alpha: 0.45)
            ..style = PaintingStyle.stroke
            ..strokeWidth = isHovered ? 1.5 : 1.0,
        )
        // Median bar.
        ..drawLine(
          Offset(left, yMed),
          Offset(right, yMed),
          Paint()
            ..color = isHovered ? colorScheme.primary : ink
            ..strokeWidth = 2.4,
        );

      // Jittered outliers.
      if (showOutliers && b.outliers.isNotEmpty) {
        final dotPaint = Paint()
          ..color = (isHovered ? colorScheme.primary : ink).withValues(
            alpha: isHovered ? 0.65 : 0.28,
          );
        final jitterSpan = (right - left) * 0.35;
        for (var j = 0; j < b.outliers.length; j++) {
          final o = b.outliers[j];
          // Deterministic horizontal jitter seeded from carat/price.
          final jitter =
              ((math.sin(o.carat * 97.3 + o.price * 0.13) + 1) * 0.5 - 0.5) *
              2 *
              jitterSpan;
          canvas.drawCircle(Offset(cx + jitter, y(o.price)), 2.5, dotPaint);
        }
      }
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _BoxPlotPainter oldDelegate) =>
      bins != oldDelegate.bins ||
      showOutliers != oldDelegate.showOutliers ||
      colorScheme != oldDelegate.colorScheme;
}
