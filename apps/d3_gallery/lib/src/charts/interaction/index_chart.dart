// Original code, not ported from D3: Multi-stock index chart (@d3/index-chart/2).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_array_port/flutter_d3_array_port.dart' as d3arr;
import 'package:flutter_d3_axis_port/flutter_d3_axis_port.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:flutter_d3_shape_port/flutter_d3_shape_port.dart';
import 'package:flutter_d3_time_format_port/flutter_d3_time_format_port.dart'
    as d3tfmt;
import 'package:material_ui/material_ui.dart' hide Axis;

final class const _StockPoint(final DateTime date, final double close);

final class const _StockSeries({
  required final String symbol,
  required final List<_StockPoint> values,
});

final List<_StockSeries> _stockSeries = () {
  final start = DateTime.utc(2019, 1, 7);
  const count = 210;
  const specs = <(String, int, double, double, double, double)>[
    ('AAPL', 11, 38.0, 0.0082, 0.029, 0.08),
    ('AMZN', 23, 82.0, 0.0056, 0.034, 0.14),
    ('GOOG', 37, 54.0, 0.0064, 0.026, -0.05),
    ('IBM', 53, 118.0, 0.0018, 0.022, -0.10),
    ('MSFT', 71, 102.0, 0.0074, 0.024, 0.04),
  ];

  final result = <_StockSeries>[];
  for (final (symbol, seed, startPrice, drift, vol, phase) in specs) {
    final rng = math.Random(seed);
    var price = startPrice;
    final pts = <_StockPoint>[];
    for (var i = 0; i < count; i++) {
      final date = start.add(Duration(days: i * 7));
      // Shared market cycle (2020 dip + 2021 rally + 2022 drawdown + recovery).
      final t = i / (count - 1);
      final cycle =
          math.sin(t * math.pi * 3.1 + phase) * 0.012 +
          (i >= 56 && i <= 65 ? -0.028 : 0.0) +
          (i >= 152 && i <= 176 ? -0.014 : 0.0);
      final shock = (rng.nextDouble() - 0.49) * vol * 2;
      if (i > 0) {
        price = math.max<double>(12, price * math.exp(drift + cycle + shock));
      }
      pts.add(_StockPoint(date, price));
    }
    result.add(_StockSeries(symbol: symbol, values: pts));
  }
  return result;
}();

final List<DateTime> _allDates = [
  for (final p in _stockSeries.first.values) p.date,
];

/// Max symmetric multiplicative factor so every re-indexed curve fits cleanly
/// inside `[1 / k, k]` regardless of which date is chosen as the 1x baseline.
final double _maxRatioExtent = () {
  var k = 1.5;
  for (final s in _stockSeries) {
    final ext = d3arr.extentBy<_StockPoint, double>(s.values, (d) => d.close)!;
    final ratio = ext.$2 / ext.$1;
    if (ratio > k) k = ratio;
  }
  return k * 1.08;
}();

/// Live miniature thumbnail for the Index chart gallery card.
class const IndexChartThumbnail({super.key}) extends StatelessWidget {
  /// Creates an [IndexChartThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _IndexThumbPainter(
        ruleColor: scheme.outline,
        baselineColor: scheme.outlineVariant,
        devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
      ),
    );
  }
}

