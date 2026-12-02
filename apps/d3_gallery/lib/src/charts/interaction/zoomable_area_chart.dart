// Original code, not ported from D3: Zoomable area chart (@d3/zoomable-area-chart).

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_array_port/flutter_d3_array_port.dart' as d3arr;
import 'package:flutter_d3_axis_port/flutter_d3_axis_port.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:flutter_d3_shape_port/flutter_d3_shape_port.dart';
import 'package:flutter_d3_time_format_port/flutter_d3_time_format_port.dart'
    as d3tfmt;
import 'package:flutter_d3_timer_port/flutter_d3_timer_port.dart' as d3t;
import 'package:flutter_d3_zoom_port/flutter_d3_zoom_port.dart';
import 'package:material_ui/material_ui.dart' hide Axis;

final class const _FlightDay(final DateTime date, final double flights);

/// Two years of daily commercial flight counts with realistic weekly cadence,
/// summer peaks, and holiday spikes (modeled after `@d3/zoomable-area-chart`).
final List<_FlightDay> _flightsData = () {
  final start = DateTime.utc(2023);
  final rng = math.Random(2025);
  final list = <_FlightDay>[];
  for (var i = 0; i < 731; i++) {
    final date = start.add(Duration(days: i));
    final dayOfYear = i % 365;
    final seasonal = math.sin((dayOfYear - 80) / 365 * 2 * math.pi) * 2400;
    final trend = i * 2.2;
    final weekdayBoost = switch (date.weekday) {
      DateTime.saturday => -2100.0,
      DateTime.sunday => -650.0,
      DateTime.friday => 1150.0,
      DateTime.thursday => 850.0,
      _ => 250.0,
    };
    final holidayDip =
        (date.month == 11 && date.day >= 22 && date.day <= 25) ||
            (date.month == 12 && date.day == 25)
        ? -3400.0
        : 0.0;
    final noise = (rng.nextDouble() - 0.5) * 1100;
    final value = (18200 + seasonal + trend + weekdayBoost + holidayDip + noise)
        .clamp(11500.0, 26500.0);
    list.add(_FlightDay(date, value));
  }
  return list;
}();

final double _maxFlights = () {
  final ext = d3arr.extentBy<_FlightDay, double>(
    _flightsData,
    (d) => d.flights,
  )!;
  return (ext.$2 / 5000).ceil() * 5000.0;
}();

const double _marginLeft = 58;
const double _marginRight = 22;
const double _marginTop = 22;
const double _marginBottom = 38;

/// Live miniature thumbnail for the Zoomable area chart gallery card.
class const ZoomableAreaChartThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [ZoomableAreaChartThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _ZoomAreaThumbPainter(
        fillColor: scheme.brightness == Brightness.dark
            ? const Color(0xFF60A5FA)
            : const Color(0xFF4682B4),
        axisColor: scheme.outlineVariant,
        devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
      ),
    );
  }
}

class _ZoomAreaThumbPainter({
  required final Color fillColor,
  required final Color axisColor,

  /// The device pixel ratio of the view: the axis line is a hairline whose
  /// alpha keeps the ink of its logical width.
  required final double devicePixelRatio,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const pad = 10.0;
    final w = math.max<double>(1, size.width - pad * 2);
    final h = math.max<double>(1, size.height - pad * 2);

    final sampled = <_FlightDay>[
      for (var i = 0; i < _flightsData.length; i += 4) _flightsData[i],
    ];
    final x = scaleUtc(
      domain: [sampled.first.date, sampled.last.date],
      range: [pad, pad + w],
    );
    final y = scaleLinear(domain: [0, _maxFlights], range: [pad + h, pad]);

    final areaGen = area<_FlightDay>()
      ..x = ((d, _, _) => x(d.date))
      ..y0Const(pad + h)
      ..y1 = ((d, _, _) => y(d.flights));

    canvas
      ..drawPath(
        areaGen.toUiPath(sampled),
        Paint()..color = fillColor.withValues(alpha: 0.72),
      )
      // A hairline (width 0, one device pixel) is the cheapest stroke on the
      // web renderer; the alpha scaled by width * devicePixelRatio keeps the
      // ink of the old 1 logical px stroke.
      ..drawLine(
        Offset(pad, pad + h),
        Offset(pad + w, pad + h),
        Paint()
          ..color = axisColor.withValues(
            alpha: (axisColor.a * devicePixelRatio).clamp(0.0, 1.0),
          )
          ..strokeWidth = 0,
      );
  }

  @override
  bool shouldRepaint(covariant _ZoomAreaThumbPainter oldDelegate) =>
      fillColor != oldDelegate.fillColor ||
      axisColor != oldDelegate.axisColor ||
      devicePixelRatio != oldDelegate.devicePixelRatio;
}

