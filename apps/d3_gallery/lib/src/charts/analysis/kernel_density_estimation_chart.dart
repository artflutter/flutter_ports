// Original code, not ported from D3: Kernel density estimation chart (@d3/kernel-density-estimation).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_array_port/flutter_d3_array_port.dart' as d3arr;
import 'package:flutter_d3_axis_port/flutter_d3_axis_port.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_random_port/flutter_d3_random_port.dart' as d3rand;
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:flutter_d3_shape_port/flutter_d3_shape_port.dart';
import 'package:material_ui/material_ui.dart' hide Axis;

const double _sqrt2Pi = 2.5066282746310002;

/// Bimodal Old Faithful geyser eruption durations in minutes (n = 272),
/// capturing the canonical short (~2.0 min) and long (~4.3 min) eruption modes.
final List<double> _eruptions = () {
  final lcg = d3rand.randomLcg(0.5772156);
  final shortMode = d3rand.randomNormal.source(lcg)(1.98, 0.27);
  final longMode = d3rand.randomNormal.source(lcg)(4.31, 0.39);
  final values = <double>[];
  for (var i = 0; i < 272; i++) {
    final v = lcg() < 0.36 ? shortMode() : longMode();
    values.add(v.clamp(1.35, 5.35));
  }
  return values;
}();

final List<d3arr.Bin<double>> _histogramBins = () {
  final binner = d3arr.bin<double>()
    ..domainConst(1.0, 5.8)
    ..thresholdsCountConst(30);
  return binner(_eruptions);
}();

enum _KernelType(final String label) {
  epanechnikov('Epanechnikov'),
  gaussian('Gaussian'),
}

double _evalKernel(_KernelType kernel, double bandwidth, double delta) {
  final u = delta / bandwidth;
  return switch (kernel) {
    _KernelType.epanechnikov =>
      u.abs() <= 1.0 ? 0.75 * (1.0 - u * u) / bandwidth : 0.0,
    _KernelType.gaussian => math.exp(-0.5 * u * u) / (_sqrt2Pi * bandwidth),
  };
}

/// Evaluates the kernel density estimate at [x] over [_eruptions].
double _kdeAt(_KernelType kernel, double bandwidth, double x) {
  var sum = 0.0;
  for (final v in _eruptions) {
    sum += _evalKernel(kernel, bandwidth, x - v);
  }
  return sum / _eruptions.length;
}

/// Computes `(duration, density)` samples along `[1.0, 5.8]`.
List<(double, double)> _computeDensityCurve(
  _KernelType kernel,
  double bandwidth,
) {
  const steps = 96;
  const lo = 1.0;
  const hi = 5.8;
  return [
    for (var i = 0; i <= steps; i++)
      () {
        final t = lo + (hi - lo) * (i / steps);
        return (t, _kdeAt(kernel, bandwidth, t));
      }(),
  ];
}

/// Live miniature thumbnail for the Kernel density estimation gallery card.
class const KernelDensityEstimationThumbnail({super.key})
    extends StatelessWidget {
  /// Creates a [KernelDensityEstimationThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _KdeThumbPainter(
        barColor: scheme.outlineVariant.withValues(alpha: 0.7),
        curveColor: scheme.brightness == Brightness.dark
            ? const Color(0xFF60A5FA)
            : const Color(0xFF1D4ED8),
        axisColor: scheme.outlineVariant,
      ),
    );
  }
}

class _KdeThumbPainter({
  required final Color barColor,
  required final Color curveColor,
  required final Color axisColor,
}) extends CustomPainter {
  static final List<(double, double)> _curve = _computeDensityCurve(
    _KernelType.epanechnikov,
    0.45,
  );

  @override
  void paint(Canvas canvas, Size size) {
    const pad = 10.0;
    final w = math.max<double>(1, size.width - pad * 2);
    final h = math.max<double>(1, size.height - pad * 2);

    final x = scaleLinear(domain: [1.0, 5.8], range: [pad, pad + w]);
    final y = scaleLinear(domain: [0.0, 0.82], range: [pad + h, pad]);

    final barPaint = Paint()..color = barColor;
    final n = _eruptions.length;
    for (final b in _histogramBins) {
      final bw = b.x1 - b.x0;
      if (bw <= 0) continue;
      final density = b.length / (n * bw);
      final left = x(b.x0) + 0.5;
      final right = math.max<double>(left + 0.5, x(b.x1) - 0.5);
      canvas.drawRect(
        Rect.fromLTRB(left, y(density), right, pad + h),
        barPaint,
      );
    }

    final lineGen = line<(double, double)>()
      ..x = ((d, _, _) => x(d.$1))
      ..y = ((d, _, _) => y(d.$2))
      ..curve = curveBasis;

    canvas
      ..drawPath(
        lineGen.toUiPath(_curve),
        Paint()
          ..color = curveColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0
          ..strokeJoin = StrokeJoin.round,
      )
      ..drawLine(
        Offset(pad, pad + h),
        Offset(pad + w, pad + h),
        Paint()
          ..color = axisColor
          ..strokeWidth = 1,
      );
  }

  @override
  bool shouldRepaint(covariant _KdeThumbPainter oldDelegate) =>
      barColor != oldDelegate.barColor ||
      curveColor != oldDelegate.curveColor ||
      axisColor != oldDelegate.axisColor;
}