class _IndexThumbPainter({
  required final Color ruleColor,
  required final Color baselineColor,

  /// The device pixel ratio of the view: the baseline and the rule are
  /// hairlines whose alpha keeps the ink of their logical width.
  required final double devicePixelRatio,
}) extends CustomPainter {
  static final List<Color> _palette = schemeTableau10.toUiColors();

  @override
  void paint(Canvas canvas, Size size) {
    const pad = 10.0;
    final w = math.max<double>(1, size.width - pad * 2);
    final h = math.max<double>(1, size.height - pad * 2);
    final baseIdx = (_allDates.length * 0.42).round();

    final x = scaleUtc(
      domain: [_allDates.first, _allDates.last],
      range: [pad, pad + w],
    );
    final y = scaleLog(
      domain: [1 / _maxRatioExtent, _maxRatioExtent],
      range: [pad + h, pad],
    );

    final yOne = y(1);
    final xRule = x(_allDates[baseIdx]);
    // The baseline and the rule are hairlines (width 0, one device pixel),
    // the cheapest stroke on the web renderer; the alpha scaled by
    // width * devicePixelRatio keeps the ink of the old 1 px strokes.
    canvas
      ..drawLine(
        Offset(pad, yOne),
        Offset(pad + w, yOne),
        Paint()
          ..color = baselineColor.withValues(
            alpha: (baselineColor.a * devicePixelRatio).clamp(0.0, 1.0),
          )
          ..strokeWidth = 0,
      )
      ..drawLine(
        Offset(xRule, pad),
        Offset(xRule, pad + h),
        Paint()
          ..color = ruleColor.withValues(
            alpha: (0.7 * devicePixelRatio).clamp(0.0, 1.0),
          )
          ..strokeWidth = 0,
      );

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeJoin = StrokeJoin.round;

    for (var s = 0; s < _stockSeries.length; s++) {
      final series = _stockSeries[s];
      final baseVal = series.values[baseIdx].close;
      final lineGen = line<_StockPoint>()
        ..x = ((d, _, _) => x(d.date))
        ..y = ((d, _, _) => y(d.close / baseVal));
      paint.color = _palette[s % _palette.length];
      canvas.drawPath(lineGen.toUiPath(_thumbValues[s]), paint);
    }
  }

  /// Every second week (and the last one) of each series: about one point per
  /// logical pixel of the thumbnail.
  static final List<List<_StockPoint>> _thumbValues = [
    for (final series in _stockSeries)
      [
        for (var i = 0; i < series.values.length; i += 2) series.values[i],
        if (series.values.length.isEven) series.values.last,
      ],
  ];

  @override
  bool shouldRepaint(covariant _IndexThumbPainter oldDelegate) =>
      ruleColor != oldDelegate.ruleColor ||
      baselineColor != oldDelegate.baselineColor ||
      devicePixelRatio != oldDelegate.devicePixelRatio;
}

/// Interactive multi-stock Index chart (`@d3/index-chart/2`).
class const IndexChartPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates an [IndexChartPage].
  this;

  @override
  State<IndexChartPage> createState() => _IndexChartPageState();
}

class _IndexChartPageState() extends State<IndexChartPage> {
  final ValueNotifier<int> _indexPos = ValueNotifier<int>(
    (_allDates.length * 0.35).round(),
  );
  bool _showEndLabels = true;
  final AxisPaintCache _axisCache = AxisPaintCache();
  final d3arr.Bisector<DateTime, DateTime> _dateBisector = d3arr
      .bisector<DateTime, DateTime>((d) => d);
  final d3tfmt.TimeFormat _dateFmt = d3tfmt.utcFormat('%b %d, %Y');
  final d3fmt.NumberFormat _pctFmt = d3fmt.format('+.0%');

  static final List<Color> _palette = schemeTableau10.toUiColors();

