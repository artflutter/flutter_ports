// Original code, not ported from D3: Histogram chart (@d3/histogram/2).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_array_port/flutter_d3_array_port.dart' as d3arr;
import 'package:flutter_d3_axis_port/flutter_d3_axis_port.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_random_port/flutter_d3_random_port.dart' as d3rand;
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:material_ui/material_ui.dart' hide Axis;

/// Synthetic US county unemployment rates (%) for 3,142 counties modeled on
/// the canonical BLS dataset in Observable `@d3/histogram/2`.
final List<double> _unemploymentRates = () {
  final lcg = d3rand.randomLcg(0.161803);
  final logNorm = d3rand.randomLogNormal.source(lcg)(1.46, 0.34);
  final tailNorm = d3rand.randomNormal.source(lcg)(10.8, 3.2);
  final rates = <double>[];
  for (var i = 0; i < 3142; i++) {
    final v = lcg() < 0.94 ? logNorm() : tailNorm();
    rates.add(v.clamp(1.2, 21.5));
  }
  return rates;
}();

final double _meanRate = d3arr.mean(_unemploymentRates)!;
final double _medianRate = d3arr.median(_unemploymentRates)!;

enum _ThresholdRule(final String label) {
  custom('Custom'),
  sturges('Sturges'),
  scott('Scott'),
  freedmanDiaconis('Freedman–Diaconis'),
}

List<d3arr.Bin<double>> _computeHistogramBins(
  _ThresholdRule rule,
  int customCount,
) {
  final binner = d3arr.bin<double>();
  switch (rule) {
    case _ThresholdRule.custom:
      binner.thresholdsCountConst(customCount);
    case _ThresholdRule.sturges:
      binner.thresholdsCount = d3arr.thresholdSturges;
    case _ThresholdRule.scott:
      binner.thresholdsCount = d3arr.thresholdScott;
    case _ThresholdRule.freedmanDiaconis:
      binner.thresholdsCount = d3arr.thresholdFreedmanDiaconis;
  }
  return binner(_unemploymentRates);
}

/// Live miniature thumbnail for the Histogram gallery card.
class const HistogramThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [HistogramThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _HistogramThumbPainter(
        barColor: scheme.brightness == Brightness.dark
            ? const Color(0xFF60A5FA)
            : const Color(0xFF4682B4),
        axisColor: scheme.outlineVariant,
      ),
    );
  }
}

