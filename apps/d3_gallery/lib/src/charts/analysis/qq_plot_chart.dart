// Original code, not ported from D3: Quantile–quantile plot (@d3/q-q-plot).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_array_port/flutter_d3_array_port.dart' as d3a;
import 'package:flutter_d3_axis_port/flutter_d3_axis_port.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_random_port/flutter_d3_random_port.dart';
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:material_ui/material_ui.dart' hide Axis;

enum _BatchPair(
  final String label,
  final String xLabel,
  final String yLabel,
  final String note,
) {
  batch1vs2(
    'Batch 1 vs 2',
    'Batch 1 strength (MPa)',
    'Batch 2 strength (MPa)',
    'Similar shape with a +4 MPa additive shift above the 45° line.',
  ),
  batch1vs3(
    'Batch 1 vs 3',
    'Batch 1 strength (MPa)',
    'Batch 3 strength (MPa)',
    'Upper tail curves upward — Batch 3 is right-skewed relative to Batch 1.',
  ),
  batch2vs4(
    'Batch 2 vs 4',
    'Batch 2 strength (MPa)',
    'Batch 4 strength (MPa)',
    'Steeper slope than 45° — Batch 4 has ~1.5× wider dispersion.',
  ),
  controlVsTreat(
    'Control vs Treated',
    'Control response (ms)',
    'Treated response (ms)',
    'Both location shift and heavier tails diverge from the diagonal.',
  ),
}

final class const _BatchData(final List<double> xs, final List<double> ys);

final Map<_BatchPair, _BatchData> _batchDatasets = _buildBatchDatasets();

Map<_BatchPair, _BatchData> _buildBatchDatasets() {
  final rng = randomLcg(202405);
  final norm = randomNormal.source(rng);
  final logNorm = randomLogNormal.source(rng);

  final g1 = norm(100, 12);
  final g2 = norm(104.2, 11.8);
  final g3 = logNorm(0, 0.36);
  final g4 = norm(102, 18.2);
  final gCtrl = norm(240, 22);
  final gTreat = norm(258, 28);

  final b1 = List<double>.generate(120, (_) => g1());
  final b2 = List<double>.generate(120, (_) => g2());
  final b3 = List<double>.generate(120, (_) => 74 + 24 * g3());
  final b4 = List<double>.generate(120, (_) => g4());
  final ctrl = List<double>.generate(140, (_) => gCtrl());
  final treat = List<double>.generate(140, (i) {
    final v = gTreat();
    return i % 11 == 0 ? v + 32 : v;
  });

  return <_BatchPair, _BatchData>{
    _BatchPair.batch1vs2: _BatchData(
      List<double>.unmodifiable(b1),
      List<double>.unmodifiable(b2),
    ),
    _BatchPair.batch1vs3: _BatchData(
      List<double>.unmodifiable(b1),
      List<double>.unmodifiable(b3),
    ),
    _BatchPair.batch2vs4: _BatchData(
      List<double>.unmodifiable(b2),
      List<double>.unmodifiable(b4),
    ),
    _BatchPair.controlVsTreat: _BatchData(
      List<double>.unmodifiable(ctrl),
      List<double>.unmodifiable(treat),
    ),
  };
}

final class const _QuantilePoint(
  final double p,
  final double qx,
  final double qy,
);

List<_QuantilePoint> _computeQuantilePoints(
  List<double> xs,
  List<double> ys,
  int count,
) {
  final points = <_QuantilePoint>[];
  for (var i = 0; i < count; i++) {
    final p = (i + 0.5) / count;
    final qx = d3a.quantile(xs, p);
    final qy = d3a.quantile(ys, p);
    if (qx != null && qy != null) {
      points.add(_QuantilePoint(p, qx, qy));
    }
  }
  return points;
}

