// Original code, not ported from D3: Difference chart example (@d3/difference-chart/2).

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

final class const _CityTemp(
  final DateTime date,
  final double sf,
  final double ny,
);

List<_CityTemp> _buildCityTemperatures() {
  final start = DateTime.utc(2024);
  final rng = math.Random(2024);
  final rows = <_CityTemp>[];
  var sfNoise = 0.0;
  var nyNoise = 0.0;
  for (var d = 0; d < 365; d++) {
    final rad = (d - 20) / 365 * 2 * math.pi;
    // San Francisco: mild maritime climate (50–68 °F, autumn warm peak).
    final sfSeasonal = 58.0 - 6.8 * math.cos(rad - 0.55);
    sfNoise = sfNoise * 0.72 + (rng.nextDouble() - 0.5) * 6.5;
    // New York: continental climate (28–84 °F, cold winters, hot summers).
    final nySeasonal = 55.5 - 24.0 * math.cos(rad);
    nyNoise = nyNoise * 0.76 + (rng.nextDouble() - 0.5) * 11.0;

    rows.add(
      _CityTemp(
        start.add(Duration(days: d)),
        (sfSeasonal + sfNoise).clamp(42.0, 82.0),
        (nySeasonal + nyNoise).clamp(16.0, 96.0),
      ),
    );
  }
  return rows;
}

final List<_CityTemp> _cityTemps = _buildCityTemperatures();

const Color _sfWarmerColor = Color(0xFFEA8A3B);
const Color _nyWarmerColor = Color(0xFF4B83C3);

/// Builds the step-curve regions between San Francisco and New York directly:
/// one polygon for each run of days with the same sign, filled once per color.
///
/// This draws the same shapes as clipping `area()` paths against each other,
/// without the two clip paths. `curveStep` puts each step halfway between two
/// days, so day `i` spans from the previous midpoint to the next one.
(Path, Path) _stepDifferencePaths(
  double Function(_CityTemp d) px,
  double Function(double v) py,
) {
  final sfWarmer = Path();
  final nyWarmer = Path();
  final n = _cityTemps.length;
  final xs = [for (final d in _cityTemps) px(d)];
  double left(int i) => i == 0 ? xs[0] : (xs[i - 1] + xs[i]) * 0.5;
  double right(int i) => i == n - 1 ? xs[n - 1] : (xs[i] + xs[i + 1]) * 0.5;
  bool warmer(int i) => _cityTemps[i].sf >= _cityTemps[i].ny;

  var start = 0;
  while (start < n) {
    final sign = warmer(start);
    var end = start;
    while (end + 1 < n && warmer(end + 1) == sign) {
      end++;
    }
    final path = (sign ? sfWarmer : nyWarmer)
      ..moveTo(left(start), py(_cityTemps[start].sf));
    for (var i = start; i <= end; i++) {
      final ySf = py(_cityTemps[i].sf);
      path
        ..lineTo(left(i), ySf)
        ..lineTo(right(i), ySf);
    }
    for (var i = end; i >= start; i--) {
      final yNy = py(_cityTemps[i].ny);
      path
        ..lineTo(right(i), yNy)
        ..lineTo(left(i), yNy);
    }
    path.close();
    start = end + 1;
  }
  return (sfWarmer, nyWarmer);
}

/// Live miniature thumbnail for the Difference chart gallery card.
class const DifferenceChartThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [DifferenceChartThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _DifferenceThumbnailPainter(strokeColor: scheme.onSurface),
    );
  }
}

class _DifferenceThumbnailPainter({required final Color strokeColor})
    extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const pad = 8.0;
    final w = math.max<double>(1, size.width - pad * 2);
    final h = math.max<double>(1, size.height - pad * 2);

    final x = scaleUtc(
      domain: [_cityTemps.first.date, _cityTemps.last.date],
      range: [pad, pad + w],
    );
    final y = scaleLinear(domain: [15, 96], range: [pad + h, pad]);

    final (sfWarmer, nyWarmer) = _stepDifferencePaths((d) => x(d.date), y.call);
    canvas
      ..drawPath(sfWarmer, Paint()..color = _sfWarmerColor)
      ..drawPath(nyWarmer, Paint()..color = _nyWarmerColor);

    final sfLine = line<_CityTemp>()
      ..x = ((d, _, _) => x(d.date))
      ..y = ((d, _, _) => y(d.sf))
      ..curve = curveStep;
    canvas.drawPath(
      sfLine.toUiPath(_cityTemps),
      Paint()
        ..color = strokeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
  }

  @override
  bool shouldRepaint(covariant _DifferenceThumbnailPainter oldDelegate) =>
      strokeColor != oldDelegate.strokeColor;
}

