// Original code, not ported from D3: Moving average chart (@d3/moving-average).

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

final class const _DailyCount(final DateTime date, final int count);

final class const _AveragePoint(
  final DateTime date,
  final int dailyCount,
  final double movingAverage,
);

const int _totalDays = 365 * 6;
final DateTime _startDate = DateTime.utc(2014);

/// Synthetic daily incident timestamps (Chicago homicide seasonal profile),
/// aggregated into daily counts using `d3-array` [d3arr.bin].
final List<_DailyCount> _dailySeries = () {
  final lcg = d3rand.randomLcg(0.314159);
  final eventDays = <double>[];
  for (var day = 0; day < _totalDays; day++) {
    final yearFrac = (day % 365) / 365.0;
    // Strong summer peak (July–August) and winter trough (January–February).
    final seasonal = 0.62 * math.sin(2 * math.pi * (yearFrac - 0.27));
    // Realistic 2016–2017 spike characteristic of the Chicago dataset.
    final yearIndex = day / 365.0;
    final surge = 1.05 * math.exp(-math.pow((yearIndex - 2.65) / 0.85, 2));
    // Slight weekend elevation.
    final dow = (day + 3) % 7;
    final weekend = (dow == 5 || dow == 6) ? 0.35 : 0.0;
    final lambda = math.max<double>(0.35, 1.45 + seasonal + surge + weekend);
    final count = d3rand.randomPoisson.source(lcg)(lambda)();
    for (var k = 0; k < count; k++) {
      eventDays.add(day + lcg() * 0.99);
    }
  }

  final thresholds = [for (var d = 1; d < _totalDays; d++) d.toDouble()];
  final binner = d3arr.bin<double>()
    ..domainConst(0, _totalDays)
    ..thresholdsValuesConst(thresholds);
  final bins = binner(eventDays);

  return [
    for (var i = 0; i < bins.length; i++)
      _DailyCount(_startDate.add(Duration(days: i)), bins[i].length),
  ];
}();

/// Computes the causal [window]-day rolling mean matching `@d3/moving-average`.
List<_AveragePoint> _computeMovingAverage(int window) {
  final n = _dailySeries.length;
  final out = <_AveragePoint>[];
  var sum = 0.0;
  for (var i = 0; i < n; i++) {
    final c = _dailySeries[i].count;
    sum += c;
    if (i >= window) {
      sum -= _dailySeries[i - window].count;
    }
    final avg = i + 1 >= window ? sum / window : double.nan;
    out.add(_AveragePoint(_dailySeries[i].date, c, avg));
  }
  return out;
}

const List<int> _windowPresets = [7, 14, 30, 60, 90];

/// Live miniature thumbnail for the Moving average gallery card.
class const MovingAverageThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [MovingAverageThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _MovingAverageThumbPainter(
        strokeColor: scheme.brightness == Brightness.dark
            ? const Color(0xFF60A5FA)
            : const Color(0xFF4682B4),
        axisColor: scheme.outlineVariant,
      ),
    );
  }
}

