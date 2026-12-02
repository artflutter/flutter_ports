// Original code, not ported from D3: Sea ice extent, 1978–2017 (@d3/sea-ice-extent-1978-2017).

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_axis_port/flutter_d3_axis_port.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:flutter_d3_shape_port/flutter_d3_shape_port.dart';
import 'package:flutter_d3_time_format_port/flutter_d3_time_format_port.dart'
    as d3tfmt;
import 'package:material_ui/material_ui.dart' hide Axis;

final class const _IcePoint(final DateTime dayOfYear, final double extent);

final class const _IceYear(final int year, final List<_IcePoint> points);

const int _firstYear = 1978;
const int _lastYear = 2017;

List<_IceYear> _generateSeaIceSeries() {
  final rng = math.Random(1978);
  final years = <_IceYear>[];
  final baseDate = DateTime.utc(2000);

  for (var year = _firstYear; year <= _lastYear; year++) {
    final progress = (year - _firstYear) / (_lastYear - _firstYear);
    // Long-term decline stronger at the September minimum than March maximum.
    final winterMax = 16.05 - progress * 1.45 + (rng.nextDouble() - 0.5) * 0.55;
    var summerMin = 7.45 - progress * 3.1 + (rng.nextDouble() - 0.5) * 0.85;
    if (year == 2012) summerMin = 3.41;
    if (year == 2007) summerMin = 4.17;

    final mid = (winterMax + summerMin) / 2;
    final amp = (winterMax - summerMin) / 2;
    var weather = 0.0;
    final points = <_IcePoint>[];

    // Sample every 5 days (74 samples across the canonical year).
    for (var day = 0; day <= 365; day += 5) {
      final doy = math.min(day, 365);
      // Peak around day 70 (mid-March), trough around day 255 (mid-September).
      final angle = (doy - 70) * 2 * math.pi / 365;
      final harmonic = math.cos(angle) - 0.09 * math.sin(angle * 2);
      weather = weather * 0.72 + (rng.nextDouble() - 0.5) * 0.24;
      final extent = (mid + amp * harmonic + weather).clamp(2.8, 17.0);
      points.add(_IcePoint(baseDate.add(Duration(days: doy)), extent));
    }
    years.add(_IceYear(year, points));
  }
  return years;
}

final List<_IceYear> _seaIceYears = _generateSeaIceSeries();

enum _IcePalette(final String label) {
  spectral('Spectral'),
  turbo('Turbo'),
}

Color Function(double) _iceColorInterpolator(_IcePalette palette) =>
    switch (palette) {
      _IcePalette.spectral => (
        t,
      ) => interpolateSpectral.toUiColorInterpolator()((1 - t).clamp(0.0, 1.0)),
      _IcePalette.turbo => interpolateTurbo.toUiColorInterpolator(),
    };

/// Live miniature thumbnail for the Sea ice extent gallery card.
class const SeaIceExtentThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [SeaIceExtentThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _SeaIceThumbPainter(
        axisColor: scheme.outlineVariant,
        devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
      ),
    );
  }
}

