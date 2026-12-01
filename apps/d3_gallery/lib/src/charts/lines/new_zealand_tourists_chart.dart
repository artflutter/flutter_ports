// Original code, not ported from D3: New Zealand tourists, 1921–2018 (@d3/new-zealand-tourists-1921-2018).

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_array_port/flutter_d3_array_port.dart' as d3arr;
import 'package:flutter_d3_axis_port/flutter_d3_axis_port.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:flutter_d3_time_format_port/flutter_d3_time_format_port.dart'
    as d3tfmt;
import 'package:material_ui/material_ui.dart' hide Axis;

final class const _ArrivalMonth(final DateTime date, final double visitors);

List<_ArrivalMonth> _generateArrivals() {
  final rng = math.Random(1921);
  final out = <_ArrivalMonth>[];
  for (var year = 1921; year <= 2018; year++) {
    final t = (year - 1921) / 97.0;
    // Exponential rise from ~900/mo in 1921 to ~320,000/mo in 2018.
    var base = 780.0 * math.pow(395.0, t).toDouble();

    // Historical shocks: Great Depression (1931–1934) and WWII (1940–1946).
    if (year >= 1931 && year <= 1934) {
      base *= 0.64;
    } else if (year >= 1940 && year <= 1945) {
      final depth = year == 1942 || year == 1943 ? 0.24 : 0.42;
      base *= depth;
    } else if (year == 1946) {
      base *= 0.68;
    } else if (year >= 1974 && year <= 1976) {
      base *= 0.92;
    }

    for (var month = 1; month <= 12; month++) {
      // Southern hemisphere summer peak in Dec–Feb, winter trough in Jun.
      final phase = (month - 1) * 2 * math.pi / 12;
      final season = 1.0 + 0.34 * math.cos(phase) + 0.08 * math.cos(phase * 2);
      final noise = 0.94 + rng.nextDouble() * 0.12;
      final value = math.max<double>(120, base * season * noise);
      out.add(_ArrivalMonth(DateTime.utc(year, month), value));
    }
  }
  return out;
}

final List<_ArrivalMonth> _arrivalsData = _generateArrivals();

/// Keeps the first, the lowest, the highest and the last point of each
/// column of [columnWidth] pixels, in x order.
///
/// The polyline through the kept points covers the same pixels as the full
/// one, with at most four points per column.
List<Offset> _decimateColumns(List<Offset> points, double columnWidth) {
  final out = <Offset>[];
  var i = 0;
  while (i < points.length) {
    final column = (points[i].dx / columnWidth).floor();
    var j = i;
    var lo = i;
    var hi = i;
    while (j + 1 < points.length &&
        (points[j + 1].dx / columnWidth).floor() == column) {
      j++;
      if (points[j].dy < points[lo].dy) lo = j;
      if (points[j].dy > points[hi].dy) hi = j;
    }
    final a = math.min(lo, hi);
    final b = math.max(lo, hi);
    out.add(points[i]);
    if (a > i) out.add(points[a]);
    if (b > a) out.add(points[b]);
    if (j > b) out.add(points[j]);
    i = j + 1;
  }
  return out;
}

enum _ScaleMode(final String label) {
  linear('Linear scale'),
  log('Log scale'),
}

/// Live miniature thumbnail for the New Zealand tourists gallery card.
class const NewZealandTouristsThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [NewZealandTouristsThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _NzTouristsThumbPainter(
        strokeColor: const Color(0xFF0284C7),
        axisColor: scheme.outlineVariant,
      ),
    );
  }
}

