// Original code, not ported from D3: Normal quantile plot (@d3/normal-quantile-plot).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_array_port/flutter_d3_array_port.dart' as d3a;
import 'package:flutter_d3_axis_port/flutter_d3_axis_port.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_random_port/flutter_d3_random_port.dart';
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:material_ui/material_ui.dart' hide Axis;

/// Peter Acklam's rational approximation for the inverse standard normal CDF
/// Φ⁻¹(p), accurate to better than 1.15 × 10⁻⁹ over (0, 1).
double _inverseNormalCdf(double p) {
  final clamped = p.clamp(1e-12, 1.0 - 1e-12);
  const a1 = -3.969683028665376e+01;
  const a2 = 2.209460984245205e+02;
  const a3 = -2.759285104469687e+02;
  const a4 = 1.383577518672690e+02;
  const a5 = -3.066479806614716e+01;
  const a6 = 2.506628277459239e+00;

  const b1 = -5.447609879822406e+01;
  const b2 = 1.615858368580409e+02;
  const b3 = -1.556989798598866e+02;
  const b4 = 6.680131188771972e+01;
  const b5 = -1.328068155288572e+01;

  const c1 = -7.784894002430293e-03;
  const c2 = -3.223964580411365e-01;
  const c3 = -2.400758277161838e+00;
  const c4 = -2.549732539343734e+00;
  const c5 = 4.374664141464968e+00;
  const c6 = 2.938163982698783e+00;

  const d1 = 7.784695709041462e-03;
  const d2 = 3.224671290700398e-01;
  const d3 = 2.445134137142996e+00;
  const d4 = 3.754408661907416e+00;

  const pLow = 0.02425;
  const pHigh = 1.0 - pLow;

  if (clamped < pLow) {
    final q = math.sqrt(-2.0 * math.log(clamped));
    return (((((c1 * q + c2) * q + c3) * q + c4) * q + c5) * q + c6) /
        ((((d1 * q + d2) * q + d3) * q + d4) * q + 1.0);
  }
  if (clamped <= pHigh) {
    final q = clamped - 0.5;
    final r = q * q;
    return (((((a1 * r + a2) * r + a3) * r + a4) * r + a5) * r + a6) *
        q /
        (((((b1 * r + b2) * r + b3) * r + b4) * r + b5) * r + 1.0);
  }
  final q = math.sqrt(-2.0 * math.log(1.0 - clamped));
  return -(((((c1 * q + c2) * q + c3) * q + c4) * q + c5) * q + c6) /
      ((((d1 * q + d2) * q + d3) * q + d4) * q + 1.0);
}

enum _SampleKind(final String label, final String description) {
  normal('Normal', 'Gaussian sample — points adhere closely to the OLS line.'),
  skewed('Right-skewed', 'Log-normal sample — upward U-curve in both tails.'),
  heavyTailed(
    'Heavy-tailed',
    'Mixture with extreme tails — classic S-shaped departure.',
  ),
  bimodal('Bimodal', 'Two-cluster mixture — flat plateau near the center.'),
}

final class const _NormalPoint(
  final int rank,
  final double p,
  final double z,
  final double value,
);

final class const _NormalSample(
  final List<_NormalPoint> points,
  final double slope,
  final double intercept,
  final double rSquared,
  final double sampleMean,
  final double sampleStd,
);

final Map<_SampleKind, _NormalSample> _samples = _buildSamples();

Map<_SampleKind, _NormalSample> _buildSamples() {
  const n = 90;
  final rng = randomLcg(314159);
  final norm = randomNormal.source(rng);
  final logNorm = randomLogNormal.source(rng);

  final gNorm = norm(50, 10);
  final gSkew = logNorm(0, 0.52);
  final gCore = norm(50, 7.5);
  final gTail = norm(50, 26);
  final gLow = norm(36, 5.2);
  final gHigh = norm(64, 5.5);

  final rawNormal = List<double>.generate(n, (_) => gNorm());
  final rawSkewed = List<double>.generate(n, (_) => 28 + 18 * gSkew());
  final rawHeavy = List<double>.generate(
    n,
    (i) => i % 5 == 0 ? gTail() : gCore(),
  );
  final rawBimodal = List<double>.generate(
    n,
    (i) => i.isEven ? gLow() : gHigh(),
  );

  return <_SampleKind, _NormalSample>{
    _SampleKind.normal: _analyzeSample(rawNormal),
    _SampleKind.skewed: _analyzeSample(rawSkewed),
    _SampleKind.heavyTailed: _analyzeSample(rawHeavy),
    _SampleKind.bimodal: _analyzeSample(rawBimodal),
  };
}