class _SeaIceThumbPainter({
  required final Color axisColor,

  /// The device pixel ratio of the view: the strokes are hairlines whose
  /// alpha keeps the ink of their logical width.
  required final double devicePixelRatio,
}) extends CustomPainter {
  static final Color Function(double) _spectral = interpolateSpectral
      .toUiColorInterpolator();

  @override
  void paint(Canvas canvas, Size size) {
    const pad = 10.0;
    final w = math.max<double>(1, size.width - pad * 2);
    final h = math.max<double>(1, size.height - pad * 2);

    final x = scaleUtc(
      domain: [DateTime.utc(2000), DateTime.utc(2000, 12, 31)],
      range: [pad, pad + w],
    );
    final y = scaleLinear(domain: [0, 17.5], range: [pad + h, pad]);
    final color = scaleSequential<Color>(
      (t) => _spectral((1 - t).clamp(0.0, 1.0)),
      domain: [_firstYear, _lastYear],
    );

    final lineGen = line<_IcePoint>()
      ..x = ((d, _, _) => x(d.dayOfYear))
      ..y = ((d, _, _) => y(d.extent))
      // Straight segments: the cubic curve costs raster time and its
      // smoothing is invisible at thumbnail size.
      ..curve = curveLinear;

    // The strokes are hairlines (width 0, one device pixel), the cheapest
    // stroke on the web renderer; the alpha scaled by width * devicePixelRatio
    // keeps the ink of the old 1 and 0.9 logical px strokes.
    canvas.drawLine(
      Offset(pad, pad + h),
      Offset(pad + w, pad + h),
      Paint()
        ..color = axisColor.withValues(
          alpha: (axisColor.a * devicePixelRatio).clamp(0.0, 1.0),
        )
        ..strokeWidth = 0,
    );

    final lineAlpha = (0.65 * 0.9 * devicePixelRatio).clamp(0.0, 1.0);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0;
    // Four years share one path and the color of their middle year: ten
    // strokes in place of forty, with no visible change at thumbnail size.
    const yearsPerPath = 4;
    for (var g = 0; g < _seaIceYears.length; g += yearsPerPath) {
      final end = math.min(g + yearsPerPath, _seaIceYears.length);
      final path = Path();
      for (var i = g; i < end; i++) {
        path.addPath(lineGen.toUiPath(_seaIceYears[i].points), Offset.zero);
      }
      final midYear = (_seaIceYears[g].year + _seaIceYears[end - 1].year) / 2;
      stroke.color = color(midYear).withValues(alpha: lineAlpha);
      canvas.drawPath(path, stroke);
    }
  }

  @override
  bool shouldRepaint(covariant _SeaIceThumbPainter oldDelegate) =>
      axisColor != oldDelegate.axisColor ||
      devicePixelRatio != oldDelegate.devicePixelRatio;
}

/// Interactive Arctic sea ice extent seasonal overlay chart
/// (`@d3/sea-ice-extent-1978-2017`).
class const SeaIceExtentPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [SeaIceExtentPage].
  this;

  @override
  State<SeaIceExtentPage> createState() => _SeaIceExtentPageState();
}

final class const _IceHover(final int yearIndex, final int pointIndex);

class _SeaIceExtentPageState() extends State<SeaIceExtentPage> {
  _IcePalette _palette = _IcePalette.spectral;
  int? _pinnedYear;
  final ValueNotifier<_IceHover?> _hover = ValueNotifier<_IceHover?>(null);
  final AxisPaintCache _axisCache = AxisPaintCache();
  final d3fmt.NumberFormat _extFmt = d3fmt.format('.2f');
  final d3tfmt.TimeFormat _dayFmt = d3tfmt.utcFormat('%b %d');

  @override
  void dispose() {
    _hover.dispose();
    super.dispose();
  }

