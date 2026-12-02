// Original code, not ported from D3: Multi-line chart (@d3/multi-line-chart/2).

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
import 'package:material_ui/material_ui.dart' hide Axis;

enum _MetroRegion(final String label) {
  all('All metros'),
  midwest('Midwest'),
  west('West'),
  south('South'),
  northeast('Northeast'),
}

final class const _UnemploymentPoint(final DateTime date, final double rate);

final class const _MetroSeries({
  required final String name,
  required final _MetroRegion region,
  required final List<_UnemploymentPoint> values,
});

final class const _MetroSpec(
  final String name,
  final _MetroRegion region,
  final double base,
  final double boomAmp,
  final double phase,
  final int seed,
);

const List<_MetroSpec> _metroSpecs = [
  _MetroSpec(
    'Detroit-Warren-Livonia, MI',
    _MetroRegion.midwest,
    4.4,
    10.8,
    0.2,
    11,
  ),
  _MetroSpec('Las Vegas-Paradise, NV', _MetroRegion.west, 4.2, 9.9, 0.5, 17),
  _MetroSpec(
    'Riverside-San Bernardino, CA',
    _MetroRegion.west,
    4.9,
    9.2,
    0.4,
    23,
  ),
  _MetroSpec(
    'Miami-Fort Lauderdale, FL',
    _MetroRegion.south,
    4.1,
    7.6,
    0.7,
    29,
  ),
  _MetroSpec(
    'Los Angeles-Long Beach, CA',
    _MetroRegion.west,
    5.1,
    7.2,
    0.3,
    31,
  ),
  _MetroSpec('Chicago-Naperville, IL', _MetroRegion.midwest, 4.5, 6.4, 0.1, 37),
  _MetroSpec('Phoenix-Mesa-Glendale, AZ', _MetroRegion.west, 3.6, 6.9, 0.6, 41),
  _MetroSpec('Atlanta-Sandy Springs, GA', _MetroRegion.south, 3.4, 7, 0.2, 43),
  _MetroSpec(
    'New York-Northern NJ, NY',
    _MetroRegion.northeast,
    4.6,
    4.9,
    -0.1,
    47,
  ),
  _MetroSpec(
    'Seattle-Tacoma-Bellevue, WA',
    _MetroRegion.west,
    4.3,
    5.3,
    0.1,
    53,
  ),
  _MetroSpec('San Francisco-Oakland, CA', _MetroRegion.west, 3.8, 5.8, 0.4, 59),
  _MetroSpec(
    'Philadelphia-Camden, PA',
    _MetroRegion.northeast,
    4.2,
    4.8,
    0,
    61,
  ),
  _MetroSpec('Dallas-Fort Worth, TX', _MetroRegion.south, 3.5, 4.9, -0.2, 67),
  _MetroSpec('Denver-Aurora, CO', _MetroRegion.west, 3.1, 5.6, 0.2, 71),
  _MetroSpec('Boston-Cambridge, MA', _MetroRegion.northeast, 3, 5.2, -0.1, 73),
  _MetroSpec('Minneapolis-St. Paul, MN', _MetroRegion.midwest, 2.9, 5.1, 0, 79),
  _MetroSpec(
    'Washington-Arlington, DC',
    _MetroRegion.south,
    2.7,
    3.7,
    -0.3,
    83,
  ),
  _MetroSpec(
    'Omaha-Council Bluffs, NE',
    _MetroRegion.midwest,
    2.6,
    2.9,
    0.1,
    89,
  ),
];

List<_MetroSeries> _buildMetroData() {
  final dates = <DateTime>[];
  for (var year = 2000; year <= 2013; year++) {
    for (var month = 1; month <= 12; month += 2) {
      if (year == 2013 && month > 9) break;
      dates.add(DateTime.utc(year, month));
    }
  }

  return [
    for (final spec in _metroSpecs)
      _MetroSeries(
        name: spec.name,
        region: spec.region,
        values: _generateMetroCurve(dates, spec),
      ),
  ];
}

List<_UnemploymentPoint> _generateMetroCurve(
  List<DateTime> dates,
  _MetroSpec spec,
) {
  final rng = math.Random(spec.seed);
  final out = <_UnemploymentPoint>[];
  for (var i = 0; i < dates.length; i++) {
    final t = dates[i].year + (dates[i].month - 1) / 12.0;
    // Early-2000s dot-com recession hump around 2003.0.
    final hump2003 =
        math.exp(-math.pow((t - 2003.1) / 1.35, 2)) *
        (1.3 + spec.boomAmp * 0.16);
    // Mid-decade expansion trough around 2006.6.
    final dip2006 = -math.exp(-math.pow((t - 2006.6) / 1.1, 2)) * 0.65;
    // Great Recession surge peaking around 2009.9 - 2010.3.
    final peakCenter = 2010.0 + spec.phase * 0.45;
    final surge2010 =
        math.exp(
          -math.pow((t - peakCenter) / (t < peakCenter ? 1.25 : 2.9), 2),
        ) *
        spec.boomAmp;
    final seasonal = math.sin((dates[i].month - 1) * math.pi / 6) * 0.25;
    final noise = (rng.nextDouble() - 0.5) * 0.35;
    final rate = (spec.base + hump2003 + dip2006 + surge2010 + seasonal + noise)
        .clamp(1.8, 17.5);
    out.add(_UnemploymentPoint(dates[i], rate));
  }
  return out;
}

