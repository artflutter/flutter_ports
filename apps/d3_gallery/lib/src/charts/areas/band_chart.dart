// Original code, not ported from D3: Band chart example (@d3/band-chart/2).

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_array_port/flutter_d3_array_port.dart' as d3arr;
import 'package:flutter_d3_axis_port/flutter_d3_axis_port.dart';
import 'package:flutter_d3_path_port/flutter_d3_path_port.dart' as d3p;
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:flutter_d3_shape_port/flutter_d3_shape_port.dart';
import 'package:flutter_d3_time_format_port/flutter_d3_time_format_port.dart'
    as d3tfmt;
import 'package:material_ui/material_ui.dart' hide Axis;

final class const _TempRange(
  final DateTime date,
  final double low,
  final double high,
) {
  double get mean => (low + high) * 0.5;
}

List<_TempRange> _buildDailyRanges() {
  final start = DateTime.utc(2024);
  final rng = math.Random(901);
  final rows = <_TempRange>[];
  var weather = 0.0;
  for (var d = 0; d < 365; d++) {
    final rad = (d - 18) / 365 * 2 * math.pi;
    final seasonal = 59.0 - 15.5 * math.cos(rad);
    weather = weather * 0.78 + (rng.nextDouble() - 0.5) * 8.5;
    final spread = 11.0 + 5.5 * math.sin(rad - 0.4) + rng.nextDouble() * 8.0;
    final mid = seasonal + weather;
    final low = (mid - spread * 0.5).clamp(24.0, 82.0);
    final high = (mid + spread * 0.5).clamp(low + 4.0, 102.0);
    rows.add(_TempRange(start.add(Duration(days: d)), low, high));
  }
  return rows;
}

final List<_TempRange> _dailyRanges = _buildDailyRanges();

enum _BandCurveMode(final String label, final CurveFactory factory) {
  step('Step', curveStep),
  linear('Linear', curveLinear),
  monotoneX('Monotone X', curveMonotoneX),
}

/// Live miniature thumbnail for the Band chart gallery card.
class const BandChartThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [BandChartThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _BandThumbnailPainter(
        fillColor: const Color(0xFF4682B4),
        axisColor: scheme.outlineVariant,
      ),
    );
  }
}

