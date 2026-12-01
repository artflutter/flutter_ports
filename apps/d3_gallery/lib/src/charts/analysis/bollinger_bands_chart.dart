// Original code, not ported from D3: Bollinger bands chart (@d3/bollinger-bands/2).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_array_port/flutter_d3_array_port.dart' as d3arr;
import 'package:flutter_d3_axis_port/flutter_d3_axis_port.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_random_port/flutter_d3_random_port.dart' as d3rand;
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:flutter_d3_shape_port/flutter_d3_shape_port.dart';
import 'package:flutter_d3_time_format_port/flutter_d3_time_format_port.dart'
    as d3tfmt;
import 'package:material_ui/material_ui.dart' hide Axis;

final class const _StockDay(final DateTime date, final double close);

final class const _BollingerRow(
  final DateTime date,
  final double close,
  final double middle,
  final double upper,
  final double lower,
);

/// Deterministic 260-trading-day equity series with volatility regimes
/// (squeeze and expansion phases) for Bollinger band analysis.
final List<_StockDay> _stockSeries = () {
  final lcg = d3rand.randomLcg(0.7182818);
  final normal = d3rand.randomNormal.source(lcg)();
  final start = DateTime.utc(2024, 1, 2);
  final rows = <_StockDay>[];
  var price = 172.0;
  var dayOffset = 0;
  for (var i = 0; i < 260; i++) {
    // Advance past weekends.
    var date = start.add(Duration(days: dayOffset));
    while (date.weekday == DateTime.saturday ||
        date.weekday == DateTime.sunday) {
      dayOffset++;
      date = start.add(Duration(days: dayOffset));
    }
    // Modulate volatility to create realistic Bollinger squeezes and breakouts.
    final volRegime =
        1.45 + 1.15 * math.sin(i * 0.065) + 0.55 * math.cos(i * 0.14);
    final drift = 0.08 + 0.14 * math.sin(i * 0.032);
    price = (price + drift + normal() * volRegime * 1.45).clamp(115.0, 265.0);
    rows.add(_StockDay(date, price));
    dayOffset++;
  }
  return rows;
}();

/// Computes N-day rolling moving average and ±K standard deviation bands.
List<_BollingerRow> _computeBollinger(int n, double k) {
  final out = <_BollingerRow>[];
  var sum = 0.0;
  var sum2 = 0.0;
  for (var i = 0; i < _stockSeries.length; i++) {
    final v = _stockSeries[i].close;
    sum += v;
    sum2 += v * v;
    if (i >= n) {
      final old = _stockSeries[i - n].close;
      sum -= old;
      sum2 -= old * old;
    }
    if (i + 1 >= n) {
      final mean = sum / n;
      final variance = math.max<double>(0, (sum2 - sum * mean) / (n - 1));
      final sd = math.sqrt(variance);
      out.add(
        _BollingerRow(
          _stockSeries[i].date,
          v,
          mean,
          mean + k * sd,
          mean - k * sd,
        ),
      );
    } else {
      out.add(
        _BollingerRow(
          _stockSeries[i].date,
          v,
          double.nan,
          double.nan,
          double.nan,
        ),
      );
    }
  }
  return out;
}

/// The y scale of the detail chart for [rows].
ScaleLinear<double> _pageYScale(List<_BollingerRow> rows, double plotH) {
  var lo = double.infinity;
  var hi = double.negativeInfinity;
  for (final r in rows) {
    if (r.close < lo) lo = r.close;
    if (r.close > hi) hi = r.close;
    if (r.lower.isFinite && r.lower < lo) lo = r.lower;
    if (r.upper.isFinite && r.upper > hi) hi = r.upper;
  }
  return scaleLinear(domain: [lo - 4, hi + 4], range: [plotH, 0])..nice();
}

/// Live miniature thumbnail for the Bollinger bands gallery card.
class const BollingerBandsThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [BollingerBandsThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _BollingerThumbPainter(
        priceColor: scheme.onSurface.withValues(alpha: 0.8),
        axisColor: scheme.outlineVariant,
      ),
    );
  }
}