/// Interactive Zoomable area chart (`@d3/zoomable-area-chart`).
class const ZoomableAreaChartPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [ZoomableAreaChartPage].
  this;

  @override
  State<ZoomableAreaChartPage> createState() => _ZoomableAreaChartPageState();
}

class _ZoomableAreaChartPageState()
    extends State<ZoomableAreaChartPage>
    with SingleTickerProviderStateMixin {
  late final D3ZoomController _zoom = D3ZoomController()
    ..scaleExtent = const (1, 24)
    ..duration = 420;
  late final d3t.FlutterTimerClock _clock = d3t.FlutterTimerClock(this);
  final ValueNotifier<int?> _hoveredIndex = ValueNotifier<int?>(null);
  final AxisPaintCache _axisCache = AxisPaintCache();
  final d3arr.Bisector<_FlightDay, DateTime> _bisector = d3arr
      .bisector<_FlightDay, DateTime>((d) => d.date);
  final d3tfmt.TimeFormat _dateFmt = d3tfmt.utcFormat('%b %d, %Y');
  final d3fmt.NumberFormat _numFmt = d3fmt.format(',.0f');

  d3t.TimerClock? _previousClock;
  bool _tickerActive = false;
  Size _lastSize = const Size(680, 440);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final active = TickerMode.valuesOf(context).enabled;
    if (active == _tickerActive) return;
    _tickerActive = active;
    if (active) {
      _previousClock = d3t.setTimerClock(_clock);
    } else {
      _zoom.interrupt();
      if (_previousClock case final prev?) {
        d3t.setTimerClock(prev);
        _previousClock = null;
      }
    }
  }

  @override
  void dispose() {
    _zoom.dispose();
    _hoveredIndex.dispose();
    if (_previousClock case final prev?) {
      d3t.setTimerClock(prev);
      _previousClock = null;
    }
    _clock.dispose();
    super.dispose();
  }

  void _focusSummerPeak() {
    final plotW = math.max<double>(
      40,
      _lastSize.width - _marginLeft - _marginRight,
    );
    const k = 5.0;
    final targetX = _marginLeft + plotW * 0.62;
    final centerX = _marginLeft + plotW * 0.5;
    _zoom.transform(ZoomTransform(k, centerX - targetX * k, 0), animate: true);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final readoutListen = Listenable.merge([_zoom, _hoveredIndex]);

    return GalleryChartScaffold(
      entry: widget.entry,
      controls: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          FilledButton.tonalIcon(
            onPressed: () => _zoom.transform(zoomIdentity, animate: true),
            icon: const Icon(Icons.center_focus_strong, size: 16),
            label: const Text('Reset zoom'),
          ),
          OutlinedButton.icon(
            onPressed: () => _zoom.scaleBy(1.8, animate: true),
            icon: const Icon(Icons.zoom_in, size: 16),
            label: const Text('Zoom in'),
          ),
          OutlinedButton.icon(
            onPressed: () => _zoom.scaleBy(1 / 1.8, animate: true),
            icon: const Icon(Icons.zoom_out, size: 16),
            label: const Text('Zoom out'),
          ),
          OutlinedButton.icon(
            onPressed: _focusSummerPeak,
            icon: const Icon(Icons.wb_sunny_outlined, size: 16),
            label: const Text('Summer peak'),
          ),
        ],
      ),
      readout: ListenableBuilder(
        listenable: readoutListen,
        builder: (context, _) {
          final t = _zoom.value;
          final idx = _hoveredIndex.value;
          if (idx != null) {
            final pt = _flightsData[idx];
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
                  '${_numFmt(pt.flights)} flights/day',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontFamily: 'monospace',
                    color: scheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'k = ${t.k.toStringAsFixed(2)}×',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontFamily: 'monospace',
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            );
          }
          final plotW = math.max<double>(
            40,
            _lastSize.width - _marginLeft - _marginRight,
          );
          final baseX = scaleUtc(
            domain: [_flightsData.first.date, _flightsData.last.date],
            range: [_marginLeft, _marginLeft + plotW],
          );
          final zx = t.rescaleX(baseX);
          return Text(
            'Scroll, pinch, or drag horizontally to zoom · '
            'k = ${t.k.toStringAsFixed(2)}× · '
            '${_dateFmt(zx.domain.first)} – ${_dateFmt(zx.domain.last)}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontFamily: 'monospace',
              color: scheme.onSurfaceVariant,
            ),
          );
        },
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          _lastSize = size;
          final plotW = math.max<double>(
            40,
            size.width - _marginLeft - _marginRight,
          );
          final plotH = math.max<double>(
            40,
            size.height - _marginTop - _marginBottom,
          );
          final extent = (
            (_marginLeft, _marginTop),
            (_marginLeft + plotW, _marginTop + plotH),
          );
          _zoom
            ..extent = extent
            ..translateExtent = extent;

          void updateHover(Offset local) {
            if (local.dx < _marginLeft || local.dx > _marginLeft + plotW) {
              _hoveredIndex.value = null;
              return;
            }
            final baseX = scaleUtc(
              domain: [_flightsData.first.date, _flightsData.last.date],
              range: [_marginLeft, _marginLeft + plotW],
            );
            final zx = _zoom.value.rescaleX(baseX);
            final date = zx.invert(local.dx);
            _hoveredIndex.value = _bisector
                .center(_flightsData, date)
                .clamp(0, _flightsData.length - 1);
          }

          return MouseRegion(
            onHover: (e) => updateHover(e.localPosition),
            onExit: (_) => _hoveredIndex.value = null,
            child: D3ZoomView(
              controller: _zoom,
              autoUpdateExtent: false,
              child: CustomPaint(
                size: size,
                painter: _ZoomableAreaPainter(
                  controller: _zoom,
                  colorScheme: scheme,
                  axisCache: _axisCache,
                ),
                foregroundPainter: _ZoomableAreaHoverPainter(
                  controller: _zoom,
                  hoveredIndex: _hoveredIndex,
                  colorScheme: scheme,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_zoom_port (D3ZoomController, D3ZoomView, '
          'ZoomTransform.rescaleX), flutter_d3_scale_port (scaleUtc, '
          'scaleLinear), flutter_d3_shape_port (area, line), '
          'flutter_d3_axis_port, flutter_d3_array_port (Bisector.center), and '
          'flutter_d3_time_format_port.',
    );
  }
}

class _ZoomableAreaPainter({
  required final D3ZoomController controller,
  required final ColorScheme colorScheme,
  required final AxisPaintCache axisCache,
}) extends CustomPainter {
  this : super(repaint: controller);

  static final d3fmt.NumberFormat _yFmt = d3fmt.format('.2s');

  @override
  void paint(Canvas canvas, Size size) {
    final plotW = math.max<double>(40, size.width - _marginLeft - _marginRight);
    final plotH = math.max<double>(
      40,
      size.height - _marginTop - _marginBottom,
    );

    final baseX = scaleUtc(
      domain: [_flightsData.first.date, _flightsData.last.date],
      range: [_marginLeft, _marginLeft + plotW],
    );
    final zx = controller.value.rescaleX(baseX);
    final y = scaleLinear(
      domain: [0, _maxFlights],
      range: [_marginTop + plotH, _marginTop],
    );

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
      ..tickFormat = _yFmt.call;
    final bottomAxis = Axis.time(AxisOrientation.bottom, zx)
      ..ticksCount(math.max(4, (plotW / 100).floor()))
      ..tickSizeOuter = 0;

    paintAxis(
      canvas,
      leftAxis.layout(),
      origin: const Offset(_marginLeft, 0),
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

    final fillColor = colorScheme.brightness == Brightness.dark
        ? const Color(0xFF60A5FA)
        : const Color(0xFF4682B4);

    // Clipped plot region prevents zoomed curves from overflowing the axes.
    canvas
      ..save()
      ..clipRect(Rect.fromLTWH(_marginLeft, _marginTop, plotW, plotH));

    // The line keeps only the points in view and one point on each side, so
    // a zoomed path stays short; the area closes along the baseline with two
    // points in place of one baseline point per day.
    const left = _marginLeft;
    final right = _marginLeft + plotW;
    final points = <Offset>[];
    var prevX = double.negativeInfinity;
    for (var i = 0; i < _flightsData.length; i++) {
      final d = _flightsData[i];
      final px = zx(d.date);
      final nextX = i + 1 < _flightsData.length
          ? zx(_flightsData[i + 1].date)
          : double.infinity;
      if (nextX >= left && prevX <= right) {
        points.add(Offset(px, y(d.flights)));
      }
      prevX = px;
    }
    if (points.isNotEmpty) {
      // The line is its straight segments with flat ends in one
      // drawRawPoints call: a stroked path with joins costs far more to
      // render on the web. The zoom moves the points each frame, so the
      // segments come from the points of this frame.
      final segments = Float32List(math.max(0, points.length - 1) * 4);
      for (var i = 0; i + 1 < points.length; i++) {
        segments
          ..[i * 4] = points[i].dx
          ..[i * 4 + 1] = points[i].dy
          ..[i * 4 + 2] = points[i + 1].dx
          ..[i * 4 + 3] = points[i + 1].dy;
      }
      // The area is a mesh of one quad for each pair of neighbor points,
      // down to the baseline, with the vertical gradient as vertex colors (a
      // color linear in y over a triangle is exact). A mesh renders far
      // faster on the web than a path fill of the many small zigzags (the
      // measured page: 13 -> 7 ms per frame). It has no anti-aliasing: its
      // only slanted edge is the top, under the line.
      final bottom = _marginTop + plotH;
      final top = fillColor.withValues(alpha: 0.42);
      final base = fillColor.withValues(alpha: 0.06);
      int colorAt(double py) => Color.lerp(
        top,
        base,
        ((py - _marginTop) / plotH).clamp(0.0, 1.0),
      )!.toARGB32();
      final baseColor = colorAt(bottom);
      final positions = Float32List(points.length * 4);
      final colors = Int32List(points.length * 2);
      final indices = Uint16List(math.max(0, points.length - 1) * 6);
      for (var i = 0; i < points.length; i++) {
        final p = points[i];
        positions
          ..[i * 4] = p.dx
          ..[i * 4 + 1] = p.dy
          ..[i * 4 + 2] = p.dx
          ..[i * 4 + 3] = bottom;
        colors
          ..[i * 2] = colorAt(p.dy)
          ..[i * 2 + 1] = baseColor;
      }
      for (var i = 0; i + 1 < points.length; i++) {
        final v = i * 2;
        indices
          ..[i * 6] = v
          ..[i * 6 + 1] = v + 2
          ..[i * 6 + 2] = v + 1
          ..[i * 6 + 3] = v + 2
          ..[i * 6 + 4] = v + 3
          ..[i * 6 + 5] = v + 1;
      }
      canvas
        ..drawVertices(
          ui.Vertices.raw(
            ui.VertexMode.triangles,
            positions,
            colors: colors,
            indices: indices,
          ),
          BlendMode.dst,
          Paint(),
        )
        ..drawRawPoints(
          ui.PointMode.lines,
          segments,
          Paint()
            ..color = fillColor
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6
            ..strokeCap = StrokeCap.butt,
        );
    }

    canvas.restore();

    paintAxis(
      canvas,
      bottomAxis.layout(),
      origin: Offset(0, _marginTop + plotH),
      cache: axisCache,
      style: AxisStyle(domainColor: domainColor, labelStyle: labelStyle),
    );
  }

  @override
  bool shouldRepaint(covariant _ZoomableAreaPainter oldDelegate) =>
      colorScheme != oldDelegate.colorScheme;
}

/// Draws the hover rule and dot over the area, so a hover repaints only
/// this layer.
class _ZoomableAreaHoverPainter({
  required final D3ZoomController controller,
  required final ValueNotifier<int?> hoveredIndex,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  this : super(repaint: Listenable.merge([controller, hoveredIndex]));

  @override
  void paint(Canvas canvas, Size size) {
    final idx = hoveredIndex.value;
    if (idx == null) return;
    final plotW = math.max<double>(40, size.width - _marginLeft - _marginRight);
    final plotH = math.max<double>(
      40,
      size.height - _marginTop - _marginBottom,
    );
    final baseX = scaleUtc(
      domain: [_flightsData.first.date, _flightsData.last.date],
      range: [_marginLeft, _marginLeft + plotW],
    );
    final zx = controller.value.rescaleX(baseX);
    final y = scaleLinear(
      domain: [0, _maxFlights],
      range: [_marginTop + plotH, _marginTop],
    );
    final pt = _flightsData[idx];
    final px = zx(pt.date);
    final py = y(pt.flights);
    if (px < _marginLeft || px > _marginLeft + plotW) return;
    canvas
      ..save()
      ..clipRect(Rect.fromLTWH(_marginLeft, _marginTop, plotW, plotH))
      ..drawLine(
        Offset(px, _marginTop),
        Offset(px, _marginTop + plotH),
        Paint()
          ..color = colorScheme.primary.withValues(alpha: 0.7)
          ..strokeWidth = 1.2,
      )
      ..drawCircle(
        Offset(px, py),
        5.5,
        Paint()..color = colorScheme.surfaceContainerLowest,
      )
      ..drawCircle(Offset(px, py), 3.8, Paint()..color = colorScheme.primary)
      ..restore();
  }

  @override
  bool shouldRepaint(covariant _ZoomableAreaHoverPainter oldDelegate) =>
      colorScheme != oldDelegate.colorScheme;
}
