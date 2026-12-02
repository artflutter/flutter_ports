// Original code, not ported from D3: Ridgeline plot example (@d3/ridgeline-plot).

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_axis_port/flutter_d3_axis_port.dart';
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:flutter_d3_shape_port/flutter_d3_shape_port.dart';
import 'package:material_ui/material_ui.dart' hide Axis;

final class const _CorridorProfile(
  final String name,
  final List<double> values,
  final int peakHour,
  final double peakValue,
);

const List<String> _corridorNames = [
  'US-101 North',
  'I-280 Skyline',
  'I-80 Bay Bridge',
  'I-880 Nimitz',
  'SR-85 Foothill',
  'SR-237 Bayshore',
  'I-680 Sunol',
  'I-580 Altamont',
  'SR-92 San Mateo',
  'SR-84 Dumbarton',
  'SR-17 Los Gatos',
  'SR-24 Caldecott',
  'I-238 Castro',
  'SR-4 Pittsburg',
  'SR-87 Guadalupe',
  'I-380 Airport',
];

const int _ridgeSamples = 72; // Every 20 minutes over 24 hours.

List<_CorridorProfile> _buildCorridorProfiles() {
  final profiles = <_CorridorProfile>[];
  for (var s = 0; s < _corridorNames.length; s++) {
    final amPeak = 7.4 + (s % 5) * 0.35;
    final pmPeak = 16.8 + ((s * 3) % 5) * 0.38;
    final midday = 12.2 + (s % 3) * 0.5;
    final amAmp = 45.0 + (s % 4) * 18.0;
    final pmAmp = 52.0 + ((s + 2) % 4) * 20.0;
    final midAmp = 14.0 + (s % 3) * 7.0;

    final values = <double>[];
    var bestVal = 0.0;
    var bestIdx = 0;
    for (var i = 0; i < _ridgeSamples; i++) {
      final hour = i * 24.0 / (_ridgeSamples - 1);
      final g1 = amAmp * math.exp(-math.pow((hour - amPeak) / 1.75, 2));
      final g2 = pmAmp * math.exp(-math.pow((hour - pmPeak) / 2.1, 2));
      final g3 = midAmp * math.exp(-math.pow((hour - midday) / 3.4, 2));
      final base = 4.0 + 3.0 * math.sin(hour * math.pi / 24);
      final v = base + g1 + g2 + g3;
      values.add(v);
      if (v > bestVal) {
        bestVal = v;
        bestIdx = i;
      }
    }
    final peakHour = (bestIdx * 24 / (_ridgeSamples - 1)).round().clamp(0, 23);
    profiles.add(
      _CorridorProfile(_corridorNames[s], values, peakHour, bestVal),
    );
  }
  return profiles;
}

final List<_CorridorProfile> _corridorProfiles = _buildCorridorProfiles();
final double _ridgeGlobalMax = _corridorProfiles
    .expand((p) => p.values)
    .reduce(math.max);

/// The ridge segments of the page, by plot size and overlap.
final Map<(double, double, double), List<Float32List>> _ridgeSegmentCache =
    <(double, double, double), List<Float32List>>{};

/// The ridge of each corridor as straight segments: each curve is sampled at
/// 1 px, and the segments merge where the curve stays within 0.1 px of a
/// straight line.
List<Float32List> _ridgeSegments(
  (double, double, double) key,
  Line<double> lineGen,
) {
  final cached = _ridgeSegmentCache[key];
  if (cached != null) return cached;
  if (_ridgeSegmentCache.length > 4) _ridgeSegmentCache.clear();
  final result = <Float32List>[];
  for (final profile in _corridorProfiles) {
    final xy = <double>[];
    for (final metric in lineGen.toUiPath(profile.values).computeMetrics()) {
      final steps = math.max(2, metric.length.ceil());
      final points = <double>[];
      for (var k = 0; k <= steps; k++) {
        final p = metric.getTangentForOffset(metric.length * k / steps)!;
        points
          ..add(p.position.dx)
          ..add(p.position.dy);
      }
      final kept = _simplifyPolyline(points, 0.1);
      for (var k = 0; k + 3 < kept.length; k += 2) {
        xy
          ..add(kept[k])
          ..add(kept[k + 1])
          ..add(kept[k + 2])
          ..add(kept[k + 3]);
      }
    }
    result.add(Float32List.fromList(xy));
  }
  return _ridgeSegmentCache[key] = result;
}

