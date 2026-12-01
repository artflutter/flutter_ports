// Original code, not ported from D3: Pannable area chart (@d3/pannable-chart).

import 'dart:math' as math;
import 'dart:ui' show PointerDeviceKind;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_array_port/flutter_d3_array_port.dart' as d3arr;
import 'package:flutter_d3_axis_port/flutter_d3_axis_port.dart' as d3ax;
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:flutter_d3_shape_port/flutter_d3_shape_port.dart';
import 'package:flutter_d3_time_format_port/flutter_d3_time_format_port.dart'
    as d3tfmt;
import 'package:material_ui/material_ui.dart';

final class const _DailyBar(final DateTime date, final double close);

/// Five-year daily equity series (~1,250 trading days) for horizontal panning.
final List<_DailyBar> _dailyStock = () {
  final start = DateTime.utc(2019, 1, 2);
  final rng = math.Random(108);
  var price = 42.0;
  final pts = <_DailyBar>[];
  var dayOffset = 0;
  for (var i = 0; i < 1260; i++) {
    final date = start.add(Duration(days: dayOffset));
    dayOffset += date.weekday == DateTime.friday ? 3 : 1;
    const trend = 0.0011;
    final regime = i >= 285 && i <= 310
        ? -0.011
        : i >= 740 && i <= 880
        ? -0.0018
        : 0.0004;
    final wave = math.sin(i * 0.035) * 0.004;
    final shock = (rng.nextDouble() - 0.495) * 0.032;
    if (i > 0) {
      price = (price * math.exp(trend + regime + wave + shock)).clamp(
        34.0,
        245.0,
      );
    }
    pts.add(_DailyBar(date, price));
  }
  return pts;
}();

final double _stockMax = () {
  final ext = d3arr.extentBy<_DailyBar, double>(_dailyStock, (d) => d.close)!;
  return (ext.$2 / 25).ceil() * 25.0;
}();

const double _yAxisWidth = 56;
const double _marginTop = 22;
const double _marginBottom = 38;
const double _marginRight = 24;

/// Live miniature thumbnail for the Pannable chart gallery card.
class const PannableChartThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [PannableChartThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _PannableThumbPainter(
        color: scheme.brightness == Brightness.dark
            ? const Color(0xFF60A5FA)
            : const Color(0xFF4682B4),
        axisColor: scheme.outlineVariant,
      ),
    );
  }
}

class _PannableThumbPainter({
  required final Color color,
  required final Color axisColor,
}) extends CustomPainter {
  static final List<_DailyBar> _slice = _dailyStock.sublist(
    (_dailyStock.length * 0.55).round(),
  );

  /// The first, lowest, highest and last point of each [columnWidth] wide
  /// column of the x-sorted [points], in order.
  static List<Offset> _decimateColumns(
    List<Offset> points,
    double columnWidth,
  ) {
    final out = <Offset>[];
    var i = 0;
    while (i < points.length) {
      final column = (points[i].dx / columnWidth).floor();
      final first = points[i];
      var lo = first;
      var hi = first;
      var last = first;
      var loAt = i;
      var hiAt = i;
      var j = i + 1;
      while (j < points.length &&
          (points[j].dx / columnWidth).floor() == column) {
        final p = points[j];
        if (p.dy < lo.dy) {
          lo = p;
          loAt = j;
        }
        if (p.dy > hi.dy) {
          hi = p;
          hiAt = j;
        }
        last = p;
        j++;
      }
      out.add(first);
      final (a, b) = loAt <= hiAt ? (lo, hi) : (hi, lo);
      if (!identical(a, first)) out.add(a);
      if (!identical(b, first) && !identical(b, last)) out.add(b);
      if (!identical(last, first) && !identical(last, a)) out.add(last);
      i = j;
    }
    return out;
  }

  @override
  void paint(Canvas canvas, Size size) {
    const pad = 10.0;
    final w = math.max<double>(1, size.width - pad * 2);
    final h = math.max<double>(1, size.height - pad * 2);

    // Show the trailing 45% window to evoke a panned wide series.
    final x = scaleUtc(
      domain: [_slice.first.date, _slice.last.date],
      range: [pad, pad + w],
    );
    final y = scaleLinear(domain: [0, _stockMax], range: [pad + h, pad]);

    // About 4 days per logical pixel: keep the first, lowest, highest and
    // last point of each 2 px column.
    final pts = _decimateColumns([
      for (final d in _slice) Offset(x(d.date), y(d.close)),
    ], 2);
    final linePath = Path()..addPolygon(pts, false);
    final areaPath = Path()
      ..addPolygon(pts, false)
      ..lineTo(pts.last.dx, pad + h)
      ..lineTo(pts.first.dx, pad + h)
      ..close();

    canvas
      ..drawPath(areaPath, Paint()..color = color.withValues(alpha: 0.25))
      ..drawPath(
        linePath,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      )
      // Pinned left axis line indicator.
      ..drawLine(
        const Offset(pad, pad),
        Offset(pad, pad + h),
        Paint()
          ..color = axisColor
          ..strokeWidth = 1.6,
      );
  }

  @override
  bool shouldRepaint(covariant _PannableThumbPainter oldDelegate) =>
      color != oldDelegate.color || axisColor != oldDelegate.axisColor;
}