/// Interactive San Francisco vs New York Difference chart
/// (`@d3/difference-chart/2`).
class const DifferenceChartPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [DifferenceChartPage].
  this;

  @override
  State<DifferenceChartPage> createState() => _DifferenceChartPageState();
}

class _DifferenceChartPageState() extends State<DifferenceChartPage> {
  bool _showNyLine = false;
  bool _smoothCurve = false;
  final ValueNotifier<int?> _hoveredIndex = ValueNotifier<int?>(null);
  final AxisPaintCache _axisCache = AxisPaintCache();
  final d3tfmt.TimeFormat _dateFmt = d3tfmt.utcFormat('%b %d');
  final d3arr.Bisector<_CityTemp, DateTime> _bisector = d3arr
      .bisector<_CityTemp, DateTime>((d) => d.date);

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
        spacing: 10,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          FilterChip(
            label: const Text('Show New York curve'),
            selected: _showNyLine,
            onSelected: (v) => setState(() => _showNyLine = v),
          ),
          FilterChip(
            label: const Text('Smooth curve'),
            selected: _smoothCurve,
            onSelected: (v) => setState(() => _smoothCurve = v),
          ),
          const SizedBox(width: 8),
          const _LegendDot(color: _sfWarmerColor, label: 'SF warmer'),
          const _LegendDot(color: _nyWarmerColor, label: 'NY warmer'),
        ],
      ),
      readout: ValueListenableBuilder<int?>(
        valueListenable: _hoveredIndex,
        builder: (context, idx, _) {
          if (idx == null) {
            return Text(
              'Hover across the year to compare San Francisco (primary line) '
              'against New York daily temperatures.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            );
          }
          final pt = _cityTemps[idx];
          final delta = pt.sf - pt.ny;
          final sign = delta >= 0 ? '+' : '';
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
                'SF ${pt.sf.toStringAsFixed(1)}°F',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'NY ${pt.ny.toStringAsFixed(1)}°F',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.onSurfaceVariant,
                ),
              ),
              Text(
                'Δ $sign${delta.toStringAsFixed(1)}°F',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  color: delta >= 0 ? _sfWarmerColor : _nyWarmerColor,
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
              domain: [_cityTemps.first.date, _cityTemps.last.date],
              range: [marginLeft, marginLeft + plotW],
            );
            final target = x.invert(local.dx);
            final i = _bisector
                .center(_cityTemps, target)
                .clamp(0, _cityTemps.length - 1);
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
                painter: _DifferenceChartPainter(
                  showNyLine: _showNyLine,
                  smoothCurve: _smoothCurve,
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
          'Uses two Canvas clip paths derived from area() against the '
          'New York baseline to shade SF > NY in warm orange and NY > SF in '
          'cool blue, overlaid with the primary San Francisco curve.',
    );
  }
}

class const _LegendDot({
  required final Color color,
  required final String label,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 5),
        Text(label, style: Theme.of(context).textTheme.labelMedium),
      ],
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

/// The two city lines of the page as segments (San Francisco, New York), by
/// plot size and curve. The hover changes neither, so a hover repaint builds
/// no segments.
final Map<(Size, bool), (Float32List, Float32List)> _lineSegmentCache =
    <(Size, bool), (Float32List, Float32List)>{};

(Float32List, Float32List) _lineSegments(
  Size plot,
  bool smoothCurve,
  Line<_CityTemp> sfLine,
  Line<_CityTemp> nyLine,
) {
  final key = (plot, smoothCurve);
  final cached = _lineSegmentCache[key];
  if (cached != null) return cached;
  if (_lineSegmentCache.length > 8) _lineSegmentCache.clear();
  final sfSink = _SegmentSink();
  sfLine
    ..context = sfSink
    ..call(_cityTemps);
  final nySink = _SegmentSink();
  nyLine
    ..context = nySink
    ..call(_cityTemps);
  return _lineSegmentCache[key] = (sfSink.toSegments(), nySink.toSegments());
}