class _MovingAverageThumbPainter({
  required final Color strokeColor,
  required final Color axisColor,
}) extends CustomPainter {
  static final List<_AveragePoint> _avg30 = _computeMovingAverage(30);

  @override
  void paint(Canvas canvas, Size size) {
    const pad = 10.0;
    final w = math.max<double>(1, size.width - pad * 2);
    final h = math.max<double>(1, size.height - pad * 2);

    final x = scaleUtc(
      domain: [_avg30.first.date, _avg30.last.date],
      range: [pad, pad + w],
    );
    var maxY = 0.0;
    for (final p in _avg30) {
      if (p.movingAverage.isFinite && p.movingAverage > maxY) {
        maxY = p.movingAverage;
      }
    }
    final y = scaleLinear(domain: [0, maxY * 1.08], range: [pad + h, pad]);

    final areaGen = area<_AveragePoint>()
      ..defined = ((d, _, _) => d.movingAverage.isFinite)
      ..x = ((d, _, _) => x(d.date))
      ..y0Const(pad + h)
      ..y1 = ((d, _, _) => y(d.movingAverage));

    final lineGen = line<_AveragePoint>()
      ..defined = ((d, _, _) => d.movingAverage.isFinite)
      ..x = ((d, _, _) => x(d.date))
      ..y = ((d, _, _) => y(d.movingAverage));

    canvas
      ..drawPath(
        areaGen.toUiPath(_avg30),
        Paint()..color = strokeColor.withValues(alpha: 0.28),
      )
      ..drawPath(
        lineGen.toUiPath(_avg30),
        Paint()
          ..color = strokeColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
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
  bool shouldRepaint(covariant _MovingAverageThumbPainter oldDelegate) =>
      strokeColor != oldDelegate.strokeColor ||
      axisColor != oldDelegate.axisColor;
}

/// Interactive Moving average visualization (`@d3/moving-average`).
class const MovingAveragePage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [MovingAveragePage].
  this;

  @override
  State<MovingAveragePage> createState() => _MovingAveragePageState();
}

class _MovingAveragePageState() extends State<MovingAveragePage> {
  int _window = 30;
  bool _showDailyCounts = true;
  late List<_AveragePoint> _series = _computeMovingAverage(_window);
  final ValueNotifier<int?> _hoveredIndex = ValueNotifier<int?>(null);
  final AxisPaintCache _axisCache = AxisPaintCache();
  final d3fmt.NumberFormat _avgFmt = d3fmt.format('.2f');
  final d3tfmt.TimeFormat _dateFmt = d3tfmt.utcFormat('%b %d, %Y');
  final d3arr.Bisector<_AveragePoint, DateTime> _bisector = d3arr
      .bisector<_AveragePoint, DateTime>((d) => d.date);

  @override
  void dispose() {
    _hoveredIndex.dispose();
    super.dispose();
  }

  void _setWindow(int next) {
    if (next == _window) return;
    setState(() {
      _window = next;
      _series = _computeMovingAverage(_window);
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
          Text(
            'Window N',
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          for (final n in _windowPresets)
            ChoiceChip(
              label: Text('${n}d'),
              selected: _window == n,
              onSelected: (_) => _setWindow(n),
            ),
          SizedBox(
            width: 140,
            child: Slider(
              value: _window.toDouble(),
              min: 3,
              max: 120,
              divisions: 117,
              onChanged: (v) => _setWindow(v.round()),
            ),
          ),
          Text(
            '$_window days',
            style: theme.textTheme.labelMedium?.copyWith(
              fontFamily: 'monospace',
              fontWeight: FontWeight.w600,
            ),
          ),
          FilterChip(
            label: const Text('Daily counts'),
            selected: _showDailyCounts,
            onSelected: (v) => setState(() => _showDailyCounts = v),
          ),
        ],
      ),
      readout: ValueListenableBuilder<int?>(
        valueListenable: _hoveredIndex,
        builder: (context, idx, _) {
          if (idx == null) {
            return Text(
              'Move pointer across the timeline to inspect daily binned '
              'incidents and the $_window-day rolling average.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            );
          }
          final pt = _series[idx];
          final avgText = pt.movingAverage.isFinite
              ? '${_avgFmt(pt.movingAverage)} / day'
              : 'warm-up (< $_window days)';
          return Wrap(
            spacing: 16,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                _dateFmt(pt.date),
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '$_window-day avg: $avgText',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'Daily count: ${pt.dailyCount}',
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
            const marginLeft = 52.0;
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
              domain: [_series.first.date, _series.last.date],
              range: [marginLeft, marginLeft + plotW],
            );
            final target = x.invert(local.dx);
            final idx = _bisector
                .center(_series, target)
                .clamp(0, _series.length - 1);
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
                painter: _MovingAveragePainter(
                  series: _series,
                  window: _window,
                  showDailyCounts: _showDailyCounts,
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
          'Built with flutter_d3_array_port (bin daily timestamps & Bisector), '
          'flutter_d3_scale_port (scaleUtc, scaleLinear), '
          'flutter_d3_shape_port (area & line with defined mask during window '
          'warm-up), flutter_d3_axis_port, and flutter_d3_random_port.',
    );
  }
}

class _MovingAveragePainter({
  required final List<_AveragePoint> series,
  required final int window,
  required final bool showDailyCounts,
  required final ValueNotifier<int?> hoveredIndex,
  required final ColorScheme colorScheme,
  required final AxisPaintCache axisCache,
}) extends CustomPainter {
  this : super(repaint: hoveredIndex);

  @override
  void paint(Canvas canvas, Size size) {
    const marginLeft = 52.0;
    const marginRight = 22.0;
    const marginTop = 28.0;
    const marginBottom = 36.0;

    final plotW = math.max<double>(40, size.width - marginLeft - marginRight);
    final plotH = math.max<double>(40, size.height - marginTop - marginBottom);

    final x = scaleUtc(
      domain: [series.first.date, series.last.date],
      range: [0, plotW],
    );

    var maxAvg = 0.0;
    var maxDaily = 0.0;
    for (final p in series) {
      if (p.movingAverage.isFinite && p.movingAverage > maxAvg) {
        maxAvg = p.movingAverage;
      }
      if (p.dailyCount > maxDaily) {
        maxDaily = p.dailyCount.toDouble();
      }
    }
    final upperY = showDailyCounts
        ? math.max<double>(maxAvg * 1.15, maxDaily * 0.65)
        : maxAvg * 1.12;
    final y = scaleLinear(domain: [0, upperY], range: [plotH, 0])..nice();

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

    // Axis title.
    TextPainter(
        text: TextSpan(
          text: '↑ Incidents per day ($window-day moving average)',
          style: labelStyle.copyWith(fontWeight: FontWeight.w600),
        ),
        textDirection: TextDirection.ltr,
      )
      ..layout()
      ..paint(canvas, const Offset(marginLeft, 6));

    final isDark = colorScheme.brightness == Brightness.dark;
    final primaryColor = isDark
        ? const Color(0xFF60A5FA)
        : const Color(0xFF3B75A9);

    canvas
      ..save()
      ..translate(marginLeft, marginTop)
      ..clipRect(Rect.fromLTWH(0, 0, plotW, plotH));

    if (showDailyCounts) {
      final tickPaint = Paint()
        ..color = colorScheme.onSurface.withValues(alpha: isDark ? 0.14 : 0.12)
        ..strokeWidth = math.max<double>(0.8, plotW / series.length);
      for (final p in series) {
        if (p.dailyCount == 0) continue;
        final px = x(p.date);
        final py = y(p.dailyCount.toDouble()).clamp(0.0, plotH);
        canvas.drawLine(Offset(px, plotH), Offset(px, py), tickPaint);
      }
    }

    final areaGen = area<_AveragePoint>()
      ..defined = ((d, _, _) => d.movingAverage.isFinite)
      ..x = ((d, _, _) => x(d.date))
      ..y0Const(plotH)
      ..y1 = ((d, _, _) => y(d.movingAverage));

    final lineGen = line<_AveragePoint>()
      ..defined = ((d, _, _) => d.movingAverage.isFinite)
      ..x = ((d, _, _) => x(d.date))
      ..y = ((d, _, _) => y(d.movingAverage));

    canvas
      ..drawPath(
        areaGen.toUiPath(series),
        Paint()..color = primaryColor.withValues(alpha: isDark ? 0.32 : 0.28),
      )
      ..drawPath(
        lineGen.toUiPath(series),
        Paint()
          ..color = primaryColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0
          ..strokeJoin = StrokeJoin.round,
      );

    final idx = hoveredIndex.value;
    if (idx != null) {
      final pt = series[idx];
      final px = x(pt.date);
      canvas.drawLine(
        Offset(px, 0),
        Offset(px, plotH),
        Paint()
          ..color = colorScheme.outline
          ..strokeWidth = 1,
      );
      if (pt.movingAverage.isFinite) {
        final py = y(pt.movingAverage);
        canvas
          ..drawCircle(
            Offset(px, py),
            6,
            Paint()..color = colorScheme.surfaceContainerLowest,
          )
          ..drawCircle(Offset(px, py), 4.2, Paint()..color = primaryColor);
      }
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _MovingAveragePainter oldDelegate) =>
      series != oldDelegate.series ||
      window != oldDelegate.window ||
      showDailyCounts != oldDelegate.showDailyCounts ||
      colorScheme != oldDelegate.colorScheme;
}