/// Interactive Pannable area chart (`@d3/pannable-chart`).
class const PannableChartPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [PannableChartPage].
  this;

  @override
  State<PannableChartPage> createState() => _PannableChartPageState();
}

class _PannableChartPageState() extends State<PannableChartPage> {
  final ScrollController _scrollController = ScrollController();
  final ValueNotifier<int?> _hoveredIndex = ValueNotifier<int?>(null);
  final ValueNotifier<double> _scrollOffset = ValueNotifier<double>(0);
  final d3ax.AxisPaintCache _yAxisCache = d3ax.AxisPaintCache();
  final d3ax.AxisPaintCache _xAxisCache = d3ax.AxisPaintCache();

  double _spanMultiplier = 4;
  double _lastViewportW = 600;

  final d3arr.Bisector<_DailyBar, DateTime> _bisector = d3arr
      .bisector<_DailyBar, DateTime>((d) => d.date);
  final d3tfmt.TimeFormat _dateFmt = d3tfmt.utcFormat('%b %d, %Y');
  final d3fmt.NumberFormat _priceFmt = d3fmt.format(r'$,.2f');

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (_scrollController.hasClients) {
        _scrollOffset.value = _scrollController.offset;
      }
    });
    // Start scrolled to the most recent dates, matching @d3/pannable-chart.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _hoveredIndex.dispose();
    _scrollOffset.dispose();
    super.dispose();
  }

  void _jumpTo(double target) {
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(
      target.clamp(0.0, _scrollController.position.maxScrollExtent),
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final readoutListen = Listenable.merge([_hoveredIndex, _scrollOffset]);

    return GalleryChartScaffold(
      entry: widget.entry,
      controls: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'Canvas span',
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          for (final mult in const <double>[2, 4, 6])
            ChoiceChip(
              label: Text('${mult.round()}×'),
              selected: _spanMultiplier == mult,
              onSelected: (_) => setState(() => _spanMultiplier = mult),
            ),
          OutlinedButton.icon(
            onPressed: () => _jumpTo(0),
            icon: const Icon(Icons.first_page, size: 16),
            label: const Text('Start'),
          ),
          OutlinedButton.icon(
            onPressed: () => _jumpTo(double.infinity),
            icon: const Icon(Icons.last_page, size: 16),
            label: const Text('Latest'),
          ),
        ],
      ),
      readout: ListenableBuilder(
        listenable: readoutListen,
        builder: (context, _) {
          final plotW = math.max<double>(400, _lastViewportW * _spanMultiplier);
          final x = scaleUtc(
            domain: [_dailyStock.first.date, _dailyStock.last.date],
            range: [0, plotW],
          );
          final leftDate = x.invert(_scrollOffset.value.clamp(0.0, plotW));
          final rightDate = x.invert(
            (_scrollOffset.value + _lastViewportW).clamp(0.0, plotW),
          );
          final idx = _hoveredIndex.value;
          if (idx != null) {
            final pt = _dailyStock[idx];
            return Wrap(
              spacing: 12,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  _dateFmt(pt.date),
                  style: Theme.of(context).textTheme.labelLarge
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                Text(
                  'Close ${_priceFmt(pt.close)}',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.w700,
                    color: scheme.primary,
                  ),
                ),
                Text(
                  'Window: ${_dateFmt(leftDate)} – ${_dateFmt(rightDate)}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontFamily: 'monospace',
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            );
          }
          return Text(
            'Scroll or drag horizontally to pan · '
            'Window: ${_dateFmt(leftDate)} – ${_dateFmt(rightDate)} '
            '(${_dailyStock.length} trading days)',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontFamily: 'monospace',
              color: scheme.onSurfaceVariant,
            ),
          );
        },
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          final viewH = constraints.maxHeight;
          final scrollViewportW = math.max<double>(
            120,
            constraints.maxWidth - _yAxisWidth,
          );
          _lastViewportW = scrollViewportW;
          final totalPlotW = math.max<double>(
            scrollViewportW * 1.5,
            scrollViewportW * _spanMultiplier,
          );
          final canvasW = totalPlotW + _marginRight;

          void updateHover(Offset local) {
            if (local.dx < 0 || local.dx > totalPlotW) {
              _hoveredIndex.value = null;
              return;
            }
            final x = scaleUtc(
              domain: [_dailyStock.first.date, _dailyStock.last.date],
              range: [0, totalPlotW],
            );
            final target = x.invert(local.dx);
            final i = _bisector
                .center(_dailyStock, target)
                .clamp(0, _dailyStock.length - 1);
            _hoveredIndex.value = i;
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Pinned left Y-axis stays fixed while the chart pans
              // horizontally.
              SizedBox(
                width: _yAxisWidth,
                child: CustomPaint(
                  painter: _PinnedYAxisPainter(
                    colorScheme: scheme,
                    axisCache: _yAxisCache,
                  ),
                ),
              ),
              Expanded(
                child: ScrollConfiguration(
                  behavior: ScrollConfiguration.of(context).copyWith(
                    dragDevices: const {
                      PointerDeviceKind.touch,
                      PointerDeviceKind.mouse,
                      PointerDeviceKind.trackpad,
                    },
                  ),
                  child: Scrollbar(
                    controller: _scrollController,
                    thumbVisibility: true,
                    child: SingleChildScrollView(
                      controller: _scrollController,
                      scrollDirection: Axis.horizontal,
                      child: MouseRegion(
                        cursor: SystemMouseCursors.grab,
                        onHover: (e) => updateHover(e.localPosition),
                        onExit: (_) => _hoveredIndex.value = null,
                        child: GestureDetector(
                          onTapDown: (d) => updateHover(d.localPosition),
                          child: SizedBox(
                            width: canvasW,
                            height: viewH,
                            child: CustomPaint(
                              painter: _PannableBodyPainter(
                                totalPlotW: totalPlotW,
                                hoveredIndex: _hoveredIndex,
                                colorScheme: scheme,
                                axisCache: _xAxisCache,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
      notes:
          'Built with a pinned Y-axis alongside a horizontally scrollable '
          'canvas powered by flutter_d3_scale_port (scaleUtc, scaleLinear), '
          'flutter_d3_shape_port (area, line), flutter_d3_axis_port, '
          'flutter_d3_array_port (Bisector.center), and '
          'flutter_d3_time_format_port.',
    );
  }
}

class _PinnedYAxisPainter({
  required final ColorScheme colorScheme,
  required final d3ax.AxisPaintCache axisCache,
}) extends CustomPainter {
  static final d3fmt.NumberFormat _yFmt = d3fmt.format(r'$,.0f');

  @override
  void paint(Canvas canvas, Size size) {
    final plotH = math.max<double>(
      40,
      size.height - _marginTop - _marginBottom,
    );
    final y = scaleLinear(domain: [0, _stockMax], range: [plotH, 0]);
    final leftAxis = d3ax.Axis.linear(d3ax.AxisOrientation.left, y)
      ..ticksCount(6)
      ..tickSizeOuter = 0
      ..tickFormat = _yFmt.call;

    d3ax.paintAxis(
      canvas,
      leftAxis.layout(),
      origin: Offset(size.width - 1, _marginTop),
      cache: axisCache,
      style: d3ax.AxisStyle(
        domainColor: colorScheme.outlineVariant,
        labelStyle: TextStyle(
          color: colorScheme.onSurface.withValues(alpha: 0.8),
          fontSize: 11,
          fontFamily: 'sans-serif',
        ),
      ),
    );
  }

  @override
  bool shouldRepaint(covariant _PinnedYAxisPainter oldDelegate) =>
      colorScheme != oldDelegate.colorScheme;
}

class _PannableBodyPainter({
  required final double totalPlotW,
  required final ValueNotifier<int?> hoveredIndex,
  required final ColorScheme colorScheme,
  required final d3ax.AxisPaintCache axisCache,
}) extends CustomPainter {
  this : super(repaint: hoveredIndex);

  @override
  void paint(Canvas canvas, Size size) {
    final plotH = math.max<double>(
      40,
      size.height - _marginTop - _marginBottom,
    );
    final x = scaleUtc(
      domain: [_dailyStock.first.date, _dailyStock.last.date],
      range: [0, totalPlotW],
    );
    final y = scaleLinear(domain: [0, _stockMax], range: [plotH, 0]);

    // Horizontal grid lines spanning the full scrollable width.
    final gridPaint = Paint()
      ..color = colorScheme.outlineVariant.withValues(alpha: 0.45)
      ..strokeWidth = 0.8;
    for (final tick in y.ticks(6)) {
      final ty = _marginTop + y(tick);
      canvas.drawLine(Offset(0, ty), Offset(totalPlotW, ty), gridPaint);
    }

    final fillColor = colorScheme.brightness == Brightness.dark
        ? const Color(0xFF60A5FA)
        : const Color(0xFF4682B4);

    canvas
      ..save()
      ..translate(0, _marginTop);

    final areaGen = area<_DailyBar>()
      ..x = ((d, _, _) => x(d.date))
      ..y0Const(plotH)
      ..y1 = ((d, _, _) => y(d.close));

    final lineGen = line<_DailyBar>()
      ..x = ((d, _, _) => x(d.date))
      ..y = ((d, _, _) => y(d.close));

    canvas
      ..drawPath(
        areaGen.toUiPath(_dailyStock),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              fillColor.withValues(alpha: 0.34),
              fillColor.withValues(alpha: 0.04),
            ],
          ).createShader(Rect.fromLTWH(0, 0, totalPlotW, plotH)),
      )
      ..drawPath(
        lineGen.toUiPath(_dailyStock),
        Paint()
          ..color = fillColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8
          ..strokeJoin = StrokeJoin.round,
      );

    final idx = hoveredIndex.value;
    if (idx != null) {
      final pt = _dailyStock[idx];
      final px = x(pt.date);
      final py = y(pt.close);
      canvas
        ..drawLine(
          Offset(px, 0),
          Offset(px, plotH),
          Paint()
            ..color = colorScheme.primary.withValues(alpha: 0.7)
            ..strokeWidth = 1.2,
        )
        ..drawCircle(
          Offset(px, py),
          5.5,
          Paint()..color = colorScheme.surfaceContainerLowest,
        )
        ..drawCircle(Offset(px, py), 3.8, Paint()..color = colorScheme.primary);
    }

    canvas.restore();

    final bottomAxis = d3ax.Axis.time(d3ax.AxisOrientation.bottom, x)
      ..ticksCount(math.max(8, (totalPlotW / 120).floor()))
      ..tickSizeOuter = 0;

    d3ax.paintAxis(
      canvas,
      bottomAxis.layout(),
      origin: Offset(0, _marginTop + plotH),
      cache: axisCache,
      style: d3ax.AxisStyle(
        domainColor: colorScheme.onSurface.withValues(alpha: 0.65),
        labelStyle: TextStyle(
          color: colorScheme.onSurface.withValues(alpha: 0.8),
          fontSize: 11,
          fontFamily: 'sans-serif',
        ),
      ),
    );
  }

  @override
  bool shouldRepaint(covariant _PannableBodyPainter oldDelegate) =>
      totalPlotW != oldDelegate.totalPlotW ||
      colorScheme != oldDelegate.colorScheme;
}