/// Closes a ridge line into its filled area down to the baseline `y = 0`.
///
/// `area()` with a constant `y0` traces the baseline with the same curve over
/// collinear points, which is the straight segment from [x1] back to [x0]:
/// the same shape with two segments in place of one curve segment per sample.
Path _ridgeArea(Path ridge, double x0, double x1) => Path.from(ridge)
  ..lineTo(x1, 0)
  ..lineTo(x0, 0)
  ..close();

/// Live miniature thumbnail for the Ridgeline plot gallery card.
class const RidgelinePlotThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [RidgelinePlotThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _RidgelineThumbnailPainter(
        fillColor: scheme.surfaceContainerHighest,
        strokeColor: scheme.onSurface.withValues(alpha: 0.78),
        devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
      ),
    );
  }
}

class _RidgelineThumbnailPainter({
  required final Color fillColor,
  required final Color strokeColor,

  /// The device pixel ratio of the view, for the alpha of the hairlines.
  required final double devicePixelRatio,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const padX = 10.0;
    const padTop = 20.0;
    const padBottom = 8.0;
    final yBand = scaleBand<String>(
      domain: _corridorNames,
      range: [padTop, size.height - padBottom],
    );
    final x = scaleLinear(
      domain: [0, _ridgeSamples - 1],
      range: [padX, size.width - padX],
    );
    final z = scaleLinear(
      domain: [0, _ridgeGlobalMax],
      range: [0, -5.5 * yBand.step],
    );

    // Straight segments: the B-spline costs raster time and its smoothing is
    // invisible at thumbnail size.
    final lineGen = line<double>()
      ..x = ((_, i, _) => x(i))
      ..y = ((v, _, _) => z(v))
      ..curve = curveLinear;

    final fillPaint = Paint()..color = fillColor;
    // A hairline (width 0, one device pixel) is the cheapest stroke on the
    // web renderer; the alpha scaled by width * devicePixelRatio keeps the
    // ink of the old 1 logical px stroke.
    final strokePaint = Paint()
      ..color = strokeColor.withValues(
        alpha: (strokeColor.a * devicePixelRatio).clamp(0.0, 1.0),
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0;

    for (final profile in _corridorProfiles) {
      final baseline = yBand(profile.name)! + yBand.bandwidth;
      final ridge = lineGen.toUiPath(profile.values);
      canvas
        ..save()
        ..translate(0, baseline)
        ..drawPath(_ridgeArea(ridge, x(0), x(_ridgeSamples - 1)), fillPaint)
        ..drawPath(ridge, strokePaint)
        ..restore();
    }
  }

  @override
  bool shouldRepaint(covariant _RidgelineThumbnailPainter oldDelegate) =>
      fillColor != oldDelegate.fillColor ||
      strokeColor != oldDelegate.strokeColor ||
      devicePixelRatio != oldDelegate.devicePixelRatio;
}

/// Interactive overlapping Ridgeline / Joy plot (`@d3/ridgeline-plot`).
class const RidgelinePlotPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [RidgelinePlotPage].
  this;

  @override
  State<RidgelinePlotPage> createState() => _RidgelinePlotPageState();
}

class _RidgelinePlotPageState() extends State<RidgelinePlotPage> {
  double _overlap = 6.5;
  bool _colorByIndex = false;
  final ValueNotifier<int?> _hoveredRow = ValueNotifier<int?>(null);
  final AxisPaintCache _axisCache = AxisPaintCache();

