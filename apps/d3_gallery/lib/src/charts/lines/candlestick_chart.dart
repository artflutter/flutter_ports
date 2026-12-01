// Original code, not ported from D3: Candlestick chart (@d3/candlestick-chart/2).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_array_port/flutter_d3_array_port.dart' as d3arr;
import 'package:flutter_d3_axis_port/flutter_d3_axis_port.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:flutter_d3_shape_port/flutter_d3_shape_port.dart';
import 'package:flutter_d3_time_format_port/flutter_d3_time_format_port.dart'
    as d3tfmt;
import 'package:material_ui/material_ui.dart' hide Axis;

final class const _Candle({
  required final DateTime date,
  required final double open,
  required final double high,
  required final double low,
  required final double close,
}) {
  bool get isUp => close > open;
  bool get isDown => close < open;
  double get changePct => (close - open) / open;
}

List<_Candle> _generateCandles() {
  final rng = math.Random(9012);
  var day = DateTime.utc(2024, 2);
  var prevClose = 178.5;
  final out = <_Candle>[];

  while (out.length < 90) {
    if (day.weekday != DateTime.saturday && day.weekday != DateTime.sunday) {
      final i = out.length;
      final regime = math.sin(i * 0.11) * 1.15 + math.cos(i * 0.045) * 0.65;
      final gap = (rng.nextDouble() - 0.5) * 1.4;
      final open = (prevClose + gap).clamp(140.0, 240.0);
      final body = regime * 0.7 + (rng.nextDouble() - 0.47) * 5.2;
      final close = (open + body).clamp(140.0, 240.0);
      final upperWick = rng.nextDouble() * 3.1 + 0.4;
      final lowerWick = rng.nextDouble() * 3.1 + 0.4;
      final high = math.max<double>(open, close) + upperWick;
      final low = math.min<double>(open, close) - lowerWick;
      out.add(
        _Candle(date: day, open: open, high: high, low: low, close: close),
      );
      prevClose = close;
    }
    day = day.add(const Duration(days: 1));
  }
  return out;
}

final List<_Candle> _allCandles = _generateCandles();

List<double?> _computeSma(List<_Candle> candles, int period) {
  final out = List<double?>.filled(candles.length, null);
  var sum = 0.0;
  for (var i = 0; i < candles.length; i++) {
    sum += candles[i].close;
    if (i >= period) sum -= candles[i - period].close;
    if (i >= period - 1) out[i] = sum / period;
  }
  return out;
}

enum _CandleWindow(final String label, final int days) {
  d90('90 days', 90),
  d60('60 days', 60),
  d30('30 days', 30),
}

const Color _bullColor = Color(0xFF16A34A);
const Color _bearColor = Color(0xFFDC2626);
const Color _flatColor = Color(0xFF64748B);

/// Live miniature thumbnail for the Candlestick chart gallery card.
class const CandlestickThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [CandlestickThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _CandlestickThumbnailPainter(axisColor: scheme.outlineVariant),
    );
  }
}

class _CandlestickThumbnailPainter({required final Color axisColor})
    extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const pad = 10.0;
    final sample = _allCandles.sublist(_allCandles.length - 28);
    final x = scaleBand<DateTime>(
      domain: [for (final c in sample) c.date],
      range: [pad, math.max<double>(pad + 10, size.width - pad)],
    )..padding = 0.3;

    final minLow = d3arr.minBy<_Candle, double>(sample, (c) => c.low)!;
    final maxHigh = d3arr.maxBy<_Candle, double>(sample, (c) => c.high)!;
    final y = scaleLinear(
      domain: [minLow - 2, maxHigh + 2],
      range: [math.max<double>(pad + 10, size.height - pad), pad],
    );

    final bw = math.max<double>(2, x.bandwidth);
    for (final c in sample) {
      final left = x(c.date)!;
      final cx = left + bw / 2;
      final color = c.isUp ? _bullColor : (c.isDown ? _bearColor : _flatColor);
      final top = y(math.max<double>(c.open, c.close));
      final bottom = y(math.min<double>(c.open, c.close));
      canvas
        ..drawLine(
          Offset(cx, y(c.high)),
          Offset(cx, y(c.low)),
          Paint()
            ..color = color
            ..strokeWidth = 1.0,
        )
        ..drawRect(
          Rect.fromLTRB(
            left,
            top,
            left + bw,
            math.max<double>(top + 1.2, bottom),
          ),
          Paint()..color = color,
        );
    }

    canvas.drawLine(
      Offset(pad, size.height - pad),
      Offset(size.width - pad, size.height - pad),
      Paint()
        ..color = axisColor
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(covariant _CandlestickThumbnailPainter oldDelegate) =>
      axisColor != oldDelegate.axisColor;
}