  _IceHover? _hitTest(Offset local, Size size) {
    const marginLeft = 56.0;
    const marginRight = 44.0;
    const marginTop = 24.0;
    const marginBottom = 38.0;
    final plotW = math.max<double>(40, size.width - marginLeft - marginRight);
    final plotH = math.max<double>(40, size.height - marginTop - marginBottom);

    if (local.dx < marginLeft ||
        local.dx > marginLeft + plotW ||
        local.dy < marginTop ||
        local.dy > marginTop + plotH) {
      return null;
    }

    final x = scaleUtc(
      domain: [DateTime.utc(2000), DateTime.utc(2000, 12, 31)],
      range: [marginLeft, marginLeft + plotW],
    );
    final y = scaleLinear(
      domain: [0, 17.5],
      range: [marginTop + plotH, marginTop],
    );

    final targetDate = x.invert(local.dx);
    final dayOfYear = targetDate.difference(DateTime.utc(2000)).inDays;
    final ptIdx = (dayOfYear / 5).round().clamp(
      0,
      _seaIceYears.first.points.length - 1,
    );

    if (_pinnedYear != null) {
      final yIdx = _pinnedYear! - _firstYear;
      return _IceHover(yIdx, ptIdx);
    }

    var bestYearIdx = 0;
    var bestDy = double.infinity;
    for (var yi = 0; yi < _seaIceYears.length; yi++) {
      final py = y(_seaIceYears[yi].points[ptIdx].extent);
      final dy = (local.dy - py).abs();
      if (dy < bestDy) {
        bestDy = dy;
        bestYearIdx = yi;
      }
    }
    return bestDy < 28 ? _IceHover(bestYearIdx, ptIdx) : null;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colorScale = scaleSequential<Color>(
      _iceColorInterpolator(_palette),
      domain: [_firstYear, _lastYear],
    )..clamp = true;

    return GalleryChartScaffold(
      entry: widget.entry,
      controls: Wrap(
        spacing: 10,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'Palette',
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          for (final p in _IcePalette.values)
            ChoiceChip(
              label: Text(p.label),
              selected: _palette == p,
              onSelected: (_) => setState(() => _palette = p),
            ),
          const SizedBox(width: 8),
          ChoiceChip(
            label: const Text('All years'),
            selected: _pinnedYear == null,
            onSelected: (_) => setState(() => _pinnedYear = null),
          ),
          Text(
            _pinnedYear == null ? 'Focus year' : 'Year $_pinnedYear',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              fontFamily: 'monospace',
              fontWeight: FontWeight.w600,
              color: _pinnedYear == null
                  ? scheme.onSurfaceVariant
                  : colorScale(_pinnedYear!),
            ),
          ),
          SizedBox(
            width: 210,
            child: Slider(
              value: (_pinnedYear ?? _lastYear).toDouble(),
              min: _firstYear.toDouble(),
              max: _lastYear.toDouble(),
              divisions: _lastYear - _firstYear,
              onChanged: (v) => setState(() => _pinnedYear = v.round()),
            ),
          ),
        ],
      ),
      readout: ValueListenableBuilder<_IceHover?>(
        valueListenable: _hover,
        builder: (context, hovered, _) {
          if (hovered == null) {
            return Text(
              'Arctic sea ice extent (million km²) for 40 seasonal cycles '
              '1978–2017. Scrub the year slider or hover any curve.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            );
          }
          final series = _seaIceYears[hovered.yearIndex];
          final pt = series.points[hovered.pointIndex];
          final swatch = colorScale(series.year);
          return Wrap(
            spacing: 12,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                width: 11,
                height: 11,
                decoration: BoxDecoration(
                  color: swatch,
                  shape: BoxShape.circle,
                ),
              ),
              Text(
                '${_dayFmt(pt.dayOfYear)}, ${series.year}',
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              Text(
                '${_extFmt(pt.extent)} million km²',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  color: swatch,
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
          return MouseRegion(
            onHover: (e) => _hover.value = _hitTest(e.localPosition, size),
            onExit: (_) => _hover.value = null,
            child: GestureDetector(
              onPanUpdate: (d) =>
                  _hover.value = _hitTest(d.localPosition, size),
              onTapDown: (d) => _hover.value = _hitTest(d.localPosition, size),
              child: CustomPaint(
                size: size,
                painter: _SeaIceChartPainter(
                  palette: _palette,
                  pinnedYear: _pinnedYear,
                  hover: _hover,
                  colorScheme: scheme,
                  axisCache: _axisCache,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_scale_port (scaleUtc across a canonical year, '
          'scaleLinear, scaleSequential), flutter_d3_scale_chromatic_port '
          '(interpolateSpectral, interpolateTurbo), flutter_d3_shape_port, '
          'and flutter_d3_axis_port.',
    );
  }
}

/// The year curves of the page as straight line segments, by plot size. Each
/// curve is sampled at 1 px, and the segments merge where the curve stays
/// within 0.1 px of a straight line: fewer segments render faster on the web
/// with the same look. They depend on the size only: the hover and the
/// palette change colors.
/// The outline pieces of each year curve, by plot size and stroke width.
final Map<(Size, double), List<List<Path>>> _iceOutlineCache =
    <(Size, double), List<List<Path>>>{};

List<List<Path>> _iceOutlines(
  Size plot,
  double width,
  Line<_IcePoint> lineGen,
) {
  final key = (plot, width);
  final cached = _iceOutlineCache[key];
  if (cached != null) return cached;
  if (_iceOutlineCache.length > 4) _iceOutlineCache.clear();
  final result = <List<Path>>[];
  for (final segments in _iceSegments(plot, lineGen)) {
    final pieces = <Path>[];
    var part = <double>[];
    var x0 = 0.0;
    var y0 = 0.0;
    for (var k = 0; k < segments.length; k += 4) {
      if (part.isEmpty) {
        x0 = segments[k];
        y0 = segments[k + 1];
        part
          ..add(x0)
          ..add(y0);
      }
      final x1 = segments[k + 2];
      final y1 = segments[k + 3];
      part
        ..add(x1)
        ..add(y1);
      if (math.max((x1 - x0).abs(), (y1 - y0).abs()) >= 24 ||
          k + 4 >= segments.length) {
        final piece = Path();
        _addStrokeOutline(piece, part, width);
        pieces.add(piece);
        part = <double>[];
      }
    }
    result.add(pieces);
  }
  return _iceOutlineCache[key] = result;
}

final Map<Size, List<Float32List>> _iceSegmentCache =
    <Size, List<Float32List>>{};

List<Float32List> _iceSegments(Size plot, Line<_IcePoint> lineGen) {
  final cached = _iceSegmentCache[plot];
  if (cached != null) return cached;
  if (_iceSegmentCache.length > 4) _iceSegmentCache.clear();
  final result = <Float32List>[];
  for (final series in _seaIceYears) {
    final points = <double>[];
    for (final metric in lineGen.toUiPath(series.points).computeMetrics()) {
      final n = math.max(2, metric.length.ceil());
      for (var k = 0; k <= n; k++) {
        final p = metric.getTangentForOffset(metric.length * k / n)!.position;
        points
          ..add(p.dx)
          ..add(p.dy);
      }
    }
    final kept = _simplifyPolyline(points, 0.1);
    final segments = Float32List(math.max(0, kept.length ~/ 2 - 1) * 4);
    for (var k = 0, j = 0; j < segments.length; k += 2, j += 4) {
      segments
        ..[j] = kept[k]
        ..[j + 1] = kept[k + 1]
        ..[j + 2] = kept[k + 2]
        ..[j + 3] = kept[k + 3];
    }
    result.add(segments);
  }
  return _iceSegmentCache[plot] = result;
}

class _SeaIceChartPainter({
  required final _IcePalette palette,
  required final int? pinnedYear,
  required final ValueNotifier<_IceHover?> hover,
  required final ColorScheme colorScheme,
  required final AxisPaintCache axisCache,
}) extends CustomPainter {
  this : super(repaint: hover);

  static final d3tfmt.TimeFormat _monthFmt = d3tfmt.utcFormat('%b');
  static final d3fmt.NumberFormat _yFmt = d3fmt.format('.0f');

  @override
  void paint(Canvas canvas, Size size) {
    const marginLeft = 56.0;
    const marginRight = 44.0;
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
      domain: [DateTime.utc(2000), DateTime.utc(2000, 12, 31)],
      range: [0, plotWidth],
    );
    final y = scaleLinear(domain: [0, 17.5], range: [plotHeight, 0]);

    final colorScale = scaleSequential<Color>(
      _iceColorInterpolator(palette),
      domain: [_firstYear, _lastYear],
    )..clamp = true;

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
      ..tickFormat = ((v) => '${_yFmt(v)}M');
    final bottomAxis = Axis.time(AxisOrientation.bottom, x)
      ..ticksCount(math.max(6, (plotWidth / 72).floor()))
      ..tickSizeOuter = 0
      ..tickFormat = _monthFmt.call;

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

    final hovered = hover.value;
    final focusYear =
        pinnedYear ??
        (hovered != null ? _seaIceYears[hovered.yearIndex].year : null);

    final lineGen = line<_IcePoint>()
      ..x = ((d, _, _) => x(d.dayOfYear))
      ..y = ((d, _, _) => y(d.extent))
      ..curve = curveMonotoneX;

    canvas
      ..save()
      ..translate(marginLeft, marginTop);

    // Each curve as the filled outlines of its stroke, in pieces of at most
    // 24 px: a fill renders far faster on the web than a stroke with joins,
    // and a small piece keeps the fill area small. (The measured forms:
    // stroked paths 40 ms per frame, segments 24 ms, merged segments 15 ms,
    // outline pieces 7 ms.)
    final isDimmed = focusYear != null;
    final outlines = _iceOutlines(
      Size(plotWidth, plotHeight),
      isDimmed ? 1.1 : 1.5,
      lineGen,
    );
    final outlinePaint = Paint();
    for (var i = 0; i < _seaIceYears.length; i++) {
      final series = _seaIceYears[i];
      if (series.year == focusYear) continue;
      outlinePaint.color = colorScale(series.year)
          .withValues(alpha: isDimmed ? 0.16 : 0.72);
      for (final piece in outlines[i]) {
        canvas.drawPath(piece, outlinePaint);
      }
    }

    if (focusYear != null) {
      final series = _seaIceYears[focusYear - _firstYear];
      final activeColor = colorScale(series.year);
      final path = lineGen.toUiPath(series.points);
      canvas
        ..drawPath(
          path,
          Paint()
            ..color = colorScheme.surfaceContainerLowest
            ..style = PaintingStyle.stroke
            ..strokeWidth = 5.2
            ..strokeJoin = StrokeJoin.round
            ..strokeCap = StrokeCap.round,
        )
        ..drawPath(
          path,
          Paint()
            ..color = activeColor
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.8
            ..strokeJoin = StrokeJoin.round
            ..strokeCap = StrokeCap.round,
        );

      final lastPt = series.points.last;
      final yearLabel = TextPainter(
        text: TextSpan(
          text: '${series.year}',
          style: TextStyle(
            color: activeColor,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            fontFamily: 'monospace',
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      yearLabel.paint(
        canvas,
        Offset(plotWidth + 6, y(lastPt.extent) - yearLabel.height / 2),
      );
    } else {
      // Label 1978, 2012, and 2017 endpoints when viewing all years.
      for (final yr in const [1978, 2012, 2017]) {
        final series = _seaIceYears[yr - _firstYear];
        final lastPt = series.points.last;
        final tp = TextPainter(
          text: TextSpan(
            text: '$yr',
            style: TextStyle(
              color: colorScale(yr),
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              fontFamily: 'monospace',
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(
          canvas,
          Offset(plotWidth + 6, y(lastPt.extent) - tp.height / 2),
        );
      }
    }

    if (hovered != null) {
      final series = _seaIceYears[hovered.yearIndex];
      final pt = series.points[hovered.pointIndex];
      final px = x(pt.dayOfYear);
      final py = y(pt.extent);
      final c = colorScale(series.year);
      canvas
        ..drawLine(
          Offset(px, 0),
          Offset(px, plotHeight),
          Paint()
            ..color = colorScheme.outline.withValues(alpha: 0.7)
            ..strokeWidth = 1,
        )
        ..drawCircle(
          Offset(px, py),
          6,
          Paint()..color = colorScheme.surfaceContainerLowest,
        )
        ..drawCircle(Offset(px, py), 4.2, Paint()..color = c);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SeaIceChartPainter oldDelegate) =>
      palette != oldDelegate.palette ||
      pinnedYear != oldDelegate.pinnedYear ||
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

/// Adds the outline of a stroke of [width] along the polyline [xy] (x, y
/// pairs) to [into] as closed polygons with flat ends and mitered joints. A
/// turn sharper than 60 degrees starts a new polygon, so an outline never
/// folds over itself.
void _addStrokeOutline(Path into, List<double> xy, double width) {
  final n = xy.length ~/ 2;
  if (n < 2) return;
  // The unit direction of each segment.
  final ux = List<double>.filled(n - 1, 0);
  final uy = List<double>.filled(n - 1, 0);
  for (var i = 0; i < n - 1; i++) {
    final dx = xy[2 * i + 2] - xy[2 * i];
    final dy = xy[2 * i + 3] - xy[2 * i + 1];
    final length = math.sqrt(dx * dx + dy * dy);
    if (length > 0) {
      ux[i] = dx / length;
      uy[i] = dy / length;
    }
  }
  final half = width / 2;
  void addPart(int from, int to) {
    final left = <Offset>[];
    final right = <Offset>[];
    for (var i = from; i <= to; i++) {
      final inX = i > from ? ux[i - 1] : ux[i];
      final inY = i > from ? uy[i - 1] : uy[i];
      final outX = i < to ? ux[i] : ux[i - 1];
      final outY = i < to ? uy[i] : uy[i - 1];
      var tx = inX + outX;
      var ty = inY + outY;
      final tl = math.sqrt(tx * tx + ty * ty);
      if (tl < 1e-9) {
        tx = outX;
        ty = outY;
      } else {
        tx /= tl;
        ty /= tl;
      }
      // The miter: the half width over the cosine of half the turn.
      final miter = half / math.max(0.5, tx * outX + ty * outY);
      final nx = -ty * miter;
      final ny = tx * miter;
      final x = xy[2 * i];
      final y = xy[2 * i + 1];
      left.add(Offset(x + nx, y + ny));
      right.add(Offset(x - nx, y - ny));
    }
    into.addPolygon([...left, ...right.reversed], true);
  }

  var start = 0;
  for (var i = 1; i < n - 1; i++) {
    if (ux[i - 1] * ux[i] + uy[i - 1] * uy[i] < 0.5) {
      addPart(start, i);
      start = i;
    }
  }
  addPart(start, n - 1);
}