class _HistogramThumbPainter({
  required final Color barColor,
  required final Color axisColor,
}) extends CustomPainter {
  static final List<d3arr.Bin<double>> _bins = _computeHistogramBins(
    _ThresholdRule.custom,
    24,
  );

  @override
  void paint(Canvas canvas, Size size) {
    const pad = 10.0;
    final w = math.max<double>(1, size.width - pad * 2);
    final h = math.max<double>(1, size.height - pad * 2);

    final x = scaleLinear(
      domain: [_bins.first.x0, _bins.last.x1],
      range: [pad, pad + w],
    );
    var maxCount = 0;
    for (final b in _bins) {
      if (b.length > maxCount) maxCount = b.length;
    }
    final y = scaleLinear(domain: [0, maxCount], range: [pad + h, pad]);

    final paint = Paint()..color = barColor;
    for (final b in _bins) {
      final left = x(b.x0) + 0.75;
      final right = math.max<double>(left + 0.5, x(b.x1) - 0.75);
      final top = y(b.length.toDouble());
      canvas.drawRect(Rect.fromLTRB(left, top, right, pad + h), paint);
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
  bool shouldRepaint(covariant _HistogramThumbPainter oldDelegate) =>
      barColor != oldDelegate.barColor || axisColor != oldDelegate.axisColor;
}

/// Interactive Histogram visualization (`@d3/histogram/2`).
class const HistogramPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [HistogramPage].
  this;

  @override
  State<HistogramPage> createState() => _HistogramPageState();
}

class _HistogramPageState() extends State<HistogramPage> {
  _ThresholdRule _rule = _ThresholdRule.custom;
  int _thresholds = 40;
  bool _showSummaryLines = true;
  late List<d3arr.Bin<double>> _bins = _computeHistogramBins(
    _rule,
    _thresholds,
  );
  final ValueNotifier<int?> _hoveredBin = ValueNotifier<int?>(null);
  final AxisPaintCache _axisCache = AxisPaintCache();
  final d3fmt.NumberFormat _pctFmt = d3fmt.format('.1f');
  final d3fmt.NumberFormat _shareFmt = d3fmt.format('.1%');
  final d3fmt.NumberFormat _countFmt = d3fmt.format(',d');

  @override
  void dispose() {
    _hoveredBin.dispose();
    super.dispose();
  }

  void _update({_ThresholdRule? rule, int? thresholds}) {
    setState(() {
      if (rule != null) _rule = rule;
      if (thresholds != null) {
        _thresholds = thresholds;
        _rule = _ThresholdRule.custom;
      }
      _bins = _computeHistogramBins(_rule, _thresholds);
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
        spacing: 10,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final rule in _ThresholdRule.values)
            ChoiceChip(
              label: Text(rule.label),
              selected: _rule == rule,
              onSelected: (_) => _update(rule: rule),
            ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Thresholds',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(
                width: 140,
                child: Slider(
                  value: _thresholds.toDouble(),
                  min: 8,
                  max: 60,
                  divisions: 52,
                  onChanged: (v) => _update(thresholds: v.round()),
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
            label: const Text('Mean / Median'),
            selected: _showSummaryLines,
            onSelected: (v) => setState(() => _showSummaryLines = v),
          ),
        ],
      ),
      readout: ValueListenableBuilder<int?>(
        valueListenable: _hoveredBin,
        builder: (context, idx, _) {
          if (idx == null || idx >= _bins.length) {
            return Text(
              'Hover any bar to inspect bin counts across '
              '${_countFmt(_unemploymentRates.length)} US counties · '
              'Median ${_pctFmt(_medianRate)}% · Mean ${_pctFmt(_meanRate)}%',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            );
          }
          final b = _bins[idx];
          final share = b.length / _unemploymentRates.length;
          return Wrap(
            spacing: 16,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '${_pctFmt(b.x0)}% – ${_pctFmt(b.x1)}%',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '${_countFmt(b.length)} counties',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '${_shareFmt(share)} of total',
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
            final rate = x.invert(local.dx);
            int? found;
            for (var i = 0; i < _bins.length; i++) {
              final b = _bins[i];
              if (rate >= b.x0 && (rate < b.x1 || i == _bins.length - 1)) {
                found = i;
                break;
              }
            }
            _hoveredBin.value = found;
          }

          return MouseRegion(
            onHover: (e) => updateHover(e.localPosition),
            onExit: (_) => _hoveredBin.value = null,
            child: GestureDetector(
              onTapDown: (d) => updateHover(d.localPosition),
              child: CustomPaint(
                size: size,
                painter: _HistogramPainter(
                  bins: _bins,
                  showSummaryLines: _showSummaryLines,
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
          'Built with flutter_d3_array_port (bin, thresholdSturges, '
          'thresholdScott, thresholdFreedmanDiaconis, mean, median), '
          'flutter_d3_scale_port (scaleLinear), flutter_d3_axis_port, and '
          'flutter_d3_format_port.',
    );
  }
}

class _HistogramPainter({
  required final List<d3arr.Bin<double>> bins,
  required final bool showSummaryLines,
  required final ValueNotifier<int?> hoveredBin,
  required final ColorScheme colorScheme,
  required final AxisPaintCache axisCache,
}) extends CustomPainter {
  this : super(repaint: hoveredBin);

  @override
  void paint(Canvas canvas, Size size) {
    if (bins.isEmpty) return;
    const marginLeft = 56.0;
    const marginRight = 24.0;
    const marginTop = 28.0;
    const marginBottom = 42.0;

    final plotW = math.max<double>(40, size.width - marginLeft - marginRight);
    final plotH = math.max<double>(40, size.height - marginTop - marginBottom);

    final x = scaleLinear(
      domain: [bins.first.x0, bins.last.x1],
      range: [0, plotW],
    );
    var maxCount = 0;
    for (final b in bins) {
      if (b.length > maxCount) maxCount = b.length;
    }
    final y = scaleLinear(domain: [0, maxCount], range: [plotH, 0])..nice();

    final domainColor = colorScheme.onSurface.withValues(alpha: 0.65);
    final gridColor = colorScheme.outlineVariant.withValues(alpha: 0.5);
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
          text: '↑ Frequency (number of counties)',
          style: labelStyle.copyWith(fontWeight: FontWeight.w600),
        ),
        textDirection: TextDirection.ltr,
      )
      ..layout()
      ..paint(canvas, const Offset(marginLeft, 6));

    final xTitle = TextPainter(
      text: TextSpan(
        text: 'Unemployment rate (%) →',
        style: labelStyle.copyWith(fontWeight: FontWeight.w600),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    xTitle.paint(
      canvas,
      Offset(marginLeft + plotW - xTitle.width, size.height - 16),
    );

    final isDark = colorScheme.brightness == Brightness.dark;
    final barColor = isDark ? const Color(0xFF60A5FA) : const Color(0xFF4682B4);
    final hovered = hoveredBin.value;

    canvas
      ..save()
      ..translate(marginLeft, marginTop);

    final paint = Paint()..style = PaintingStyle.fill;
    for (var i = 0; i < bins.length; i++) {
      final b = bins[i];
      final left = x(b.x0) + 1.0;
      final right = math.max<double>(left + 0.5, x(b.x1) - 1.0);
      final top = y(b.length.toDouble());
      final isHovered = hovered == i;
      paint.color = isHovered
          ? colorScheme.primary
          : hovered == null
          ? barColor
          : barColor.withValues(alpha: 0.45);
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTRB(left, top, right, plotH),
          topLeft: const Radius.circular(2),
          topRight: const Radius.circular(2),
        ),
        paint,
      );
    }

    if (showSummaryLines) {
      void drawMarker(double val, Color color, String label, double labelY) {
        final px = x(val);
        canvas.drawLine(
          Offset(px, 0),
          Offset(px, plotH),
          Paint()
            ..color = color
            ..strokeWidth = 1.5,
        );
        TextPainter(
            text: TextSpan(
              text: label,
              style: labelStyle.copyWith(
                color: color,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
            textDirection: TextDirection.ltr,
          )
          ..layout()
          ..paint(canvas, Offset(px + 4, labelY));
      }

      final medianColor = isDark
          ? const Color(0xFF34D399)
          : const Color(0xFF059669);
      final meanColor = isDark
          ? const Color(0xFFFBBF24)
          : const Color(0xFFD97706);
      drawMarker(
        _medianRate,
        medianColor,
        'Median ${_medianRate.toStringAsFixed(1)}%',
        6,
      );
      drawMarker(
        _meanRate,
        meanColor,
        'Mean ${_meanRate.toStringAsFixed(1)}%',
        22,
      );
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _HistogramPainter oldDelegate) =>
      bins != oldDelegate.bins ||
      showSummaryLines != oldDelegate.showSummaryLines ||
      colorScheme != oldDelegate.colorScheme;
}