class _NzTouristsThumbPainter({
  required final Color strokeColor,
  required final Color axisColor,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const pad = 10.0;
    final w = math.max<double>(1, size.width - pad * 2);
    final h = math.max<double>(1, size.height - pad * 2);

    final x = scaleUtc(
      domain: [_arrivalsData.first.date, _arrivalsData.last.date],
      range: [pad, pad + w],
    );
    final ext = d3arr.extentBy<_ArrivalMonth, double>(
      _arrivalsData,
      (d) => d.visitors,
    )!;
    final y = scaleLog(domain: [ext.$1, ext.$2], range: [pad + h, pad]);

    // 1176 months over ~150 px: keep the first, lowest, highest and last
    // point of each pixel column, so the line covers the same pixels with
    // about half the points.
    final points = _decimateColumns([
      for (final d in _arrivalsData) Offset(x(d.date), y(d.visitors)),
    ], 1);
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }

    canvas
      ..drawLine(
        Offset(pad, pad + h),
        Offset(pad + w, pad + h),
        Paint()
          ..color = axisColor
          ..strokeWidth = 1,
      )
      ..drawPath(
        path,
        Paint()
          ..color = strokeColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.25
          ..strokeJoin = StrokeJoin.round,
      );
  }

  @override
  bool shouldRepaint(covariant _NzTouristsThumbPainter oldDelegate) =>
      strokeColor != oldDelegate.strokeColor ||
      axisColor != oldDelegate.axisColor;
}

/// Interactive monthly visitor chart with Linear vs Log scale switcher
/// (`@d3/new-zealand-tourists-1921-2018`).
class const NewZealandTouristsPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [NewZealandTouristsPage].
  this;

  @override
  State<NewZealandTouristsPage> createState() => _NewZealandTouristsPageState();
}