/// Interactive Kernel density estimation visualization
/// (`@d3/kernel-density-estimation`).
class const KernelDensityEstimationPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [KernelDensityEstimationPage].
  this;

  @override
  State<KernelDensityEstimationPage> createState() =>
      _KernelDensityEstimationPageState();
}

class _KernelDensityEstimationPageState()
    extends State<KernelDensityEstimationPage> {
  _KernelType _kernel = _KernelType.epanechnikov;
  double _bandwidth = 0.45;
  bool _showHistogram = true;
  bool _showRug = true;
  late List<(double, double)> _curve = _computeDensityCurve(
    _kernel,
    _bandwidth,
  );
  final ValueNotifier<double?> _hoveredX = ValueNotifier<double?>(null);
  final AxisPaintCache _axisCache = AxisPaintCache();
  final d3fmt.NumberFormat _durFmt = d3fmt.format('.2f');
  final d3fmt.NumberFormat _denFmt = d3fmt.format('.3f');

  @override
  void dispose() {
    _hoveredX.dispose();
    super.dispose();
  }

  void _recompute({_KernelType? kernel, double? bandwidth}) {
    setState(() {
      if (kernel != null) _kernel = kernel;
      if (bandwidth != null) _bandwidth = bandwidth;
      _curve = _computeDensityCurve(_kernel, _bandwidth);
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
          for (final k in _KernelType.values)
            ChoiceChip(
              label: Text(k.label),
              selected: _kernel == k,
              onSelected: (_) => _recompute(kernel: k),
            ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Bandwidth h',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(
                width: 150,
                child: Slider(
                  value: _bandwidth,
                  min: 0.08,
                  max: 1.20,
                  divisions: 56,
                  onChanged: (v) =>
                      _recompute(bandwidth: (v * 50).round() / 50.0),
                ),
              ),
              Text(
                '${_durFmt(_bandwidth)} min',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          FilterChip(
            label: const Text('Histogram'),
            selected: _showHistogram,
            onSelected: (v) => setState(() => _showHistogram = v),
          ),
          FilterChip(
            label: const Text('Rug ticks'),
            selected: _showRug,
            onSelected: (v) => setState(() => _showRug = v),
          ),
        ],
      ),
      readout: ValueListenableBuilder<double?>(
        valueListenable: _hoveredX,
        builder: (context, hx, _) {
          if (hx == null) {
            return Text(
              'Move pointer across the chart to inspect ${_kernel.label} KDE '
              'density (h = ${_durFmt(_bandwidth)}) vs. normalized histogram '
              'of ${_eruptions.length} Old Faithful eruptions.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            );
          }
          final kdeVal = _kdeAt(_kernel, _bandwidth, hx);
          d3arr.Bin<double>? hitBin;
          for (final b in _histogramBins) {
            if (hx >= b.x0 && hx < b.x1) {
              hitBin = b;
              break;
            }
          }
          final binText = hitBin != null
              ? 'Bin [${_durFmt(hitBin.x0)}, ${_durFmt(hitBin.x1)}): '
                    '${hitBin.length} eruptions'
              : 'Outside histogram bins';
          return Wrap(
            spacing: 16,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Duration ${_durFmt(hx)} min',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'KDE f(x) = ${_denFmt(kdeVal)}',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                binText,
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
            final plotW = math.max<double>(
              1,
              size.width - marginLeft - marginRight,
            );
            if (local.dx < marginLeft || local.dx > marginLeft + plotW) {
              _hoveredX.value = null;
              return;
            }
            final x = scaleLinear(
              domain: [1.0, 5.8],
              range: [marginLeft, marginLeft + plotW],
            );
            _hoveredX.value = x.invert(local.dx).clamp(1.0, 5.8);
          }

          return MouseRegion(
            onHover: (e) => updateHover(e.localPosition),
            onExit: (_) => _hoveredX.value = null,
            child: GestureDetector(
              onPanUpdate: (d) => updateHover(d.localPosition),
              onTapDown: (d) => updateHover(d.localPosition),
              child: CustomPaint(
                size: size,
                painter: _KdeChartPainter(
                  curve: _curve,
                  kernel: _kernel,
                  bandwidth: _bandwidth,
                  showHistogram: _showHistogram,
                  showRug: _showRug,
                  hoveredX: _hoveredX,
                  colorScheme: scheme,
                  axisCache: _axisCache,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_array_port (bin), flutter_d3_scale_port '
          '(scaleLinear), flutter_d3_shape_port (line & area with curveBasis), '
          'flutter_d3_axis_port, and flutter_d3_random_port.',
    );
  }
}

class _KdeChartPainter({
  required final List<(double, double)> curve,
  required final _KernelType kernel,
  required final double bandwidth,
  required final bool showHistogram,
  required final bool showRug,
  required final ValueNotifier<double?> hoveredX,
  required final ColorScheme colorScheme,
  required final AxisPaintCache axisCache,
}) extends CustomPainter {
  this : super(repaint: hoveredX);

  static final d3fmt.NumberFormat _yFmt = d3fmt.format('.2f');

  @override
  void paint(Canvas canvas, Size size) {
    const marginLeft = 56.0;
    const marginRight = 24.0;
    const marginTop = 28.0;
    const marginBottom = 44.0;

    final plotW = math.max<double>(40, size.width - marginLeft - marginRight);
    final plotH = math.max<double>(40, size.height - marginTop - marginBottom);

    final x = scaleLinear(domain: [1.0, 5.8], range: [0, plotW]);

    final n = _eruptions.length;
    var maxDensity = 0.65;
    for (final pt in curve) {
      if (pt.$2 > maxDensity) maxDensity = pt.$2;
    }
    if (showHistogram) {
      for (final b in _histogramBins) {
        final bw = b.x1 - b.x0;
        if (bw > 0) {
          final d = b.length / (n * bw);
          if (d > maxDensity) maxDensity = d;
        }
      }
    }
    final y = scaleLinear(domain: [0, maxDensity * 1.08], range: [plotH, 0])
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
          text: '↑ Probability density',
          style: labelStyle.copyWith(fontWeight: FontWeight.w600),
        ),
        textDirection: TextDirection.ltr,
      )
      ..layout()
      ..paint(canvas, const Offset(marginLeft, 6));

    final xTitle = TextPainter(
      text: TextSpan(
        text: 'Time between / duration of eruptions (min) →',
        style: labelStyle.copyWith(fontWeight: FontWeight.w600),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    xTitle.paint(
      canvas,
      Offset(marginLeft + plotW - xTitle.width, size.height - 16),
    );

    final isDark = colorScheme.brightness == Brightness.dark;
    final barFill = isDark ? const Color(0xFF334155) : const Color(0xFFD8DEE9);
    final barHoverFill = colorScheme.primary.withValues(alpha: 0.25);
    final curveColor = isDark
        ? const Color(0xFF60A5FA)
        : const Color(0xFF1D4ED8);
    final hx = hoveredX.value;

    canvas
      ..save()
      ..translate(marginLeft, marginTop);

    if (showHistogram) {
      final paint = Paint()..style = PaintingStyle.fill;
      for (final b in _histogramBins) {
        final bw = b.x1 - b.x0;
        if (bw <= 0) continue;
        final density = b.length / (n * bw);
        final left = x(b.x0) + 1.0;
        final right = math.max<double>(left + 0.5, x(b.x1) - 1.0);
        final isHovered = hx != null && hx >= b.x0 && hx < b.x1;
        paint.color = isHovered ? barHoverFill : barFill;
        canvas.drawRect(Rect.fromLTRB(left, y(density), right, plotH), paint);
      }
    }

    final areaGen = area<(double, double)>()
      ..x = ((d, _, _) => x(d.$1))
      ..y0Const(plotH)
      ..y1 = ((d, _, _) => y(d.$2))
      ..curve = curveBasis;

    final lineGen = line<(double, double)>()
      ..x = ((d, _, _) => x(d.$1))
      ..y = ((d, _, _) => y(d.$2))
      ..curve = curveBasis;

    canvas
      ..drawPath(
        areaGen.toUiPath(curve),
        Paint()..color = curveColor.withValues(alpha: 0.12),
      )
      ..drawPath(
        lineGen.toUiPath(curve),
        Paint()
          ..color = curveColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..strokeJoin = StrokeJoin.round,
      );

    if (showRug) {
      final rugPaint = Paint()
        ..color = colorScheme.onSurface.withValues(alpha: 0.26)
        ..strokeWidth = 1.0;
      for (final v in _eruptions) {
        final rx = x(v);
        canvas.drawLine(Offset(rx, plotH - 6), Offset(rx, plotH), rugPaint);
      }
    }

    if (hx != null) {
      final px = x(hx);
      final py = y(_kdeAt(kernel, bandwidth, hx));
      canvas
        ..drawLine(
          Offset(px, 0),
          Offset(px, plotH),
          Paint()
            ..color = colorScheme.outline
            ..strokeWidth = 1,
        )
        ..drawCircle(
          Offset(px, py),
          6,
          Paint()..color = colorScheme.surfaceContainerLowest,
        )
        ..drawCircle(Offset(px, py), 4.2, Paint()..color = curveColor);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _KdeChartPainter oldDelegate) =>
      curve != oldDelegate.curve ||
      kernel != oldDelegate.kernel ||
      bandwidth != oldDelegate.bandwidth ||
      showHistogram != oldDelegate.showHistogram ||
      showRug != oldDelegate.showRug ||
      colorScheme != oldDelegate.colorScheme;
}