  @override
  void dispose() {
    _hoveredRow.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 520,
      controls: Wrap(
        spacing: 12,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Overlap ${_overlap.toStringAsFixed(1)}×',
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              SizedBox(
                width: 170,
                child: Slider(
                  value: _overlap,
                  min: 1.5,
                  max: 11,
                  divisions: 19,
                  onChanged: (v) => setState(() => _overlap = v),
                ),
              ),
            ],
          ),
          FilterChip(
            label: const Text('Color by corridor'),
            selected: _colorByIndex,
            onSelected: (v) => setState(() => _colorByIndex = v),
          ),
        ],
      ),
      readout: ValueListenableBuilder<int?>(
        valueListenable: _hoveredRow,
        builder: (context, rowIdx, _) {
          if (rowIdx == null) {
            return Text(
              'Hover any corridor row to highlight its 24-hour traffic density '
              'ridge and peak hour.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            );
          }
          final p = _corridorProfiles[rowIdx];
          final hourStr = '${p.peakHour.toString().padLeft(2, '0')}:00';
          return Wrap(
            spacing: 14,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                p.name,
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              Text(
                'Peak ${p.peakValue.toStringAsFixed(0)} veh/min at $hourStr',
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
            const marginTop = 58.0;
            const marginBottom = 36.0;
            final plotH = math.max<double>(
              1,
              size.height - marginTop - marginBottom,
            );
            if (local.dy < marginTop || local.dy > marginTop + plotH) {
              _hoveredRow.value = null;
              return;
            }
            final idx =
                ((local.dy - marginTop) / plotH * _corridorProfiles.length)
                    .floor()
                    .clamp(0, _corridorProfiles.length - 1);
            _hoveredRow.value = idx;
          }

          return MouseRegion(
            onHover: (e) => updateHover(e.localPosition),
            onExit: (_) => _hoveredRow.value = null,
            child: GestureDetector(
              onPanUpdate: (d) => updateHover(d.localPosition),
              onTapDown: (d) => updateHover(d.localPosition),
              child: CustomPaint(
                size: size,
                painter: _RidgelinePlotPainter(
                  overlap: _overlap,
                  colorByIndex: _colorByIndex,
                  hoveredRow: _hoveredRow,
                  colorScheme: scheme,
                  axisCache: _axisCache,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_scale_port (scaleBand, scaleLinear), '
          'flutter_d3_shape_port (line, curveBasis), '
          'flutter_d3_scale_chromatic_port (interpolateViridis), and '
          'flutter_d3_axis_port.',
    );
  }
}

class _RidgelinePlotPainter({
  required final double overlap,
  required final bool colorByIndex,
  required final ValueNotifier<int?> hoveredRow,
  required final ColorScheme colorScheme,
  required final AxisPaintCache axisCache,
}) extends CustomPainter {
  this : super(repaint: hoveredRow);

  static final Color Function(double) _viridis = interpolateViridis
      .toUiColorInterpolator();

  @override
  void paint(Canvas canvas, Size size) {
    const marginLeft = 112.0;
    const marginRight = 24.0;
    const marginTop = 58.0;
    const marginBottom = 36.0;

    final plotWidth = math.max<double>(
      40,
      size.width - marginLeft - marginRight,
    );
    final plotHeight = math.max<double>(
      40,
      size.height - marginTop - marginBottom,
    );

    final x = scaleLinear(domain: [0, 24], range: [0, plotWidth]);
    final yBand = scaleBand<String>(
      domain: _corridorNames,
      range: [0, plotHeight],
    );
    final z = scaleLinear(
      domain: [0, _ridgeGlobalMax],
      range: [0, -overlap * yBand.step],
    );

    final domainColor = colorScheme.onSurface.withValues(alpha: 0.65);
    final labelStyle = TextStyle(
      color: colorScheme.onSurface.withValues(alpha: 0.8),
      fontSize: 11,
      fontFamily: 'sans-serif',
    );

    final leftAxis = Axis.band<String>(AxisOrientation.left, yBand)
      ..tickSize = 0
      ..tickPadding = 8;
    final bottomAxis = Axis.linear(AxisOrientation.bottom, x)
      ..ticksCount(6)
      ..tickSizeOuter = 0
      ..tickFormat = (v) => '${v.round().toString().padLeft(2, '0')}:00';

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
      ),
    );

    final lineGen = line<double>()
      ..x = ((_, i, _) => x(i * 24.0 / (_ridgeSamples - 1)))
      ..y = ((v, _, _) => z(v))
      ..curve = curveBasis;

    // Each ridge as straight segments with flat ends in one drawRawPoints
    // call: a stroked curve with joins costs more to render on the web (the
    // measured page: 14.2 -> 12.4 ms per frame). The segments depend on the
    // plot size and the overlap only, so a hover repaint reuses them.
    final ridgeSegments = _ridgeSegments((
      plotWidth,
      plotHeight,
      overlap,
    ), lineGen);

    final hovered = hoveredRow.value;
    final neutralFill = colorScheme.brightness == Brightness.dark
        ? colorScheme.surfaceContainerHigh
        : const Color(0xFFE2E8F0);

    canvas
      ..save()
      ..translate(marginLeft, marginTop);

    for (var i = 0; i < _corridorProfiles.length; i++) {
      final profile = _corridorProfiles[i];
      final baseline = yBand(profile.name)! + yBand.bandwidth;
      final isHovered = hovered == i;
      final dimmed = hovered != null && !isHovered;

      final baseFill = colorByIndex
          ? _viridis(i / (_corridorProfiles.length - 1)).withValues(alpha: 0.65)
          : neutralFill;
      final fillColor = isHovered
          ? colorScheme.primary.withValues(alpha: 0.78)
          : dimmed
          ? baseFill.withValues(alpha: 0.35)
          : baseFill;
      final strokeColor = isHovered
          ? colorScheme.primary
          : colorScheme.onSurface.withValues(alpha: dimmed ? 0.25 : 0.78);

      final ridge = lineGen.toUiPath(profile.values);
      canvas
        ..save()
        ..translate(0, baseline)
        ..drawPath(_ridgeArea(ridge, x(0), x(24)), Paint()..color = fillColor)
        ..drawRawPoints(
          ui.PointMode.lines,
          ridgeSegments[i],
          Paint()
            ..color = strokeColor
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.butt
            ..strokeWidth = isHovered ? 2.0 : 1.1,
        )
        ..restore();
    }

    canvas.restore();

    paintAxis(
      canvas,
      bottomAxis.layout(),
      origin: Offset(marginLeft, marginTop + plotHeight),
      cache: axisCache,
      style: AxisStyle(domainColor: domainColor, labelStyle: labelStyle),
    );
  }

  @override
  bool shouldRepaint(covariant _RidgelinePlotPainter oldDelegate) =>
      overlap != oldDelegate.overlap ||
      colorByIndex != oldDelegate.colorByIndex ||
      colorScheme != oldDelegate.colorScheme;
}

/// Removes the points of the polyline [xy] (x, y pairs) that lie within
/// [tolerance] of the straight line that replaces them.
List<double> _simplifyPolyline(List<double> xy, double tolerance) {
  final n = xy.length ~/ 2;
  if (n < 3) return xy;
  final out = <double>[xy[0], xy[1]];
  final limit = tolerance * tolerance;
  var a = 0;
  var e = 2;
  while (e < n) {
    final ax = xy[2 * a];
    final ay = xy[2 * a + 1];
    final dx = xy[2 * e] - ax;
    final dy = xy[2 * e + 1] - ay;
    final length2 = dx * dx + dy * dy;
    var fits = e - a <= 64;
    for (var k = a + 1; fits && k < e; k++) {
      final px = xy[2 * k] - ax;
      final py = xy[2 * k + 1] - ay;
      final t = length2 == 0
          ? 0.0
          : ((px * dx + py * dy) / length2).clamp(0.0, 1.0);
      final qx = px - t * dx;
      final qy = py - t * dy;
      fits = qx * qx + qy * qy <= limit;
    }
    if (fits) {
      e++;
    } else {
      a = e - 1;
      out
        ..add(xy[2 * a])
        ..add(xy[2 * a + 1]);
      e = a + 2;
    }
  }
  return out
    ..add(xy[2 * n - 2])
    ..add(xy[2 * n - 1]);
}