class _NewZealandTouristsPageState() extends State<NewZealandTouristsPage> {
  _ScaleMode _scaleMode = _ScaleMode.log;
  final ValueNotifier<int?> _hoveredIndex = ValueNotifier<int?>(null);
  final AxisPaintCache _axisCache = AxisPaintCache();
  final d3fmt.NumberFormat _countFmt = d3fmt.format(',d');
  final d3tfmt.TimeFormat _dateFmt = d3tfmt.utcFormat('%B %Y');
  final d3arr.Bisector<_ArrivalMonth, DateTime> _bisector = d3arr
      .bisector<_ArrivalMonth, DateTime>((d) => d.date);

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
            'Y-Axis',
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          for (final mode in _ScaleMode.values)
            ChoiceChip(
              label: Text(mode.label),
              selected: _scaleMode == mode,
              onSelected: (_) => setState(() => _scaleMode = mode),
            ),
        ],
      ),
      readout: ValueListenableBuilder<int?>(
        valueListenable: _hoveredIndex,
        builder: (context, idx, _) {
          if (idx == null) {
            return Text(
              'Monthly international visitor arrivals to New Zealand '
              '(1921–2018). Switch between linear and log scales to reveal '
              'early-century growth and wartime drops.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            );
          }
          final pt = _arrivalsData[idx];
          return Row(
            children: [
              Text(
                _dateFmt(pt.date),
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(width: 12),
              Text(
                '${_countFmt(pt.visitors.round())} visitors',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.primary,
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
            const marginLeft = 72.0;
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
              domain: [_arrivalsData.first.date, _arrivalsData.last.date],
              range: [marginLeft, marginLeft + plotW],
            );
            final target = x.invert(local.dx);
            final i = _bisector
                .center(_arrivalsData, target)
                .clamp(0, _arrivalsData.length - 1);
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
                painter: _NzTouristsChartPainter(
                  scaleMode: _scaleMode,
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
          'Built with flutter_d3_scale_port (scaleUtc, scaleLinear, scaleLog), '
          'flutter_d3_axis_port (Axis.time, Axis.linear, Axis.log), '
          'flutter_d3_format_port (format(",d")), flutter_d3_shape_port, and '
          'flutter_d3_array_port (Bisector).',
    );
  }
}

/// The arrivals line of the page as line segments, by plot size and y scale
/// mode. The hover changes no geometry.
final Map<(Size, _ScaleMode), Float32List> _nzSegmentCache = {};

/// The straight segments of the arrivals line, one for each pair of
/// neighbouring months.
Float32List _nzSegments(
  Size plot,
  _ScaleMode mode,
  double Function(_ArrivalMonth) x,
  double Function(_ArrivalMonth) y,
) {
  final key = (plot, mode);
  final cached = _nzSegmentCache[key];
  if (cached != null) return cached;
  if (_nzSegmentCache.length > 4) _nzSegmentCache.clear();
  final data = _arrivalsData;
  final segments = Float32List(math.max(0, data.length - 1) * 4);
  for (var i = 0; i + 1 < data.length; i++) {
    segments
      ..[i * 4] = x(data[i])
      ..[i * 4 + 1] = y(data[i])
      ..[i * 4 + 2] = x(data[i + 1])
      ..[i * 4 + 3] = y(data[i + 1]);
  }
  return _nzSegmentCache[key] = segments;
}

class _NzTouristsChartPainter({
  required final _ScaleMode scaleMode,
  required final ValueNotifier<int?> hoveredIndex,
  required final ColorScheme colorScheme,
  required final AxisPaintCache axisCache,
}) extends CustomPainter {
  this : super(repaint: hoveredIndex);

  static final d3fmt.NumberFormat _yFmt = d3fmt.format(',d');

  @override
  void paint(Canvas canvas, Size size) {
    const marginLeft = 72.0;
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

    final x = scaleUtc(
      domain: [_arrivalsData.first.date, _arrivalsData.last.date],
      range: [0, plotWidth],
    );
    final ext = d3arr.extentBy<_ArrivalMonth, double>(
      _arrivalsData,
      (d) => d.visitors,
    )!;

    final double Function(num) yEval;
    final Axis<num> leftAxis;

    if (scaleMode == _ScaleMode.log) {
      final yLog = scaleLog(
        domain: [100, ext.$2 * 1.15],
        range: [plotHeight, 0],
      );
      yEval = yLog.call;
      leftAxis = Axis.log(AxisOrientation.left, yLog)
        ..tickValues = <num>[100, 300, 1000, 3000, 10000, 30000, 100000, 300000]
        ..tickSizeOuter = 0
        ..tickFormat = _yFmt.call;
    } else {
      final yLin = scaleLinear(
        domain: [0, ext.$2 * 1.05],
        range: [plotHeight, 0],
      )..nice();
      yEval = yLin.call;
      leftAxis = Axis.linear(AxisOrientation.left, yLin)
        ..ticksCount(6)
        ..tickSizeOuter = 0
        ..tickFormat = _yFmt.call;
    }

    final domainColor = colorScheme.onSurface.withValues(alpha: 0.65);
    final gridColor = colorScheme.outlineVariant.withValues(alpha: 0.55);
    final labelStyle = TextStyle(
      color: colorScheme.onSurface.withValues(alpha: 0.8),
      fontSize: 11,
      fontFamily: 'sans-serif',
    );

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

    final lineColor = colorScheme.brightness == Brightness.dark
        ? const Color(0xFF38BDF8)
        : const Color(0xFF0284C7);

    // The line is its straight segments with flat ends in one drawRawPoints
    // call: a stroked path with joins costs far more to render on the web,
    // and at this width the joints do not show. The segments are cached, so
    // a hover repaint builds no geometry.
    canvas
      ..save()
      ..translate(marginLeft, marginTop)
      ..drawRawPoints(
        ui.PointMode.lines,
        _nzSegments(
          Size(plotWidth, plotHeight),
          scaleMode,
          (d) => x(d.date),
          (d) => yEval(d.visitors),
        ),
        Paint()
          ..color = lineColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..strokeCap = StrokeCap.butt,
      );

    final idx = hoveredIndex.value;
    if (idx != null) {
      final pt = _arrivalsData[idx];
      final px = x(pt.date);
      final py = yEval(pt.visitors);
      canvas
        ..drawLine(
          Offset(px, 0),
          Offset(px, plotHeight),
          Paint()
            ..color = colorScheme.outline
            ..strokeWidth = 1,
        )
        ..drawCircle(
          Offset(px, py),
          6,
          Paint()..color = colorScheme.surfaceContainerLowest,
        )
        ..drawCircle(Offset(px, py), 4.2, Paint()..color = colorScheme.primary);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _NzTouristsChartPainter oldDelegate) =>
      scaleMode != oldDelegate.scaleMode ||
      colorScheme != oldDelegate.colorScheme;
}