_NormalSample _analyzeSample(List<double> values) {
  final sorted = List<double>.of(values)..sort();
  final n = sorted.length;
  final pts = <_NormalPoint>[];
  var sumZ = 0.0;
  var sumY = 0.0;
  for (var i = 0; i < n; i++) {
    final p = (i + 0.5) / n;
    final z = _inverseNormalCdf(p);
    final y = sorted[i];
    pts.add(_NormalPoint(i + 1, p, z, y));
    sumZ += z;
    sumY += y;
  }
  final meanZ = sumZ / n;
  final meanY = sumY / n;

  var sZZ = 0.0;
  var sZY = 0.0;
  var sYY = 0.0;
  for (final pt in pts) {
    final dz = pt.z - meanZ;
    final dy = pt.value - meanY;
    sZZ += dz * dz;
    sZY += dz * dy;
    sYY += dy * dy;
  }
  final slope = sZZ > 0 ? sZY / sZZ : 1.0;
  final intercept = meanY - slope * meanZ;
  final r2 = (sZZ > 0 && sYY > 0) ? (sZY * sZY) / (sZZ * sYY) : 1.0;
  final std = d3a.deviation(sorted) ?? slope;

  return _NormalSample(
    List<_NormalPoint>.unmodifiable(pts),
    slope,
    intercept,
    r2,
    meanY,
    std,
  );
}

/// Static miniature thumbnail for the Normal quantile plot gallery card.
class const NormalQuantilePlotThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [NormalQuantilePlotThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _NormalQuantileThumbnailPainter(colorScheme: scheme),
    );
  }
}

class _NormalQuantileThumbnailPainter({required final ColorScheme colorScheme})
    extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const pad = 10.0;
    final w = math.max<double>(16, size.width - pad * 2);
    final h = math.max<double>(16, size.height - pad * 2);
    final sample = _samples[_SampleKind.heavyTailed]!;
    final yExt = d3a.extentBy(sample.points, (p) => p.value) ?? (0.0, 100.0);

    final x = scaleLinear(domain: [-2.8, 2.8], range: [pad, pad + w]);
    final y = scaleLinear(domain: [yExt.$1, yExt.$2], range: [pad + h, pad]);

    final axisPaint = Paint()
      ..color = colorScheme.outlineVariant
      ..strokeWidth = 1;
    canvas
      ..drawLine(const Offset(pad, pad), Offset(pad, pad + h), axisPaint)
      ..drawLine(Offset(pad, pad + h), Offset(pad + w, pad + h), axisPaint)
      ..drawLine(
        Offset(x(-2.6), y(sample.slope * -2.6 + sample.intercept)),
        Offset(x(2.6), y(sample.slope * 2.6 + sample.intercept)),
        Paint()
          ..color = colorScheme.error.withValues(alpha: 0.7)
          ..strokeWidth = 1.4,
      );

    final dark = colorScheme.brightness == Brightness.dark;
    final dotColor = dark ? const Color(0xFF34D399) : const Color(0xFF0F766E);
    final fill = Paint()..color = dotColor.withValues(alpha: 0.7);
    for (var i = 0; i < sample.points.length; i += 2) {
      final pt = sample.points[i];
      canvas.drawCircle(Offset(x(pt.z), y(pt.value)), 2.1, fill);
    }
  }

  @override
  bool shouldRepaint(covariant _NormalQuantileThumbnailPainter oldDelegate) =>
      colorScheme != oldDelegate.colorScheme;
}

/// Interactive Normal quantile plot (`@d3/normal-quantile-plot`).
class const NormalQuantilePlotPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [NormalQuantilePlotPage].
  this;

  @override
  State<NormalQuantilePlotPage> createState() => _NormalQuantilePlotPageState();
}

class _NormalQuantilePlotPageState() extends State<NormalQuantilePlotPage> {
  static const double _marginLeft = 58;
  static const double _marginRight = 28;
  static const double _marginTop = 26;
  static const double _marginBottom = 46;

  _SampleKind _kind = _SampleKind.normal;
  bool _showResiduals = false;
  final ValueNotifier<int?> _hoveredIndex = ValueNotifier<int?>(null);
  final AxisPaintCache _axisCache = AxisPaintCache();