(double, double) _sharedDomain(List<_QuantilePoint> points) {
  var minV = double.infinity;
  var maxV = double.negativeInfinity;
  for (final pt in points) {
    if (pt.qx < minV) minV = pt.qx;
    if (pt.qy < minV) minV = pt.qy;
    if (pt.qx > maxV) maxV = pt.qx;
    if (pt.qy > maxV) maxV = pt.qy;
  }
  final span = math.max<double>(1, maxV - minV);
  return (minV - span * 0.04, maxV + span * 0.04);
}

/// Static miniature thumbnail for the Q–Q plot gallery card.
class const QqPlotThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [QqPlotThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(painter: _QqThumbnailPainter(colorScheme: scheme));
  }
}

class _QqThumbnailPainter({required final ColorScheme colorScheme})
    extends CustomPainter {
  static final List<_QuantilePoint> _points = () {
    final data = _batchDatasets[_BatchPair.batch1vs3]!;
    return _computeQuantilePoints(data.xs, data.ys, 28);
  }();
  static final (double, double) _domain = _sharedDomain(_points);

  @override
  void paint(Canvas canvas, Size size) {
    const pad = 10.0;
    final w = math.max<double>(16, size.width - pad * 2);
    final h = math.max<double>(16, size.height - pad * 2);
    final side = math.min(w, h);
    final ox = (size.width - side) / 2;
    final oy = (size.height - side) / 2;

    final pts = _points;
    final (d0, d1) = _domain;

    final x = scaleLinear(domain: [d0, d1], range: [ox, ox + side]);
    final y = scaleLinear(domain: [d0, d1], range: [oy + side, oy]);

    final axisPaint = Paint()
      ..color = colorScheme.outlineVariant
      ..strokeWidth = 1;
    canvas
      ..drawLine(Offset(ox, oy), Offset(ox, oy + side), axisPaint)
      ..drawLine(Offset(ox, oy + side), Offset(ox + side, oy + side), axisPaint)
      ..drawLine(
        Offset(x(d0), y(d0)),
        Offset(x(d1), y(d1)),
        Paint()
          ..color = colorScheme.onSurfaceVariant.withValues(alpha: 0.45)
          ..strokeWidth = 1.2,
      );

    final dark = colorScheme.brightness == Brightness.dark;
    final dotColor = dark ? const Color(0xFF60A5FA) : const Color(0xFF2563EB);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = dotColor;
    final fill = Paint()..color = dotColor.withValues(alpha: 0.25);

    for (final pt in pts) {
      final c = Offset(x(pt.qx), y(pt.qy));
      canvas
        ..drawCircle(c, 2.5, fill)
        ..drawCircle(c, 2.5, stroke);
    }
  }

  @override
  bool shouldRepaint(covariant _QqThumbnailPainter oldDelegate) =>
      colorScheme != oldDelegate.colorScheme;
}

/// Interactive Quantile–Quantile plot (`@d3/q-q-plot`).
class const QqPlotPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [QqPlotPage].
  this;

  @override
  State<QqPlotPage> createState() => _QqPlotPageState();
}

class _QqPlotPageState() extends State<QqPlotPage> {
  static const double _marginLeft = 60;
  static const double _marginRight = 28;
  static const double _marginTop = 26;
  static const double _marginBottom = 46;

  _BatchPair _pair = _BatchPair.batch1vs2;
  int _quantileCount = 45;
  bool _showQuartileLine = true;
  late List<_QuantilePoint> _points = _computePoints();
  final ValueNotifier<int?> _hoveredIndex = ValueNotifier<int?>(null);
  final AxisPaintCache _axisCache = AxisPaintCache();

  static final d3fmt.NumberFormat _valFmt = d3fmt.format('.1f');
  static final d3fmt.NumberFormat _diffFmt = d3fmt.format('+.1f');
  static final d3fmt.NumberFormat _pctFmt = d3fmt.format('.1%');

  @override
  void dispose() {
    _hoveredIndex.dispose();
    super.dispose();
  }