class _BandThumbnailPainter({
  required final Color fillColor,
  required final Color axisColor,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const pad = 10.0;
    final w = math.max<double>(1, size.width - pad * 2);
    final h = math.max<double>(1, size.height - pad * 2);

    final x = scaleUtc(
      domain: [_dailyRanges.first.date, _dailyRanges.last.date],
      range: [pad, pad + w],
    );
    final y = scaleLinear(domain: [20, 104], range: [pad + h, pad]);

    final bandGen = area<_TempRange>()
      ..x = ((d, _, _) => x(d.date))
      ..y0 = ((d, _, _) => y(d.low))
      ..y1 = ((d, _, _) => y(d.high))
      ..curve = curveStep;

    canvas
      ..drawPath(
        bandGen.toUiPath(_dailyRanges),
        Paint()..color = fillColor.withValues(alpha: 0.78),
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
  bool shouldRepaint(covariant _BandThumbnailPainter oldDelegate) =>
      fillColor != oldDelegate.fillColor || axisColor != oldDelegate.axisColor;
}

/// Interactive daily low–high temperature Band chart (`@d3/band-chart/2`).
class const BandChartPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [BandChartPage].
  this;

  @override
  State<BandChartPage> createState() => _BandChartPageState();
}

class _BandChartPageState() extends State<BandChartPage> {
  _BandCurveMode _curveMode = _BandCurveMode.step;
  bool _showAverageLine = true;
  final ValueNotifier<int?> _hoveredIndex = ValueNotifier<int?>(null);
  final AxisPaintCache _axisCache = AxisPaintCache();
  final d3tfmt.TimeFormat _dateFmt = d3tfmt.utcFormat('%b %d');
  final d3arr.Bisector<_TempRange, DateTime> _bisector = d3arr
      .bisector<_TempRange, DateTime>((d) => d.date);

  @override
  void dispose() {
    _hoveredIndex.dispose();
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
            'Curve',
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          for (final mode in _BandCurveMode.values)
            ChoiceChip(
              label: Text(mode.label),
              selected: _curveMode == mode,
              onSelected: (_) => setState(() => _curveMode = mode),
            ),
          const SizedBox(width: 8),
          FilterChip(
            label: const Text('Average line'),
            selected: _showAverageLine,
            onSelected: (v) => setState(() => _showAverageLine = v),
          ),
        ],
      ),
      readout: ValueListenableBuilder<int?>(
        valueListenable: _hoveredIndex,
        builder: (context, idx, _) {
          if (idx == null) {
            return Text(
              'Move pointer across the year to bisect daily low–high '
              'temperature ranges and diurnal spread.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            );
          }
          final pt = _dailyRanges[idx];
          final spread = pt.high - pt.low;
          return Wrap(
            spacing: 14,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                _dateFmt(pt.date),
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              Text(
                'Low ${pt.low.toStringAsFixed(1)}°F',
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(fontFamily: 'monospace', color: scheme.primary),
              ),
              Text(
                'High ${pt.high.toStringAsFixed(1)}°F',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.error,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'Avg ${pt.mean.toStringAsFixed(1)}°F  '
                '(Spread ${spread.toStringAsFixed(1)}°F)',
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
          void updateHover(Offset local) {
            const marginLeft = 52.0;
            const marginRight = 24.0;
            final plotW = math.max<double>(
              1,
              size.width - marginLeft - marginRight,
            );
            if (local.dx < marginLeft || local.dx > marginLeft + plotW) {
              _hoveredIndex.value = null;
              return;
            }
            final x = scaleUtc(
              domain: [_dailyRanges.first.date, _dailyRanges.last.date],
              range: [marginLeft, marginLeft + plotW],
            );
            final target = x.invert(local.dx);
            final i = _bisector
                .center(_dailyRanges, target)
                .clamp(0, _dailyRanges.length - 1);
            _hoveredIndex.value = i;
          }

          return MouseRegion(
            onHover: (e) => updateHover(e.localPosition),
            onExit: (_) => _hoveredIndex.value = null,
            child: GestureDetector(
              onPanUpdate: (d) => updateHover(d.localPosition),
              onTapDown: (d) => updateHover(d.localPosition),
              child: CustomPaint(
                size: size,
                painter: _BandChartPainter(
                  curveFactory: _curveMode.factory,
                  showAverageLine: _showAverageLine,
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
          'Built with flutter_d3_shape_port (area with y0 = low and '
          'y1 = high, optional mean line), flutter_d3_scale_port, '
          'flutter_d3_axis_port, and flutter_d3_array_port Bisector.',
    );
  }
}

/// Records the commands of a d3 line as straight segments for
/// `drawRawPoints`: a straight command keeps its ends, and a cubic curve is
/// cut into pieces of about 3 px.
final class _SegmentSink() implements d3p.CanvasPath {
  final List<double> _out = <double>[];
  double _x0 = 0;
  double _y0 = 0;
  double _x = 0;
  double _y = 0;

  /// The recorded segments, four values each.
  Float32List toSegments() => Float32List.fromList(_out);

  void _add(double x, double y) {
    _out
      ..add(_x)
      ..add(_y)
      ..add(x)
      ..add(y);
    _x = x;
    _y = y;
  }

  @override
  void moveTo(double x, double y) {
    _x0 = _x = x;
    _y0 = _y = y;
  }

  @override
  void closePath() => _add(_x0, _y0);

  @override
  void lineTo(double x, double y) => _add(x, y);

  @override
  void quadraticCurveTo(double x1, double y1, double x, double y) =>
      bezierCurveTo(
        _x + (x1 - _x) * 2 / 3,
        _y + (y1 - _y) * 2 / 3,
        x + (x1 - x) * 2 / 3,
        y + (y1 - y) * 2 / 3,
        x,
        y,
      );

  @override
  void bezierCurveTo(
    double x1,
    double y1,
    double x2,
    double y2,
    double x,
    double y,
  ) {
    final sx = _x;
    final sy = _y;
    final hull =
        math.sqrt((x1 - sx) * (x1 - sx) + (y1 - sy) * (y1 - sy)) +
        math.sqrt((x2 - x1) * (x2 - x1) + (y2 - y1) * (y2 - y1)) +
        math.sqrt((x - x2) * (x - x2) + (y - y2) * (y - y2));
    final n = math.max(1, (hull / 3).ceil());
    for (var k = 1; k <= n; k++) {
      final t = k / n;
      final u = 1 - t;
      final a = u * u * u;
      final b = 3 * u * u * t;
      final c = 3 * u * t * t;
      final d = t * t * t;
      _add(a * sx + b * x1 + c * x2 + d * x, a * sy + b * y1 + c * y2 + d * y);
    }
  }

  @override
  void arcTo(double x1, double y1, double x2, double y2, double r) =>
      throw UnsupportedError('A line generator draws no arcTo.');

  @override
  void arc(
    double x,
    double y,
    double r,
    double a0,
    double a1, [
    bool ccw = false,
  ]) => throw UnsupportedError('A line generator draws no arc.');

  @override
  void rect(double x, double y, double w, double h) =>
      throw UnsupportedError('A line generator draws no rect.');
}

/// The mean line of the page as segments, by plot size and curve. The hover
/// changes neither, so a hover repaint builds no segments.
final Map<(Size, CurveFactory), Float32List> _meanSegmentCache =
    <(Size, CurveFactory), Float32List>{};

Float32List _meanSegments(
  Size plot,
  CurveFactory curve,
  Line<_TempRange> meanLine,
) {
  final key = (plot, curve);
  final cached = _meanSegmentCache[key];
  if (cached != null) return cached;
  if (_meanSegmentCache.length > 8) _meanSegmentCache.clear();
  final sink = _SegmentSink();
  meanLine
    ..context = sink
    ..call(_dailyRanges);
  return _meanSegmentCache[key] = sink.toSegments();
}

class _BandChartPainter({
  required final CurveFactory curveFactory,
  required final bool showAverageLine,
  required final ValueNotifier<int?> hoveredIndex,
  required final ColorScheme colorScheme,
  required final AxisPaintCache axisCache,
}) extends CustomPainter {
  this : super(repaint: hoveredIndex);

  @override
  void paint(Canvas canvas, Size size) {
    const marginLeft = 52.0;
    const marginRight = 24.0;
    const marginTop = 22.0;
    const marginBottom = 38.0;

    final plotWidth = math.max<double>(
      40,
      size.width - marginLeft - marginRight,
    );
    final plotHeight = math.max<double>(
      40,
      size.height - marginTop - marginBottom,
    );

    final x = scaleUtc(
      domain: [_dailyRanges.first.date, _dailyRanges.last.date],
      range: [0, plotWidth],
    );
    final y = scaleLinear(domain: [20, 104], range: [plotHeight, 0])..nice();

    final domainColor = colorScheme.onSurface.withValues(alpha: 0.65);
    final gridColor = colorScheme.outlineVariant.withValues(alpha: 0.55);
    final labelStyle = TextStyle(
      color: colorScheme.onSurface.withValues(alpha: 0.8),
      fontSize: 11,
      fontFamily: 'sans-serif',
    );

    final leftAxis = Axis.linear(AxisOrientation.left, y)
      ..ticksCount(6)
      ..tickSizeOuter = 0
      ..tickFormat = (v) => '${v.round()}°F';
    final bottomAxis = Axis.time(AxisOrientation.bottom, x)
      ..ticksCount(math.max(4, (plotWidth / 95).floor()))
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

    final bandColor = colorScheme.brightness == Brightness.dark
        ? const Color(0xFF60A5FA)
        : const Color(0xFF4682B4);

    canvas
      ..save()
      ..translate(marginLeft, marginTop);

    final bandGen = area<_TempRange>()
      ..x = ((d, _, _) => x(d.date))
      ..y0 = ((d, _, _) => y(d.low))
      ..y1 = ((d, _, _) => y(d.high))
      ..curve = curveFactory;

    canvas.drawPath(
      bandGen.toUiPath(_dailyRanges),
      Paint()..color = bandColor.withValues(alpha: 0.68),
    );

    if (showAverageLine) {
      // The mean line as straight segments with flat ends in one
      // drawRawPoints call: a stroked path with joins costs far more to
      // render on the web. Curves are cut into pieces of about 3 px.
      final meanLine = line<_TempRange>()
        ..x = ((d, _, _) => x(d.date))
        ..y = ((d, _, _) => y(d.mean))
        ..curve = curveFactory;
      canvas.drawRawPoints(
        ui.PointMode.lines,
        _meanSegments(Size(plotWidth, plotHeight), curveFactory, meanLine),
        Paint()
          ..color = colorScheme.onSurface.withValues(alpha: 0.85)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..strokeCap = StrokeCap.butt,
      );
    }

    final idx = hoveredIndex.value;
    if (idx != null) {
      final pt = _dailyRanges[idx];
      final px = x(pt.date);
      final pyLow = y(pt.low);
      final pyHigh = y(pt.high);
      canvas
        ..drawLine(
          Offset(px, 0),
          Offset(px, plotHeight),
          Paint()
            ..color = colorScheme.outline
            ..strokeWidth = 1,
        )
        ..drawLine(
          Offset(px, pyHigh),
          Offset(px, pyLow),
          Paint()
            ..color = colorScheme.onSurface
            ..strokeWidth = 2.6,
        )
        ..drawCircle(Offset(px, pyHigh), 4, Paint()..color = colorScheme.error)
        ..drawCircle(
          Offset(px, pyLow),
          4,
          Paint()..color = colorScheme.primary,
        );
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _BandChartPainter oldDelegate) =>
      curveFactory != oldDelegate.curveFactory ||
      showAverageLine != oldDelegate.showAverageLine ||
      colorScheme != oldDelegate.colorScheme;
}