/// Interactive OHLC financial candlestick chart (`@d3/candlestick-chart/2`).
class const CandlestickPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [CandlestickPage].
  this;

  @override
  State<CandlestickPage> createState() => _CandlestickPageState();
}

class _CandlestickPageState() extends State<CandlestickPage> {
  _CandleWindow _window = _CandleWindow.d60;
  bool _showSma10 = true;
  bool _showSma20 = false;
  final ValueNotifier<int?> _hoveredIndex = ValueNotifier<int?>(null);
  final AxisPaintCache _axisCache = AxisPaintCache();
  final d3fmt.NumberFormat _priceFmt = d3fmt.format(r'$,.2f');
  final d3fmt.NumberFormat _pctFmt = d3fmt.format('+.2%');
  final d3tfmt.TimeFormat _dateFmt = d3tfmt.utcFormat('%b %d, %Y');

  List<_Candle> get _visibleCandles =>
      _allCandles.sublist(_allCandles.length - _window.days);

  @override
  void dispose() {
    _hoveredIndex.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final visible = _visibleCandles;

    return GalleryChartScaffold(
      entry: widget.entry,
      controls: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'Window',
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          for (final w in _CandleWindow.values)
            ChoiceChip(
              label: Text(w.label),
              selected: _window == w,
              onSelected: (_) => setState(() {
                _window = w;
                _hoveredIndex.value = null;
              }),
            ),
          const SizedBox(width: 8),
          FilterChip(
            label: const Text('SMA 10'),
            selected: _showSma10,
            onSelected: (v) => setState(() => _showSma10 = v),
          ),
          FilterChip(
            label: const Text('SMA 20'),
            selected: _showSma20,
            onSelected: (v) => setState(() => _showSma20 = v),
          ),
        ],
      ),
      readout: ValueListenableBuilder<int?>(
        valueListenable: _hoveredIndex,
        builder: (context, idx, _) {
          if (idx == null || idx >= visible.length) {
            return Text(
              'Move pointer across sessions to inspect daily Open, High, Low, '
              'and Close prices.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            );
          }
          final c = visible[idx];
          final deltaColor = c.isUp
              ? _bullColor
              : (c.isDown ? _bearColor : _flatColor);
          return Wrap(
            spacing: 12,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                _dateFmt(c.date),
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              for (final (k, v) in [
                ('O', c.open),
                ('H', c.high),
                ('L', c.low),
                ('C', c.close),
              ])
                Text(
                  '$k ${_priceFmt(v)}',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    fontFamily: 'monospace',
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              Text(
                _pctFmt(c.changePct),
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  color: deltaColor,
                  fontWeight: FontWeight.w700,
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
            const marginRight = 24.0;
            final plotW = math.max<double>(
              40,
              size.width - marginLeft - marginRight,
            );
            final mx = local.dx - marginLeft;
            if (mx < 0 || mx > plotW) {
              _hoveredIndex.value = null;
              return;
            }
            final idx = ((mx / plotW) * visible.length).floor().clamp(
              0,
              visible.length - 1,
            );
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
                painter: _CandlestickPainter(
                  candles: visible,
                  showSma10: _showSma10,
                  showSma20: _showSma20,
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
          'Uses scaleBand over weekday trading sessions to skip weekend gaps, '
          'scaleLinear for price, and optional simple moving averages drawn '
          'with d3-shape Line.defined.',
    );
  }
}

class _CandlestickPainter({
  required final List<_Candle> candles,
  required final bool showSma10,
  required final bool showSma20,
  required final ValueNotifier<int?> hoveredIndex,
  required final ColorScheme colorScheme,
  required final AxisPaintCache axisCache,
}) extends CustomPainter {
  this : super(repaint: hoveredIndex);

  static final d3fmt.NumberFormat _yFmt = d3fmt.format(r'$,.0f');
  static final d3tfmt.TimeFormat _xFmt = d3tfmt.utcFormat('%b %d');

  @override
  void paint(Canvas canvas, Size size) {
    const marginLeft = 58.0;
    const marginRight = 24.0;
    const marginTop = 24.0;
    const marginBottom = 38.0;

    final plotWidth = math.max<double>(
      40,
      size.width - marginLeft - marginRight,
    );
    final plotHeight = math.max<double>(
      40,
      size.height - marginTop - marginBottom,
    );

    final x = scaleBand<DateTime>(
      domain: [for (final c in candles) c.date],
      range: [0, plotWidth],
    )..padding = 0.28;

    final minLow = d3arr.minBy<_Candle, double>(candles, (c) => c.low)!;
    final maxHigh = d3arr.maxBy<_Candle, double>(candles, (c) => c.high)!;
    final y = scaleLinear(
      domain: [minLow - 3, maxHigh + 3],
      range: [plotHeight, 0],
    )..nice();

    final domainColor = colorScheme.onSurface.withValues(alpha: 0.65);
    final gridColor = colorScheme.outlineVariant.withValues(alpha: 0.5);
    final labelStyle = TextStyle(
      color: colorScheme.onSurface.withValues(alpha: 0.8),
      fontSize: 11,
      fontFamily: 'sans-serif',
    );

    final maxTicks = math.max(4, (plotWidth / 95).floor());
    final stride = math.max(1, (candles.length / maxTicks).ceil());
    final xTicks = [
      for (var i = 0; i < candles.length; i += stride) candles[i].date,
    ];

    final leftAxis = Axis.linear(AxisOrientation.left, y)
      ..ticksCount(6)
      ..tickSizeOuter = 0
      ..tickFormat = _yFmt.call;
    final bottomAxis = Axis.band<DateTime>(AxisOrientation.bottom, x)
      ..tickValues = xTicks
      ..tickSizeOuter = 0
      ..tickFormat = _xFmt.call;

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
        gridLength: plotWidth,
      ),
    );
    paintAxis(
      canvas,
      bottomAxis.layout(),
      origin: Offset(marginLeft, marginTop + plotHeight),
      cache: axisCache,
      style: AxisStyle(domainColor: domainColor, labelStyle: labelStyle),
    );

    canvas
      ..save()
      ..translate(marginLeft, marginTop);

    final bw = math.max<double>(2, x.bandwidth);
    final idx = hoveredIndex.value;

    // Subtle backdrop highlight column for hovered session.
    if (idx != null && idx < candles.length) {
      final c = candles[idx];
      final left = x(c.date)!;
      final cx = left + bw / 2;
      canvas
        ..drawRect(
          Rect.fromLTWH(left - x.step * 0.14, 0, x.step, plotHeight),
          Paint()..color = colorScheme.primary.withValues(alpha: 0.08),
        )
        ..drawLine(
          Offset(0, y(c.close)),
          Offset(plotWidth, y(c.close)),
          Paint()
            ..color = colorScheme.outline.withValues(alpha: 0.5)
            ..strokeWidth = 1,
        )
        ..drawLine(
          Offset(cx, 0),
          Offset(cx, plotHeight),
          Paint()
            ..color = colorScheme.outline.withValues(alpha: 0.5)
            ..strokeWidth = 1,
        );
    }

    // Draw OHLC wicks and bodies.
    for (var i = 0; i < candles.length; i++) {
      final c = candles[i];
      final left = x(c.date)!;
      final cx = left + bw / 2;
      final color = c.isUp ? _bullColor : (c.isDown ? _bearColor : _flatColor);
      final top = y(math.max<double>(c.open, c.close));
      final bottom = y(math.min<double>(c.open, c.close));
      final isHovered = idx == i;

      canvas
        ..drawLine(
          Offset(cx, y(c.high)),
          Offset(cx, y(c.low)),
          Paint()
            ..color = color
            ..strokeWidth = isHovered ? 2.0 : 1.35,
        )
        ..drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTRB(
              left,
              top,
              left + bw,
              math.max<double>(top + 1.5, bottom),
            ),
            const Radius.circular(1.2),
          ),
          Paint()..color = color,
        );
    }

    // Optional moving average overlays.
    void drawSma(int period, Color color) {
      final sma = _computeSma(candles, period);
      final smaGen = line<int>()
        ..defined = ((i, _, _) => sma[i] != null)
        ..x = ((i, _, _) => x(candles[i].date)! + bw / 2)
        ..y = ((i, _, _) => y(sma[i] ?? 0))
        ..curve = curveMonotoneX;
      canvas.drawPath(
        smaGen.toUiPath(List<int>.generate(candles.length, (i) => i)),
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8
          ..strokeJoin = StrokeJoin.round,
      );
    }

    if (showSma10) drawSma(10, const Color(0xFF2563EB));
    if (showSma20) drawSma(20, const Color(0xFF9333EA));

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CandlestickPainter oldDelegate) =>
      candles != oldDelegate.candles ||
      showSma10 != oldDelegate.showSma10 ||
      showSma20 != oldDelegate.showSma20 ||
      colorScheme != oldDelegate.colorScheme;
}