  @override
  void dispose() {
    _indexPos.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return GalleryChartScaffold(
      entry: widget.entry,
      controls: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'Baseline',
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          OutlinedButton(
            onPressed: () => _indexPos.value = 0,
            child: const Text('Start'),
          ),
          OutlinedButton(
            onPressed: () =>
                _indexPos.value = (_allDates.length * 0.29).round(),
            child: const Text('2020 Low'),
          ),
          OutlinedButton(
            onPressed: () => _indexPos.value = (_allDates.length * 0.5).round(),
            child: const Text('Midpoint'),
          ),
          OutlinedButton(
            onPressed: () => _indexPos.value = _allDates.length - 1,
            child: const Text('Latest'),
          ),
          FilterChip(
            label: const Text('Series labels'),
            selected: _showEndLabels,
            onSelected: (v) => setState(() => _showEndLabels = v),
          ),
        ],
      ),
      readout: ValueListenableBuilder<int>(
        valueListenable: _indexPos,
        builder: (context, idx, _) {
          final date = _allDates[idx];
          return Wrap(
            spacing: 10,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '1× on ${_dateFmt(date)}',
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              for (var s = 0; s < _stockSeries.length; s++)
                _TickerBadge(
                  symbol: _stockSeries[s].symbol,
                  color: _palette[s % _palette.length],
                  changeText: _pctFmt(
                    (_stockSeries[s].values.last.close /
                            _stockSeries[s].values[idx].close) -
                        1,
                  ),
                ),
            ],
          );
        },
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          void updateIndex(Offset local) {
            const marginLeft = 56.0;
            const marginRight = 64.0;
            final plotW = math.max<double>(
              40,
              size.width - marginLeft - marginRight,
            );
            final x = scaleUtc(
              domain: [_allDates.first, _allDates.last],
              range: [marginLeft, marginLeft + plotW],
            );
            final clampedX = local.dx.clamp(marginLeft, marginLeft + plotW);
            final target = x.invert(clampedX);
            final i = _dateBisector
                .center(_allDates, target)
                .clamp(0, _allDates.length - 1);
            _indexPos.value = i;
          }