class _DifferenceChartPainter({
  required final bool showNyLine,
  required final bool smoothCurve,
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
      domain: [_cityTemps.first.date, _cityTemps.last.date],
      range: [0, plotWidth],
    );
    final y = scaleLinear(domain: [15, 98], range: [plotHeight, 0])..nice();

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

    final curve = smoothCurve ? curveMonotoneX : curveStep;

    canvas
      ..save()
      ..translate(marginLeft, marginTop);

    if (smoothCurve) {
      final clipAbove =
          (area<_CityTemp>()
                ..x = ((d, _, _) => x(d.date))
                ..y0Const(0)
                ..y1 = ((d, _, _) => y(d.ny))
                ..curve = curve)
              .toUiPath(_cityTemps);
      final clipBelow =
          (area<_CityTemp>()
                ..x = ((d, _, _) => x(d.date))
                ..y0Const(plotHeight)
                ..y1 = ((d, _, _) => y(d.ny))
                ..curve = curve)
              .toUiPath(_cityTemps);

      final sfToBottom =
          (area<_CityTemp>()
                ..x = ((d, _, _) => x(d.date))
                ..y0Const(plotHeight)
                ..y1 = ((d, _, _) => y(d.sf))
                ..curve = curve)
              .toUiPath(_cityTemps);
      final sfToTop =
          (area<_CityTemp>()
                ..x = ((d, _, _) => x(d.date))
                ..y0Const(0)
                ..y1 = ((d, _, _) => y(d.sf))
                ..curve = curve)
              .toUiPath(_cityTemps);

      canvas
        ..save()
        ..clipPath(clipAbove)
        ..drawPath(
          sfToBottom,
          Paint()..color = _sfWarmerColor.withValues(alpha: 0.85),
        )
        ..restore()
        ..save()
        ..clipPath(clipBelow)
        ..drawPath(
          sfToTop,
          Paint()..color = _nyWarmerColor.withValues(alpha: 0.85),
        )
        ..restore();
    } else {
      // Step curve: fill the same regions directly, without clip paths.
      final (sfWarmer, nyWarmer) = _stepDifferencePaths(
        (d) => x(d.date),
        y.call,
      );
      canvas
        ..drawPath(
          sfWarmer,
          Paint()..color = _sfWarmerColor.withValues(alpha: 0.85),
        )
        ..drawPath(
          nyWarmer,
          Paint()..color = _nyWarmerColor.withValues(alpha: 0.85),
        );
    }

    // Both lines as straight segments with flat ends, one drawRawPoints call
    // per line: a stroked path with joins costs far more to render on the
    // web. Curves are cut into pieces of about 3 px.
    final (sfSegments, nySegments) = _lineSegments(
      Size(plotWidth, plotHeight),
      smoothCurve,
      line<_CityTemp>()
        ..x = ((d, _, _) => x(d.date))
        ..y = ((d, _, _) => y(d.sf))
        ..curve = curve,
      line<_CityTemp>()
        ..x = ((d, _, _) => x(d.date))
        ..y = ((d, _, _) => y(d.ny))
        ..curve = curve,
    );

    if (showNyLine) {
      canvas.drawRawPoints(
        ui.PointMode.lines,
        nySegments,
        Paint()
          ..color = colorScheme.onSurface.withValues(alpha: 0.4)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..strokeCap = StrokeCap.butt,
      );
    }

    canvas.drawRawPoints(
      ui.PointMode.lines,
      sfSegments,
      Paint()
        ..color = colorScheme.onSurface
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.butt,
    );

    final idx = hoveredIndex.value;
    if (idx != null) {
      final pt = _cityTemps[idx];
      final px = x(pt.date);
      final pySf = y(pt.sf);
      final pyNy = y(pt.ny);
      canvas
        ..drawLine(
          Offset(px, 0),
          Offset(px, plotHeight),
          Paint()
            ..color = colorScheme.outline
            ..strokeWidth = 1,
        )
        ..drawCircle(
          Offset(px, pyNy),
          3.8,
          Paint()..color = colorScheme.onSurfaceVariant,
        )
        ..drawCircle(
          Offset(px, pySf),
          5.5,
          Paint()..color = colorScheme.surfaceContainerLowest,
        )
        ..drawCircle(
          Offset(px, pySf),
          3.8,
          Paint()..color = colorScheme.onSurface,
        );
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _DifferenceChartPainter oldDelegate) =>
      showNyLine != oldDelegate.showNyLine ||
      smoothCurve != oldDelegate.smoothCurve ||
      colorScheme != oldDelegate.colorScheme;
}