final List<_MetroSeries> _allMetros = _buildMetroData();

final class const _HoverHit({
  required final _MetroSeries series,
  required final int pointIndex,
});

/// Live miniature thumbnail for the Multi-line chart gallery card.
class const MultiLineThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [MultiLineThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _MultiLineThumbnailPainter(
        accentColor: const Color(0xFF4682B4),
        mutedColor: scheme.outline.withValues(alpha: 0.32),
        axisColor: scheme.outlineVariant,
        devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
      ),
    );
  }
}

class _MultiLineThumbnailPainter({
  required final Color accentColor,
  required final Color mutedColor,
  required final Color axisColor,

  /// The device pixel ratio of the view: the muted lines and the axis are
  /// hairlines whose alpha keeps the ink of their logical width.
  required final double devicePixelRatio,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const pad = 10.0;
    final w = math.max<double>(1, size.width - pad * 2);
    final h = math.max<double>(1, size.height - pad * 2);

    final dates = _allMetros.first.values;
    final x = scaleUtc(
      domain: [dates.first.date, dates.last.date],
      range: [pad, pad + w],
    );
    final y = scaleLinear(domain: [0, 17], range: [pad + h, pad]);

    final lineGen = line<_UnemploymentPoint>()
      ..x = ((d, _, _) => x(d.date))
      ..y = ((d, _, _) => y(d.rate));

    // The muted lines and the axis are hairlines (width 0, one device
    // pixel), the cheapest stroke on the web renderer; the alpha scaled by
    // width * devicePixelRatio keeps the ink of the old 1 px strokes.
    final mutedPaint = Paint()
      ..color = mutedColor.withValues(
        alpha: (mutedColor.a * devicePixelRatio).clamp(0.0, 1.0),
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0;

    // All muted series share one paint: one path, one draw.
    final muted = Path();
    for (var i = 1; i < _allMetros.length; i++) {
      muted.addPath(lineGen.toUiPath(_allMetros[i].values), Offset.zero);
    }
    canvas
      ..drawPath(muted, mutedPaint)
      ..drawPath(
        lineGen.toUiPath(_allMetros.first.values),
        Paint()
          ..color = accentColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0
          ..strokeJoin = StrokeJoin.round,
      )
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
  bool shouldRepaint(covariant _MultiLineThumbnailPainter oldDelegate) =>
      accentColor != oldDelegate.accentColor ||
      mutedColor != oldDelegate.mutedColor ||
      axisColor != oldDelegate.axisColor ||
      devicePixelRatio != oldDelegate.devicePixelRatio;
}

/// Interactive U.S. metro unemployment multi-line chart (`@d3/multi-line-chart/2`).
class const MultiLinePage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [MultiLinePage].
  this;

  @override
  State<MultiLinePage> createState() => _MultiLinePageState();
}

class _MultiLinePageState() extends State<MultiLinePage> {
  _MetroRegion _region = _MetroRegion.all;
  bool _showDirectLabel = true;
  final ValueNotifier<_HoverHit?> _hovered = ValueNotifier<_HoverHit?>(null);
  final AxisPaintCache _axisCache = AxisPaintCache();
  final d3fmt.NumberFormat _rateFmt = d3fmt.format('.1f');
  final d3tfmt.TimeFormat _dateFmt = d3tfmt.utcFormat('%b %Y');

  List<_MetroSeries> get _visibleSeries => _region == _MetroRegion.all
      ? _allMetros
      : [
          for (final m in _allMetros)
            if (m.region == _region) m,
        ];

  @override
  void dispose() {
    _hovered.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final visible = _visibleSeries;

    return GalleryChartScaffold(
      entry: widget.entry,
      controls: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'Region',
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          for (final region in _MetroRegion.values)
            ChoiceChip(
              label: Text(region.label),
              selected: _region == region,
              onSelected: (_) => setState(() {
                _region = region;
                _hovered.value = null;
              }),
            ),
          const SizedBox(width: 8),
          FilterChip(
            label: const Text('Inline callout'),
            selected: _showDirectLabel,
            onSelected: (v) => setState(() => _showDirectLabel = v),
          ),
        ],
      ),
      readout: ValueListenableBuilder<_HoverHit?>(
        valueListenable: _hovered,
        builder: (context, hit, _) {
          if (hit == null) {
            return Text(
              'Move pointer over any curve to focus the closest metro series '
              '(${visible.length} U.S. metro divisions shown).',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            );
          }
          final pt = hit.series.values[hit.pointIndex];
          return Wrap(
            spacing: 12,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                hit.series.name,
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              Text(
                _dateFmt(pt.date),
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
              Text(
                '${_rateFmt(pt.rate)}% unemployment',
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
            const marginLeft = 50.0;
            const marginRight = 24.0;
            const marginTop = 26.0;
            const marginBottom = 38.0;

            final plotW = math.max<double>(
              40,
              size.width - marginLeft - marginRight,
            );
            final plotH = math.max<double>(
              40,
              size.height - marginTop - marginBottom,
            );
            final mx = local.dx - marginLeft;
            final my = local.dy - marginTop;
            if (mx < -8 || mx > plotW + 8 || my < -8 || my > plotH + 8) {
              _hovered.value = null;
              return;
            }

            final dates = _allMetros.first.values;
            final x = scaleUtc(
              domain: [dates.first.date, dates.last.date],
              range: [0, plotW],
            );
            final maxRate = _maxRate(visible);
            final y = scaleLinear(domain: [0, maxRate], range: [plotH, 0])
              ..nice();

            _MetroSeries? bestSeries;
            var bestIndex = 0;
            var bestDist2 = double.infinity;

            for (final series in visible) {
              final pts = series.values;
              for (var i = 0; i < pts.length; i++) {
                final dx = x(pts[i].date) - mx;
                final dy = y(pts[i].rate) - my;
                final d2 = dx * dx + dy * dy;
                if (d2 < bestDist2) {
                  bestDist2 = d2;
                  bestSeries = series;
                  bestIndex = i;
                }
              }
            }

            if (bestSeries != null && bestDist2 < 64 * 64) {
              _hovered.value = _HoverHit(
                series: bestSeries,
                pointIndex: bestIndex,
              );
            } else {
              _hovered.value = null;
            }
          }

          return MouseRegion(
            onHover: (e) => updateHover(e.localPosition),
            onExit: (_) => _hovered.value = null,
            child: GestureDetector(
              onPanUpdate: (d) => updateHover(d.localPosition),
              onTapDown: (d) => updateHover(d.localPosition),
              child: CustomPaint(
                size: size,
                painter: _MultiLinePainter(
                  seriesList: visible,
                  showDirectLabel: _showDirectLabel,
                  hovered: _hovered,
                  colorScheme: scheme,
                  axisCache: _axisCache,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Modeled after Observable @d3/multi-line-chart/2. Uses scaleUtc, '
          'scaleLinear, d3-shape line, and nearest-point Voronoi-style focus '
          'that dims non-selected metro unemployment series.',
    );
  }
}

double _maxRate(List<_MetroSeries> seriesList) {
  var maxVal = 0.0;
  for (final s in seriesList) {
    final m = d3arr.maxBy<_UnemploymentPoint, double>(s.values, (d) => d.rate);
    if (m != null && m > maxVal) maxVal = m;
  }
  return math.max<double>(6, maxVal);
}

/// The metro lines of the page as line segments, by plot size and the top of
/// the y domain. The hover changes colors only.
final Map<(Size, double), Map<_MetroSeries, Float32List>> _metroSegmentCache =
    {};

/// The straight segments of [series] in plot coordinates, one segment for
/// each pair of neighbouring points.
Float32List _metroSegments(
  _MetroSeries series,
  Size plot,
  double yMax,
  double Function(_UnemploymentPoint) x,
  double Function(_UnemploymentPoint) y,
) {
  final key = (plot, yMax);
  var bySeries = _metroSegmentCache[key];
  if (bySeries == null) {
    if (_metroSegmentCache.length > 4) _metroSegmentCache.clear();
    bySeries = _metroSegmentCache[key] = {};
  }
  final cached = bySeries[series];
  if (cached != null) return cached;
  final values = series.values;
  final segments = Float32List(math.max(0, values.length - 1) * 4);
  for (var i = 0; i + 1 < values.length; i++) {
    segments
      ..[i * 4] = x(values[i])
      ..[i * 4 + 1] = y(values[i])
      ..[i * 4 + 2] = x(values[i + 1])
      ..[i * 4 + 3] = y(values[i + 1]);
  }
  return bySeries[series] = segments;
}

class _MultiLinePainter({
  required final List<_MetroSeries> seriesList,
  required final bool showDirectLabel,
  required final ValueNotifier<_HoverHit?> hovered,
  required final ColorScheme colorScheme,
  required final AxisPaintCache axisCache,
}) extends CustomPainter {
  this : super(repaint: hovered);

  static final d3fmt.NumberFormat _pctFmt = d3fmt.format('.0f');
  static final d3fmt.NumberFormat _valFmt = d3fmt.format('.1f');

  @override
  void paint(Canvas canvas, Size size) {
    const marginLeft = 50.0;
    const marginRight = 24.0;
    const marginTop = 26.0;
    const marginBottom = 38.0;

    final plotWidth = math.max<double>(
      40,
      size.width - marginLeft - marginRight,
    );
    final plotHeight = math.max<double>(
      40,
      size.height - marginTop - marginBottom,
    );

    final dates = _allMetros.first.values;
    final x = scaleUtc(
      domain: [dates.first.date, dates.last.date],
      range: [0, plotWidth],
    );
    final y = scaleLinear(
      domain: [0, _maxRate(seriesList)],
      range: [plotHeight, 0],
    )..nice();
    final yMax = y.domain.last;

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
      ..tickFormat = (v) => '${_pctFmt(v)}%';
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

    // Axis title "↑ Unemployment (%)"
    TextPainter(
        text: TextSpan(
          text: '↑ Unemployment (%)',
          style: labelStyle.copyWith(fontWeight: FontWeight.w600),
        ),
        textDirection: TextDirection.ltr,
      )
      ..layout()
      ..paint(canvas, const Offset(10, 6));

    final hit = hovered.value;
    final activeColor = colorScheme.brightness == Brightness.dark
        ? const Color(0xFF60A5FA)
        : const Color(0xFF4682B4);

    final lineGen = line<_UnemploymentPoint>()
      ..x = ((d, _, _) => x(d.date))
      ..y = ((d, _, _) => y(d.rate));

    canvas
      ..save()
      ..translate(marginLeft, marginTop);

    final defaultPaint = Paint()
      ..color = hit == null
          ? activeColor.withValues(alpha: 0.68)
          : colorScheme.outlineVariant.withValues(alpha: 0.65)
      ..style = PaintingStyle.stroke
      ..strokeWidth = hit == null ? 1.45 : 1.15
      ..strokeCap = StrokeCap.butt;

    // Each line is its straight segments with flat ends, one drawRawPoints
    // call per metro: a stroked path with joins costs far more to render on
    // the web, and at this width the joints do not show.
    final plot = Size(plotWidth, plotHeight);
    for (final series in seriesList) {
      if (hit != null && identical(series, hit.series)) continue;
      canvas.drawRawPoints(
        ui.PointMode.lines,
        _metroSegments(series, plot, yMax, (d) => x(d.date), (d) => y(d.rate)),
        defaultPaint,
      );
    }

    if (hit != null) {
      final pt = hit.series.values[hit.pointIndex];
      final px = x(pt.date);
      final py = y(pt.rate);

      canvas
        ..drawLine(
          Offset(px, 0),
          Offset(px, plotHeight),
          Paint()
            ..color = colorScheme.outline.withValues(alpha: 0.45)
            ..strokeWidth = 1,
        )
        ..drawPath(
          lineGen.toUiPath(hit.series.values),
          Paint()
            ..color = colorScheme.primary
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.6
            ..strokeJoin = StrokeJoin.round
            ..strokeCap = StrokeCap.round,
        )
        ..drawCircle(
          Offset(px, py),
          5.5,
          Paint()..color = colorScheme.surfaceContainerLowest,
        )
        ..drawCircle(Offset(px, py), 3.8, Paint()..color = colorScheme.primary);

      if (showDirectLabel) {
        final shortName = hit.series.name.split('-').first;
        final label = TextPainter(
          text: TextSpan(
            text: '$shortName (${_valFmt(pt.rate)}%)',
            style: TextStyle(
              color: colorScheme.onSurface,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              fontFamily: 'sans-serif',
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();

        final lx = (px - label.width / 2).clamp(
          4.0,
          plotWidth - label.width - 4,
        );
        final ly = py > 28 ? py - label.height - 10 : py + 10;
        final bgRect = RRect.fromRectAndRadius(
          Rect.fromLTWH(lx - 6, ly - 3, label.width + 12, label.height + 6),
          const Radius.circular(6),
        );
        canvas
          ..drawRRect(
            bgRect,
            Paint()
              ..color = colorScheme.surfaceContainerLowest.withValues(
                alpha: 0.94,
              ),
          )
          ..drawRRect(
            bgRect,
            Paint()
              ..color = colorScheme.outlineVariant
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1,
          );
        label.paint(canvas, Offset(lx, ly));
      }
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _MultiLinePainter oldDelegate) =>
      seriesList != oldDelegate.seriesList ||
      showDirectLabel != oldDelegate.showDirectLabel ||
      colorScheme != oldDelegate.colorScheme;
}