class _BollingerThumbPainter({
  required final Color priceColor,
  required final Color axisColor,
}) extends CustomPainter {
  static final List<_BollingerRow> _rows = _computeBollinger(20, 2);

  @override
  void paint(Canvas canvas, Size size) {
    const pad = 10.0;
    final w = math.max<double>(1, size.width - pad * 2);
    final h = math.max<double>(1, size.height - pad * 2);

    final x = scaleUtc(
      domain: [_rows.first.date, _rows.last.date],
      range: [pad, pad + w],
    );
    var lo = double.infinity;
    var hi = double.negativeInfinity;
    for (final r in _rows) {
      if (r.close < lo) lo = r.close;
      if (r.close > hi) hi = r.close;
      if (r.lower.isFinite && r.lower < lo) lo = r.lower;
      if (r.upper.isFinite && r.upper > hi) hi = r.upper;
    }
    final y = scaleLinear(domain: [lo - 3, hi + 3], range: [pad + h, pad]);

    final bandArea = area<_BollingerRow>()
      ..defined = ((d, _, _) => d.middle.isFinite)
      ..x = ((d, _, _) => x(d.date))
      ..y0 = ((d, _, _) => y(d.lower))
      ..y1 = ((d, _, _) => y(d.upper));

    final upperLine = line<_BollingerRow>()
      ..defined = ((d, _, _) => d.upper.isFinite)
      ..x = ((d, _, _) => x(d.date))
      ..y = ((d, _, _) => y(d.upper));

    final midLine = line<_BollingerRow>()
      ..defined = ((d, _, _) => d.middle.isFinite)
      ..x = ((d, _, _) => x(d.date))
      ..y = ((d, _, _) => y(d.middle));

    final lowerLine = line<_BollingerRow>()
      ..defined = ((d, _, _) => d.lower.isFinite)
      ..x = ((d, _, _) => x(d.date))
      ..y = ((d, _, _) => y(d.lower));

    final closeLine = line<_BollingerRow>()
      ..x = ((d, _, _) => x(d.date))
      ..y = ((d, _, _) => y(d.close));

    canvas
      ..drawPath(
        bandArea.toUiPath(_rows),
        Paint()..color = const Color(0xFF3B82F6).withValues(alpha: 0.14),
      )
      ..drawPath(
        upperLine.toUiPath(_rows),
        Paint()
          ..color = const Color(0xFF2563EB)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      )
      ..drawPath(
        midLine.toUiPath(_rows),
        Paint()
          ..color = const Color(0xFF16A34A)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      )
      ..drawPath(
        lowerLine.toUiPath(_rows),
        Paint()
          ..color = const Color(0xFFDC2626)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      )
      ..drawPath(
        closeLine.toUiPath(_rows),
        Paint()
          ..color = priceColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.35,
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
  bool shouldRepaint(covariant _BollingerThumbPainter oldDelegate) =>
      priceColor != oldDelegate.priceColor ||
      axisColor != oldDelegate.axisColor;
}

/// Interactive Bollinger bands visualization (`@d3/bollinger-bands/2`).
class const BollingerBandsPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [BollingerBandsPage].
  this;

  @override
  State<BollingerBandsPage> createState() => _BollingerBandsPageState();
}

class _BollingerBandsPageState() extends State<BollingerBandsPage> {
  int _window = 20;
  double _k = 2;
  bool _showEnvelope = true;
  late List<_BollingerRow> _rows = _computeBollinger(_window, _k);
  final ValueNotifier<int?> _hoveredIndex = ValueNotifier<int?>(null);
  final AxisPaintCache _axisCache = AxisPaintCache();
  final d3fmt.NumberFormat _priceFmt = d3fmt.format(r'$,.2f');
  final d3fmt.NumberFormat _pctFmt = d3fmt.format('.0%');
  final d3tfmt.TimeFormat _dateFmt = d3tfmt.utcFormat('%b %d, %Y');
  final d3arr.Bisector<_BollingerRow, DateTime> _bisector = d3arr
      .bisector<_BollingerRow, DateTime>((d) => d.date);

  @override
  void dispose() {
    _hoveredIndex.dispose();
    super.dispose();
  }

  void _recompute({int? window, double? k}) {
    setState(() {
      if (window != null) _window = window;
      if (k != null) _k = k;
      _rows = _computeBollinger(_window, _k);
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    final isDark = scheme.brightness == Brightness.dark;
    final upperColor = isDark
        ? const Color(0xFF60A5FA)
        : const Color(0xFF2563EB);
    final midColor = isDark ? const Color(0xFF4ADE80) : const Color(0xFF16A34A);
    final lowerColor = isDark
        ? const Color(0xFFF87171)
        : const Color(0xFFDC2626);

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
                'Periods N',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(
                width: 135,
                child: Slider(
                  value: _window.toDouble(),
                  min: 5,
                  max: 60,
                  divisions: 55,
                  onChanged: (v) => _recompute(window: v.round()),
                ),
              ),
              Text(
                '$_window',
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
                'Std dev K',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(
                width: 120,
                child: Slider(
                  value: _k,
                  min: 0.5,
                  max: 3.5,
                  divisions: 12,
                  onChanged: (v) => _recompute(k: (v * 4).round() / 4.0),
                ),
              ),
              Text(
                '±${_k.toStringAsFixed(2)}σ',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          FilterChip(
            label: const Text('Band fill'),
            selected: _showEnvelope,
            onSelected: (v) => setState(() => _showEnvelope = v),
          ),
        ],
      ),
      readout: ValueListenableBuilder<int?>(
        valueListenable: _hoveredIndex,
        builder: (context, idx, _) {
          if (idx == null) {
            return Wrap(
              spacing: 14,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  'Hover to inspect close price and ±${_k.toStringAsFixed(1)}σ '
                  'bands.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                _LegendDot(color: upperColor, label: '+$_kσ Upper'),
                _LegendDot(color: midColor, label: '${_window}d MA'),
                _LegendDot(color: lowerColor, label: '-$_kσ Lower'),
              ],
            );
          }
          final r = _rows[idx];
          final hasBands = r.middle.isFinite;
          final pctB = hasBands && r.upper > r.lower
              ? (r.close - r.lower) / (r.upper - r.lower)
              : null;
          return Wrap(
            spacing: 14,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                _dateFmt(r.date),
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'Close ${_priceFmt(r.close)}',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (hasBands) ...[
                Text(
                  'Upper ${_priceFmt(r.upper)}',
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontFamily: 'monospace',
                    color: upperColor,
                  ),
                ),
                Text(
                  'MA ${_priceFmt(r.middle)}',
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontFamily: 'monospace',
                    color: midColor,
                  ),
                ),
                Text(
                  'Lower ${_priceFmt(r.lower)}',
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontFamily: 'monospace',
                    color: lowerColor,
                  ),
                ),
                if (pctB != null)
                  Text(
                    '%B ${_pctFmt(pctB)}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontFamily: 'monospace',
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
              ] else
                Text(
                  'Warm-up (< $_window sessions)',
                  style: theme.textTheme.bodySmall?.copyWith(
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
            const marginLeft = 58.0;
            const marginRight = 22.0;
            final plotW = math.max<double>(
              1,
              size.width - marginLeft - marginRight,
            );
            if (local.dx < marginLeft || local.dx > marginLeft + plotW) {
              _hoveredIndex.value = null;
              return;
            }
            final x = scaleUtc(
              domain: [_rows.first.date, _rows.last.date],
              range: [marginLeft, marginLeft + plotW],
            );
            final target = x.invert(local.dx);
            final idx = _bisector
                .center(_rows, target)
                .clamp(0, _rows.length - 1);
            _hoveredIndex.value = idx;
          }

          return MouseRegion(
            onHover: (e) => updateHover(e.localPosition),
            onExit: (_) => _hoveredIndex.value = null,
            child: GestureDetector(
              onPanUpdate: (d) => updateHover(d.localPosition),
              onTapDown: (d) => updateHover(d.localPosition),
              child: CustomPaint(
                size: size,
                foregroundPainter: _BollingerHoverPainter(
                  rows: _rows,
                  upperColor: upperColor,
                  midColor: midColor,
                  lowerColor: lowerColor,
                  hoveredIndex: _hoveredIndex,
                  colorScheme: scheme,
                ),
                child: RepaintBoundary(
                  child: CustomPaint(
                    size: size,
                    painter: _BollingerChartPainter(
                      rows: _rows,
                      showEnvelope: _showEnvelope,
                      upperColor: upperColor,
                      midColor: midColor,
                      lowerColor: lowerColor,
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
          'Built with flutter_d3_scale_port (scaleUtc, scaleLinear), '
          'flutter_d3_shape_port (area envelope & 4 line paths with defined '
          'mask), flutter_d3_axis_port, flutter_d3_array_port (Bisector), and '
          'flutter_d3_format_port.',
    );
  }
}

class const _LegendDot({
  required final Color color,
  required final String label,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 3,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 5),
        Text(label, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }
}

class _BollingerChartPainter({
  required final List<_BollingerRow> rows,
  required final bool showEnvelope,
  required final Color upperColor,
  required final Color midColor,
  required final Color lowerColor,
  required final ColorScheme colorScheme,
  required final AxisPaintCache axisCache,
}) extends CustomPainter {
  static final d3fmt.NumberFormat _yFmt = d3fmt.format(r'$,.0f');

  @override
  void paint(Canvas canvas, Size size) {
    const marginLeft = 58.0;
    const marginRight = 22.0;
    const marginTop = 26.0;
    const marginBottom = 36.0;

    final plotW = math.max<double>(40, size.width - marginLeft - marginRight);
    final plotH = math.max<double>(40, size.height - marginTop - marginBottom);

    final x = scaleUtc(
      domain: [rows.first.date, rows.last.date],
      range: [0, plotW],
    );
    final y = _pageYScale(rows, plotH);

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
    final bottomAxis = Axis.time(AxisOrientation.bottom, x)
      ..ticksCount(math.max(4, (plotW / 110).floor()))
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
          text: '↑ Daily close (USD)',
          style: labelStyle.copyWith(fontWeight: FontWeight.w600),
        ),
        textDirection: TextDirection.ltr,
      )
      ..layout()
      ..paint(canvas, const Offset(marginLeft, 6));

    canvas
      ..save()
      ..translate(marginLeft, marginTop);

    if (showEnvelope) {
      final bandArea = area<_BollingerRow>()
        ..defined = ((d, _, _) => d.middle.isFinite)
        ..x = ((d, _, _) => x(d.date))
        ..y0 = ((d, _, _) => y(d.lower))
        ..y1 = ((d, _, _) => y(d.upper));
      canvas.drawPath(
        bandArea.toUiPath(rows),
        Paint()..color = upperColor.withValues(alpha: 0.11),
      );
    }

    final upperLine = line<_BollingerRow>()
      ..defined = ((d, _, _) => d.upper.isFinite)
      ..x = ((d, _, _) => x(d.date))
      ..y = ((d, _, _) => y(d.upper));
    final midLine = line<_BollingerRow>()
      ..defined = ((d, _, _) => d.middle.isFinite)
      ..x = ((d, _, _) => x(d.date))
      ..y = ((d, _, _) => y(d.middle));
    final lowerLine = line<_BollingerRow>()
      ..defined = ((d, _, _) => d.lower.isFinite)
      ..x = ((d, _, _) => x(d.date))
      ..y = ((d, _, _) => y(d.lower));
    final closeLine = line<_BollingerRow>()
      ..x = ((d, _, _) => x(d.date))
      ..y = ((d, _, _) => y(d.close));

    canvas
      ..drawPath(
        upperLine.toUiPath(rows),
        Paint()
          ..color = upperColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..strokeJoin = StrokeJoin.round,
      )
      ..drawPath(
        midLine.toUiPath(rows),
        Paint()
          ..color = midColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..strokeJoin = StrokeJoin.round,
      )
      ..drawPath(
        lowerLine.toUiPath(rows),
        Paint()
          ..color = lowerColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..strokeJoin = StrokeJoin.round,
      )
      ..drawPath(
        closeLine.toUiPath(rows),
        Paint()
          ..color = colorScheme.onSurface
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.75
          ..strokeJoin = StrokeJoin.round,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(covariant _BollingerChartPainter oldDelegate) =>
      rows != oldDelegate.rows ||
      showEnvelope != oldDelegate.showEnvelope ||
      upperColor != oldDelegate.upperColor ||
      midColor != oldDelegate.midColor ||
      lowerColor != oldDelegate.lowerColor ||
      colorScheme != oldDelegate.colorScheme;
}

/// Hover rule and markers, repainted alone on each pointer move.
class _BollingerHoverPainter({
  required final List<_BollingerRow> rows,
  required final Color upperColor,
  required final Color midColor,
  required final Color lowerColor,
  required final ValueNotifier<int?> hoveredIndex,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  this : super(repaint: hoveredIndex);

  @override
  void paint(Canvas canvas, Size size) {
    final idx = hoveredIndex.value;
    if (idx == null) return;
    const marginLeft = 58.0;
    const marginRight = 22.0;
    const marginTop = 26.0;
    const marginBottom = 36.0;

    final plotW = math.max<double>(40, size.width - marginLeft - marginRight);
    final plotH = math.max<double>(40, size.height - marginTop - marginBottom);
    final x = scaleUtc(
      domain: [rows.first.date, rows.last.date],
      range: [0, plotW],
    );
    final y = _pageYScale(rows, plotH);
    final r = rows[idx];
    final px = x(r.date);
    canvas
      ..save()
      ..translate(marginLeft, marginTop)
      ..drawLine(
        Offset(px, 0),
        Offset(px, plotH),
        Paint()
          ..color = colorScheme.outline
          ..strokeWidth = 1,
      );
    if (r.middle.isFinite) {
      canvas
        ..drawCircle(Offset(px, y(r.upper)), 3.5, Paint()..color = upperColor)
        ..drawCircle(Offset(px, y(r.middle)), 3.5, Paint()..color = midColor)
        ..drawCircle(Offset(px, y(r.lower)), 3.5, Paint()..color = lowerColor);
    }
    final py = y(r.close);
    canvas
      ..drawCircle(
        Offset(px, py),
        5.5,
        Paint()..color = colorScheme.surfaceContainerLowest,
      )
      ..drawCircle(Offset(px, py), 3.8, Paint()..color = colorScheme.onSurface)
      ..restore();
  }

  @override
  bool shouldRepaint(covariant _BollingerHoverPainter oldDelegate) =>
      rows != oldDelegate.rows ||
      upperColor != oldDelegate.upperColor ||
      midColor != oldDelegate.midColor ||
      lowerColor != oldDelegate.lowerColor ||
      hoveredIndex != oldDelegate.hoveredIndex ||
      colorScheme != oldDelegate.colorScheme;
}