          return MouseRegion(
            cursor: SystemMouseCursors.resizeLeftRight,
            onHover: (e) => updateIndex(e.localPosition),
            child: GestureDetector(
              onHorizontalDragUpdate: (d) => updateIndex(d.localPosition),
              onTapDown: (d) => updateIndex(d.localPosition),
              child: CustomPaint(
                size: size,
                painter: _IndexChartPainter(
                  indexPos: _indexPos,
                  showEndLabels: _showEndLabels,
                  colorScheme: scheme,
                  axisCache: _axisCache,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Move or drag horizontally to move the 1× baseline date. Built with '
          'flutter_d3_scale_port (scaleUtc, scaleLog), flutter_d3_array_port '
          '(Bisector.center), flutter_d3_shape_port (line), '
          'flutter_d3_axis_port, flutter_d3_scale_chromatic_port, and '
          'flutter_d3_time_format_port.',
    );
  }
}

class const _TickerBadge({
  required final String symbol,
  required final Color color,
  required final String changeText,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            '$symbol $changeText',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              fontFamily: 'monospace',
              fontWeight: FontWeight.w600,
              color: scheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

class _IndexChartPainter({
  required final ValueNotifier<int> indexPos,
  required final bool showEndLabels,
  required final ColorScheme colorScheme,
  required final AxisPaintCache axisCache,
}) extends CustomPainter {
  this : super(repaint: indexPos);

  static final List<Color> _palette = schemeTableau10.toUiColors();
  static final d3tfmt.TimeFormat _ruleFmt = d3tfmt.utcFormat('%b %Y');

  String _formatMultiple(num v) {
    final d = v.toDouble();
    if (d >= 1) {
      return d == d.roundToDouble()
          ? '${d.round()}×'
          : '${d.toStringAsFixed(1)}×';
    }
    return '${d.toStringAsFixed(2)}×';
  }

  @override
  void paint(Canvas canvas, Size size) {
    const marginLeft = 56.0;
    const marginRight = 64.0;
    const marginTop = 26.0;
    const marginBottom = 38.0;

    final plotW = math.max<double>(40, size.width - marginLeft - marginRight);
    final plotH = math.max<double>(40, size.height - marginTop - marginBottom);

    final x = scaleUtc(
      domain: [_allDates.first, _allDates.last],
      range: [0, plotW],
    );
    final y = scaleLog(
      domain: [1 / _maxRatioExtent, _maxRatioExtent],
      range: [plotH, 0],
    );

    final domainColor = colorScheme.onSurface.withValues(alpha: 0.65);
    final gridColor = colorScheme.outlineVariant.withValues(alpha: 0.55);
    final labelStyle = TextStyle(
      color: colorScheme.onSurface.withValues(alpha: 0.8),
      fontSize: 11,
      fontFamily: 'sans-serif',
    );

    final yTicks = <num>[
      0.25,
      0.5,
      1,
      2,
      4,
    ].where((v) => v >= 1 / _maxRatioExtent && v <= _maxRatioExtent).toList();

    final leftAxis = Axis.log(AxisOrientation.left, y)
      ..tickValues = yTicks
      ..tickSizeOuter = 0
      ..tickFormat = _formatMultiple;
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

    final idx = indexPos.value.clamp(0, _allDates.length - 1);
    final ruleDate = _allDates[idx];
    final ruleX = x(ruleDate);
    final yOne = y(1);

    canvas
      ..save()
      ..translate(marginLeft, marginTop)
      // Emphasized 1x horizontal baseline.
      ..drawLine(
        Offset(0, yOne),
        Offset(plotW, yOne),
        Paint()
          ..color = colorScheme.onSurface.withValues(alpha: 0.35)
          ..strokeWidth = 1.2,
      )
      // Vertical index date rule.
      ..drawLine(
        Offset(ruleX, 0),
        Offset(ruleX, plotH),
        Paint()
          ..color = colorScheme.primary.withValues(alpha: 0.75)
          ..strokeWidth = 1.4,
      );

    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    final endYs = <(int, double)>[];
    for (var s = 0; s < _stockSeries.length; s++) {
      final series = _stockSeries[s];
      final baseVal = series.values[idx].close;
      final lineGen = line<_StockPoint>()
        ..x = ((d, _, _) => x(d.date))
        ..y = ((d, _, _) => y(d.close / baseVal));
      final color = _palette[s % _palette.length];
      strokePaint.color = color;
      canvas.drawPath(lineGen.toUiPath(series.values), strokePaint);
      endYs.add((s, y(series.values.last.close / baseVal)));
    }

    // Converging 1x node on the rule.
    canvas
      ..drawCircle(
        Offset(ruleX, yOne),
        5.5,
        Paint()..color = colorScheme.surfaceContainerLowest,
      )
      ..drawCircle(
        Offset(ruleX, yOne),
        3.5,
        Paint()..color = colorScheme.primary,
      );

    // Date pill at top of the vertical rule.
    final pillPainter = TextPainter(
      text: TextSpan(
        text: _ruleFmt(ruleDate),
        style: TextStyle(
          color: colorScheme.onPrimary,
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
          fontFamily: 'monospace',
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final pillW = pillPainter.width + 10;
    final pillH = pillPainter.height + 4;
    final pillX = (ruleX - pillW * 0.5).clamp(0.0, plotW - pillW);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(pillX, -20, pillW, pillH),
        const Radius.circular(4),
      ),
      Paint()..color = colorScheme.primary,
    );
    pillPainter.paint(canvas, Offset(pillX + 5, -18));

    if (showEndLabels) {
      // Relax vertical label positions slightly so right-hand tickers do not
      // overlap.
      endYs.sort((a, b) => a.$2.compareTo(b.$2));
      final placed = <double>[];
      for (final (s, rawY) in endYs) {
        var labelY = rawY.clamp(6.0, plotH - 6.0);
        if (placed.isNotEmpty && labelY - placed.last < 14) {
          labelY = math.min(plotH - 6.0, placed.last + 14);
        }
        placed.add(labelY);
        final tp = TextPainter(
          text: TextSpan(
            text: _stockSeries[s].symbol,
            style: TextStyle(
              color: _palette[s % _palette.length],
              fontSize: 11,
              fontWeight: FontWeight.w700,
              fontFamily: 'sans-serif',
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(plotW + 8, labelY - tp.height * 0.5));
      }
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _IndexChartPainter oldDelegate) =>
      showEndLabels != oldDelegate.showEndLabels ||
      colorScheme != oldDelegate.colorScheme;
}