  List<_QuantilePoint> _computePoints() {
    final data = _batchDatasets[_pair]!;
    return _computeQuantilePoints(data.xs, data.ys, _quantileCount);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final data = _batchDatasets[_pair]!;
    final points = _points;

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 480,
      controls: Wrap(
        spacing: 12,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final p in _BatchPair.values)
            ChoiceChip(
              label: Text(p.label),
              selected: _pair == p,
              onSelected: (_) {
                _hoveredIndex.value = null;
                setState(() {
                  _pair = p;
                  _points = _computePoints();
                });
              },
            ),
          FilterChip(
            label: const Text('Q1–Q3 line'),
            selected: _showQuartileLine,
            onSelected: (v) => setState(() => _showQuartileLine = v),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Quantiles: $_quantileCount',
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(fontFamily: 'monospace'),
              ),
              SizedBox(
                width: 110,
                child: Slider(
                  value: _quantileCount.toDouble(),
                  min: 15,
                  max: 90,
                  divisions: 15,
                  onChanged: (v) {
                    _hoveredIndex.value = null;
                    setState(() {
                      _quantileCount = v.round();
                      _points = _computePoints();
                    });
                  },
                ),
              ),
            ],
          ),
        ],
      ),
      readout: ValueListenableBuilder<int?>(
        valueListenable: _hoveredIndex,
        builder: (context, idx, _) {
          if (idx == null || idx >= points.length) {
            return Text(
              '${_pair.note} Hover any point to inspect paired quantiles.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            );
          }
          final pt = points[idx];
          final diff = pt.qy - pt.qx;
          return Wrap(
            spacing: 14,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'p = ${_pctFmt(pt.p)}',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'Qx = ${_valFmt(pt.qx)} · Qy = ${_valFmt(pt.qy)} · '
                'Δ(y − x) = ${_diffFmt(diff)}',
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
          final availW = math.max<double>(
            40,
            size.width - _marginLeft - _marginRight,
          );
          final availH = math.max<double>(
            40,
            size.height - _marginTop - _marginBottom,
          );
          final side = math.min(availW, availH);
          final plotLeft = _marginLeft + (availW - side) / 2;
          final plotTop = _marginTop + (availH - side) / 2;
          final (d0, d1) = _sharedDomain(points);
          final xScale = scaleLinear(domain: [d0, d1], range: [0, side])
            ..nice();
          final yScale = scaleLinear(domain: xScale.domain, range: [side, 0]);

          void findNearest(Offset local) {
            final px = local.dx - plotLeft;
            final py = local.dy - plotTop;
            if (px < -20 || px > side + 20 || py < -20 || py > side + 20) {
              _hoveredIndex.value = null;
              return;
            }
            int? best;
            var bestD2 = 38.0 * 38.0;
            for (var i = 0; i < points.length; i++) {
              final dx = xScale(points[i].qx) - px;
              final dy = yScale(points[i].qy) - py;
              final d2 = dx * dx + dy * dy;
              if (d2 < bestD2) {
                bestD2 = d2;
                best = i;
              }
            }
            _hoveredIndex.value = best;
          }

          return MouseRegion(
            onHover: (e) => findNearest(e.localPosition),
            onExit: (_) => _hoveredIndex.value = null,
            child: GestureDetector(
              onTapDown: (d) => findNearest(d.localPosition),
              child: CustomPaint(
                size: size,
                painter: _QqPlotPainter(
                  pair: _pair,
                  data: data,
                  points: points,
                  xScale: xScale,
                  yScale: yScale,
                  plotLeft: plotLeft,
                  plotTop: plotTop,
                  side: side,
                  showQuartileLine: _showQuartileLine,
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
          'Built with flutter_d3_array_port (quantile), flutter_d3_scale_port '
          '(scaleLinear), flutter_d3_axis_port (Axis.bottom, Axis.left, '
          'paintAxis), and flutter_d3_format_port.',
    );
  }
}

class _QqPlotPainter({
  required final _BatchPair pair,
  required final _BatchData data,
  required final List<_QuantilePoint> points,
  required final ScaleLinear<double> xScale,
  required final ScaleLinear<double> yScale,
  required final double plotLeft,
  required final double plotTop,
  required final double side,
  required final bool showQuartileLine,
  required final ValueNotifier<int?> hoveredIndex,
  required final ColorScheme colorScheme,
  required final AxisPaintCache axisCache,
}) extends CustomPainter {
  this : super(repaint: hoveredIndex);

  static final d3fmt.NumberFormat _tickFmt = d3fmt.format('.0f');

  @override
  void paint(Canvas canvas, Size size) {
    final domainColor = colorScheme.onSurface.withValues(alpha: 0.65);
    final gridColor = colorScheme.outlineVariant.withValues(alpha: 0.45);
    final labelStyle = TextStyle(
      color: colorScheme.onSurface.withValues(alpha: 0.8),
      fontSize: 11,
      fontFamily: 'sans-serif',
    );

    final bottomAxis = Axis.bottom(AxisScale.linear(xScale))
      ..ticksCount(6)
      ..tickSizeOuter = 0
      ..tickFormat = _tickFmt.call;

    final leftAxis = Axis.left(AxisScale.linear(yScale))
      ..ticksCount(6)
      ..tickSizeOuter = 0
      ..tickFormat = _tickFmt.call;

    paintAxis(
      canvas,
      leftAxis.layout(),
      origin: Offset(plotLeft, plotTop),
      cache: axisCache,
      style: AxisStyle(
        domainColor: domainColor,
        labelStyle: labelStyle,
        gridColor: gridColor,
        gridLength: side,
      ),
    );
    paintAxis(
      canvas,
      bottomAxis.layout(),
      origin: Offset(plotLeft, plotTop + side),
      cache: axisCache,
      style: AxisStyle(
        domainColor: domainColor,
        labelStyle: labelStyle,
        gridColor: gridColor,
        gridLength: side,
      ),
    );

    final dom = xScale.domain;
    final d0 = dom.first;
    final d1 = dom.last;

    canvas
      ..save()
      ..clipRect(Rect.fromLTWH(plotLeft, plotTop, side, side))
      ..translate(plotLeft, plotTop)
      // 45-degree identity reference line (y = x).
      ..drawLine(
        Offset(xScale(d0), yScale(d0)),
        Offset(xScale(d1), yScale(d1)),
        Paint()
          ..color = colorScheme.onSurface.withValues(alpha: 0.5)
          ..strokeWidth = 1.5,
      );

    // Optional Q1–Q3 quartile reference line.
    if (showQuartileLine) {
      final q1x = d3a.quantile(data.xs, 0.25);
      final q3x = d3a.quantile(data.xs, 0.75);
      final q1y = d3a.quantile(data.ys, 0.25);
      final q3y = d3a.quantile(data.ys, 0.75);
      if (q1x != null && q3x != null && q1y != null && q3y != null) {
        final slope = (q3y - q1y) / math.max<double>(1e-9, q3x - q1x);
        final intercept = q1y - slope * q1x;
        final y0 = slope * d0 + intercept;
        final y1 = slope * d1 + intercept;
        _drawDashedLine(
          canvas,
          Offset(xScale(d0), yScale(y0)),
          Offset(xScale(d1), yScale(y1)),
          Paint()
            ..color = colorScheme.tertiary.withValues(alpha: 0.75)
            ..strokeWidth = 1.4,
        );
      }
    }

    final hovered = hoveredIndex.value;
    final dark = colorScheme.brightness == Brightness.dark;
    final dotColor = dark ? const Color(0xFF60A5FA) : const Color(0xFF2563EB);

    // Highlighted point crosshairs & vertical gap to y = x diagonal.
    if (hovered != null && hovered < points.length) {
      final pt = points[hovered];
      final px = xScale(pt.qx);
      final py = yScale(pt.qy);
      final diagY = yScale(pt.qx);
      canvas
        ..drawLine(
          Offset(px, 0),
          Offset(px, side),
          Paint()
            ..color = colorScheme.primary.withValues(alpha: 0.3)
            ..strokeWidth = 1,
        )
        ..drawLine(
          Offset(0, py),
          Offset(side, py),
          Paint()
            ..color = colorScheme.primary.withValues(alpha: 0.3)
            ..strokeWidth = 1,
        )
        ..drawLine(
          Offset(px, diagY),
          Offset(px, py),
          Paint()
            ..color = colorScheme.error.withValues(alpha: 0.85)
            ..strokeWidth = 2.0,
        );
    }

    final fillPaint = Paint()..style = PaintingStyle.fill;
    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;

    for (var i = 0; i < points.length; i++) {
      final pt = points[i];
      final isHovered = hovered == i;
      final isQuartile =
          (pt.p - 0.25).abs() < 0.015 ||
          (pt.p - 0.5).abs() < 0.015 ||
          (pt.p - 0.75).abs() < 0.015;
      final center = Offset(xScale(pt.qx), yScale(pt.qy));
      final r = isHovered ? 6.2 : (isQuartile ? 4.4 : 3.4);

      fillPaint.color = isHovered
          ? colorScheme.primary.withValues(alpha: 0.35)
          : dotColor.withValues(alpha: isQuartile ? 0.45 : 0.2);
      strokePaint.color = isHovered
          ? colorScheme.primary
          : dotColor.withValues(alpha: hovered != null ? 0.45 : 0.9);

      canvas
        ..drawCircle(center, r, fillPaint)
        ..drawCircle(center, r, strokePaint);
    }

    canvas.restore();

    // Label 45° line near upper right inside plot.
    final diagLabel = TextPainter(
      text: TextSpan(
        text: 'y = x',
        style: TextStyle(
          color: colorScheme.onSurfaceVariant,
          fontSize: 10.5,
          fontStyle: FontStyle.italic,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    diagLabel.paint(
      canvas,
      Offset(plotLeft + side - diagLabel.width - 10, plotTop + 8),
    );

    // Axis titles.
    final titleStyle = TextStyle(
      color: colorScheme.onSurface,
      fontSize: 11.5,
      fontWeight: FontWeight.w700,
    );
    TextPainter(
        text: TextSpan(text: '↑ ${pair.yLabel}', style: titleStyle),
        textDirection: TextDirection.ltr,
      )
      ..layout()
      ..paint(canvas, Offset(plotLeft - 24, 6));

    final xTitle = TextPainter(
      text: TextSpan(text: '${pair.xLabel} →', style: titleStyle),
      textDirection: TextDirection.ltr,
    )..layout();
    xTitle.paint(
      canvas,
      Offset(plotLeft + side - xTitle.width, plotTop + side + 26),
    );
  }

  void _drawDashedLine(Canvas canvas, Offset a, Offset b, Paint paint) {
    final dx = b.dx - a.dx;
    final dy = b.dy - a.dy;
    final len = math.sqrt(dx * dx + dy * dy);
    if (len < 1) return;
    const dash = 6.0;
    const gap = 4.0;
    final ux = dx / len;
    final uy = dy / len;
    var dist = 0.0;
    while (dist < len) {
      final end = math.min(dist + dash, len);
      canvas.drawLine(
        Offset(a.dx + ux * dist, a.dy + uy * dist),
        Offset(a.dx + ux * end, a.dy + uy * end),
        paint,
      );
      dist += dash + gap;
    }
  }

  @override
  bool shouldRepaint(covariant _QqPlotPainter oldDelegate) =>
      pair != oldDelegate.pair ||
      points != oldDelegate.points ||
      showQuartileLine != oldDelegate.showQuartileLine ||
      colorScheme != oldDelegate.colorScheme;
}