  static final d3fmt.NumberFormat _zFmt = d3fmt.format('+.2f');
  static final d3fmt.NumberFormat _valFmt = d3fmt.format('.2f');
  static final d3fmt.NumberFormat _pctFmt = d3fmt.format('.1%');

  @override
  void dispose() {
    _hoveredIndex.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sample = _samples[_kind]!;

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 480,
      controls: Wrap(
        spacing: 10,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          SegmentedButton<_SampleKind>(
            segments: [
              for (final k in _SampleKind.values)
                ButtonSegment<_SampleKind>(value: k, label: Text(k.label)),
            ],
            selected: {_kind},
            onSelectionChanged: (v) {
              _hoveredIndex.value = null;
              setState(() => _kind = v.first);
            },
          ),
          FilterChip(
            label: const Text('Show OLS residuals'),
            selected: _showResiduals,
            onSelected: (v) => setState(() => _showResiduals = v),
          ),
        ],
      ),
      readout: ValueListenableBuilder<int?>(
        valueListenable: _hoveredIndex,
        builder: (context, idx, _) {
          if (idx == null || idx >= sample.points.length) {
            return Wrap(
              spacing: 12,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  _kind.description,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
                Text(
                  'μ = ${_valFmt(sample.sampleMean)} · '
                  'σ = ${_valFmt(sample.sampleStd)} · '
                  'R² = ${sample.rSquared.toStringAsFixed(4)}',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    fontFamily: 'monospace',
                    color: scheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            );
          }
          final pt = sample.points[idx];
          final expected = sample.slope * pt.z + sample.intercept;
          final residual = pt.value - expected;
          return Wrap(
            spacing: 14,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '#${pt.rank}/${sample.points.length} (p = ${_pctFmt(pt.p)})',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'z = ${_zFmt(pt.z)} · Observed = ${_valFmt(pt.value)} · '
                'Expected = ${_valFmt(expected)} · '
                'Residual = ${_zFmt(residual)}',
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
          final yExt =
              d3a.extentBy(sample.points, (p) => p.value) ?? (0.0, 100.0);
          final padY = math.max<double>(2, (yExt.$2 - yExt.$1) * 0.08);
          final xScale = scaleLinear(domain: [-3.0, 3.0], range: [0, plotW]);
          final yScale = scaleLinear(
            domain: [yExt.$1 - padY, yExt.$2 + padY],
            range: [plotH, 0],
          )..nice();

          void findNearest(Offset local) {
            final px = local.dx - _marginLeft;
            final py = local.dy - _marginTop;
            if (px < -18 || px > plotW + 18 || py < -18 || py > plotH + 18) {
              _hoveredIndex.value = null;
              return;
            }
            int? best;
            var bestD2 = 36.0 * 36.0;
            for (var i = 0; i < sample.points.length; i++) {
              final pt = sample.points[i];
              final dx = xScale(pt.z) - px;
              final dy = yScale(pt.value) - py;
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
                painter: _NormalQuantilePainter(
                  sample: sample,
                  xScale: xScale,
                  yScale: yScale,
                  showResiduals: _showResiduals,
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
          'Theoretical z-scores are computed via Acklam’s inverse standard '
          'normal CDF Φ⁻¹((i + 0.5) / n) with an OLS normal reference line '
          '(y = σ·z + μ). Built with flutter_d3_scale_port, '
          'flutter_d3_axis_port, flutter_d3_array_port, and '
          'flutter_d3_random_port.',
    );
  }
}

class _NormalQuantilePainter({
  required final _NormalSample sample,
  required final ScaleLinear<double> xScale,
  required final ScaleLinear<double> yScale,
  required final bool showResiduals,
  required final ValueNotifier<int?> hoveredIndex,
  required final ColorScheme colorScheme,
  required final AxisPaintCache axisCache,
}) extends CustomPainter {
  this : super(repaint: hoveredIndex);

  static const double _marginLeft = 58;
  static const double _marginRight = 28;
  static const double _marginTop = 26;
  static const double _marginBottom = 46;

  static final d3fmt.NumberFormat _zTickFmt = d3fmt.format('+.0f');
  static final d3fmt.NumberFormat _yTickFmt = d3fmt.format('.0f');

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

    final bottomAxis = Axis.bottom(AxisScale.linear(xScale))
      ..tickValues = const [-3, -2, -1, 0, 1, 2, 3]
      ..tickSizeOuter = 0
      ..tickFormat = ((v) => v == 0 ? '0' : _zTickFmt(v));

    final leftAxis = Axis.left(AxisScale.linear(yScale))
      ..ticksCount(6)
      ..tickSizeOuter = 0
      ..tickFormat = _yTickFmt.call;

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

    canvas
      ..save()
      ..clipRect(Rect.fromLTWH(_marginLeft, _marginTop, plotW, plotH))
      ..translate(_marginLeft, _marginTop)
      // Zero z-score vertical center guide.
      ..drawLine(
        Offset(xScale(0), 0),
        Offset(xScale(0), plotH),
        Paint()
          ..color = colorScheme.outlineVariant.withValues(alpha: 0.7)
          ..strokeWidth = 1.0,
      );

    // OLS reference line across the domain.
    final zMin = sample.points.first.z;
    final zMax = sample.points.last.z;
    final yStart = sample.slope * zMin + sample.intercept;
    final yEnd = sample.slope * zMax + sample.intercept;
    canvas.drawLine(
      Offset(xScale(zMin), yScale(yStart)),
      Offset(xScale(zMax), yScale(yEnd)),
      Paint()
        ..color = colorScheme.error.withValues(alpha: 0.8)
        ..strokeWidth = 1.8,
    );

    // Optional residual vertical drops from every point to OLS line.
    if (showResiduals) {
      final resPaint = Paint()
        ..color = colorScheme.error.withValues(alpha: 0.28)
        ..strokeWidth = 1.1;
      for (final pt in sample.points) {
        final px = xScale(pt.z);
        final expectedY = yScale(sample.slope * pt.z + sample.intercept);
        canvas.drawLine(
          Offset(px, expectedY),
          Offset(px, yScale(pt.value)),
          resPaint,
        );
      }
    }

    final hovered = hoveredIndex.value;
    final dark = colorScheme.brightness == Brightness.dark;
    final dotColor = dark ? const Color(0xFF34D399) : const Color(0xFF0F766E);

    if (hovered != null && hovered < sample.points.length) {
      final pt = sample.points[hovered];
      final px = xScale(pt.z);
      final py = yScale(pt.value);
      final expectedY = yScale(sample.slope * pt.z + sample.intercept);
      canvas
        ..drawLine(
          Offset(px, 0),
          Offset(px, plotH),
          Paint()
            ..color = colorScheme.primary.withValues(alpha: 0.3)
            ..strokeWidth = 1,
        )
        ..drawLine(
          Offset(0, py),
          Offset(plotW, py),
          Paint()
            ..color = colorScheme.primary.withValues(alpha: 0.3)
            ..strokeWidth = 1,
        )
        ..drawLine(
          Offset(px, expectedY),
          Offset(px, py),
          Paint()
            ..color = colorScheme.error
            ..strokeWidth = 2.2,
        );
    }

    final fillPaint = Paint()..style = PaintingStyle.fill;
    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    for (var i = 0; i < sample.points.length; i++) {
      final pt = sample.points[i];
      final isHovered = hovered == i;
      final c = Offset(xScale(pt.z), yScale(pt.value));
      final r = isHovered ? 6.0 : 3.4;
      fillPaint.color = isHovered
          ? colorScheme.primary.withValues(alpha: 0.35)
          : dotColor.withValues(alpha: hovered != null ? 0.16 : 0.28);
      strokePaint.color = isHovered
          ? colorScheme.primary
          : dotColor.withValues(alpha: hovered != null ? 0.45 : 0.92);
      canvas
        ..drawCircle(c, r, fillPaint)
        ..drawCircle(c, r, strokePaint);
    }

    canvas.restore();

    // Axis titles.
    final titleStyle = TextStyle(
      color: colorScheme.onSurface,
      fontSize: 11.5,
      fontWeight: FontWeight.w700,
    );
    TextPainter(
        text: TextSpan(text: '↑ Observed sample quantile', style: titleStyle),
        textDirection: TextDirection.ltr,
      )
      ..layout()
      ..paint(canvas, const Offset(_marginLeft - 24, 6));

    final xTitle = TextPainter(
      text: TextSpan(
        text: 'Theoretical normal quantile (z-score) →',
        style: titleStyle,
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    xTitle.paint(
      canvas,
      Offset(_marginLeft + plotW - xTitle.width, _marginTop + plotH + 26),
    );
  }

  @override
  bool shouldRepaint(covariant _NormalQuantilePainter oldDelegate) =>
      sample != oldDelegate.sample ||
      showResiduals != oldDelegate.showResiduals ||
      colorScheme != oldDelegate.colorScheme;
}
