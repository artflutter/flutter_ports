// Original code, not ported from D3: Threshold encoding (@d3/threshold-encoding).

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

final class const _ThresholdDay(final DateTime date, final double tempF);

List<_ThresholdDay> _generateTempSeries() {
  final start = DateTime.utc(2024);
  final rng = math.Random(570);
  final list = <_ThresholdDay>[];
  var drift = 0.0;
  for (var i = 0; i < 365; i++) {
    final angle = (i - 75) * 2 * math.pi / 365;
    final season = 57.0 + 9.2 * math.sin(angle) + 2.4 * math.sin(angle * 2);
    drift = drift * 0.72 + (rng.nextDouble() - 0.5) * 5.2;
    final temp = (season + drift).clamp(40.0, 82.0);
    list.add(_ThresholdDay(start.add(Duration(days: i)), temp));
  }
  return list;
}

final List<_ThresholdDay> _tempData = _generateTempSeries();
final double _medianTemp =
    d3arr.medianBy<_ThresholdDay>(_tempData, (d) => d.tempF) ?? 57.0;

const Color _aboveColor = Color(0xFFDC2626);
const Color _belowColor = Color(0xFF2563EB);

/// Live miniature thumbnail for the Threshold encoding gallery card.
class const ThresholdEncodingThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [ThresholdEncodingThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _ThresholdThumbPainter(
        axisColor: scheme.outlineVariant,
        devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
      ),
    );
  }
}

class _ThresholdThumbPainter({
  required final Color axisColor,

  /// The device pixel ratio of the view, for the alpha of the median
  /// hairline.
  required final double devicePixelRatio,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const pad = 10.0;
    final w = math.max<double>(1, size.width - pad * 2);
    final h = math.max<double>(1, size.height - pad * 2);

    final x = scaleUtc(
      domain: [_tempData.first.date, _tempData.last.date],
      range: [pad, pad + w],
    );
    final ext = d3arr.extentBy<_ThresholdDay, double>(
      _tempData,
      (d) => d.tempF,
    )!;
    final y = scaleLinear(
      domain: [ext.$1 - 2, ext.$2 + 2],
      range: [pad + h, pad],
    );

    final yMed = y(_medianTemp);
    final split = ((yMed - pad) / h).clamp(0.0, 1.0);

    final lineGen = line<_ThresholdDay>()
      ..x = ((d, _, _) => x(d.date))
      ..y = ((d, _, _) => y(d.tempF))
      // Straight segments: the cubic curve costs raster time and its
      // smoothing is invisible at thumbnail size.
      ..curve = curveLinear;

    // The median line is a hairline (width 0, one device pixel), the
    // cheapest stroke on the web renderer; the alpha scaled by width *
    // devicePixelRatio keeps the ink of the old 1 logical px line.
    canvas
      ..drawLine(
        Offset(pad, yMed),
        Offset(pad + w, yMed),
        Paint()
          ..color = axisColor.withValues(
            alpha: (axisColor.a * devicePixelRatio).clamp(0.0, 1.0),
          )
          ..strokeWidth = 0,
      )
      ..drawPath(
        lineGen.toUiPath(_tempData),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: const [_aboveColor, _aboveColor, _belowColor, _belowColor],
            stops: [0, split, split, 1],
          ).createShader(Rect.fromLTWH(pad, pad, w, h))
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.9
          ..strokeJoin = StrokeJoin.round,
      );
  }

  @override
  bool shouldRepaint(covariant _ThresholdThumbPainter oldDelegate) =>
      axisColor != oldDelegate.axisColor ||
      devicePixelRatio != oldDelegate.devicePixelRatio;
}

/// Interactive threshold-encoded temperature line (`@d3/threshold-encoding`).
class const ThresholdEncodingPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [ThresholdEncodingPage].
  this;

  @override
  State<ThresholdEncodingPage> createState() => _ThresholdEncodingPageState();
}

class _ThresholdEncodingPageState() extends State<ThresholdEncodingPage> {
  double _threshold = _medianTemp;
  final ValueNotifier<int?> _hoveredIndex = ValueNotifier<int?>(null);
  final AxisPaintCache _axisCache = AxisPaintCache();
  final d3fmt.NumberFormat _tempFmt = d3fmt.format('.1f');
  final d3fmt.NumberFormat _deltaFmt = d3fmt.format('+.1f');
  final d3tfmt.TimeFormat _dateFmt = d3tfmt.utcFormat('%b %d, %Y');
  final d3arr.Bisector<_ThresholdDay, DateTime> _bisector = d3arr
      .bisector<_ThresholdDay, DateTime>((d) => d.date);

  @override
  void dispose() {
    _hoveredIndex.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final aboveCount = _tempData.where((d) => d.tempF >= _threshold).length;
    final abovePct = (aboveCount / _tempData.length * 100).round();

    return GalleryChartScaffold(
      entry: widget.entry,
      controls: Wrap(
        spacing: 12,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'Threshold: ${_tempFmt(_threshold)}°F',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w600,
              fontFamily: 'monospace',
            ),
          ),
          SizedBox(
            width: 240,
            child: Slider(
              value: _threshold,
              min: 44,
              max: 76,
              onChanged: (v) => setState(() => _threshold = v),
            ),
          ),
          ActionChip(
            label: Text('Median (${_tempFmt(_medianTemp)}°F)'),
            onPressed: () => setState(() => _threshold = _medianTemp),
          ),
          Text(
            '$abovePct% above · ${100 - abovePct}% below',
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
      readout: ValueListenableBuilder<int?>(
        valueListenable: _hoveredIndex,
        builder: (context, idx, _) {
          if (idx == null) {
            return Text(
              'Drag the threshold slider or hover the line to compare daily '
              'temperature against the threshold.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            );
          }
          final pt = _tempData[idx];
          final delta = pt.tempF - _threshold;
          final isAbove = delta >= 0;
          final badgeColor = isAbove ? _aboveColor : _belowColor;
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
                '${_tempFmt(pt.tempF)}°F',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  color: badgeColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '${_deltaFmt(delta)}°F '
                '${isAbove ? 'above' : 'below'} threshold',
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(color: badgeColor),
              ),
            ],
          );
        },
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          void updateHover(Offset local) {
            const marginLeft = 56.0;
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
              domain: [_tempData.first.date, _tempData.last.date],
              range: [marginLeft, marginLeft + plotW],
            );
            final target = x.invert(local.dx);
            final i = _bisector
                .center(_tempData, target)
                .clamp(0, _tempData.length - 1);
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
                painter: _ThresholdChartPainter(
                  threshold: _threshold,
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
          'Built with flutter_d3_scale_port (scaleUtc, scaleLinear), '
          'flutter_d3_array_port (medianBy, Bisector), flutter_d3_shape_port, '
          'and a hard 2-stop LinearGradient shader aligned to the threshold.',
    );
  }
}

class _ThresholdChartPainter({
  required final double threshold,
  required final ValueNotifier<int?> hoveredIndex,
  required final ColorScheme colorScheme,
  required final AxisPaintCache axisCache,
}) extends CustomPainter {
  this : super(repaint: hoveredIndex);

  static final d3fmt.NumberFormat _yFmt = d3fmt.format('.0f');
  static final d3fmt.NumberFormat _threshFmt = d3fmt.format('.1f');

  @override
  void paint(Canvas canvas, Size size) {
    const marginLeft = 56.0;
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
      domain: [_tempData.first.date, _tempData.last.date],
      range: [0, plotWidth],
    );
    final ext = d3arr.extentBy<_ThresholdDay, double>(
      _tempData,
      (d) => d.tempF,
    )!;
    final y = scaleLinear(
      domain: [ext.$1 - 3, ext.$2 + 3],
      range: [plotHeight, 0],
    )..nice();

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
      ..tickFormat = ((v) => '${_yFmt(v)}°F');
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

    canvas
      ..save()
      ..translate(marginLeft, marginTop);

    final yThresh = y(threshold).clamp(0.0, plotHeight);
    final split = (yThresh / plotHeight).clamp(0.0, 1.0);

    // Subtle dashed threshold line across the plot.
    final dashPaint = Paint()
      ..color = colorScheme.onSurface.withValues(alpha: 0.55)
      ..strokeWidth = 1.2;
    const dashLen = 6.0;
    const gapLen = 4.0;
    for (var dx = 0.0; dx < plotWidth; dx += dashLen + gapLen) {
      canvas.drawLine(
        Offset(dx, yThresh),
        Offset(math.min(dx + dashLen, plotWidth), yThresh),
        dashPaint,
      );
    }

    // Threshold value pill on the right end of the dashed line.
    final tp = TextPainter(
      text: TextSpan(
        text: '${_threshFmt(threshold)}°F',
        style: TextStyle(
          color: colorScheme.onSurface,
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
          fontFamily: 'monospace',
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final labelOffset = Offset(
      plotWidth - tp.width - 4,
      (yThresh - tp.height - 4).clamp(0.0, plotHeight - tp.height),
    );
    tp.paint(canvas, labelOffset);

    final lineGen = line<_ThresholdDay>()
      ..x = ((d, _, _) => x(d.date))
      ..y = ((d, _, _) => y(d.tempF))
      ..curve = curveMonotoneX;

    // Crisp 2-stop vertical LinearGradient splitting warm red above and cool
    // blue below the threshold.
    canvas.drawPath(
      lineGen.toUiPath(_tempData),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: const [_aboveColor, _aboveColor, _belowColor, _belowColor],
          stops: [0, split, split, 1],
        ).createShader(Rect.fromLTWH(0, 0, plotWidth, plotHeight))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );

    final idx = hoveredIndex.value;
    if (idx != null) {
      final pt = _tempData[idx];
      final px = x(pt.date);
      final py = y(pt.tempF);
      final dotColor = pt.tempF >= threshold ? _aboveColor : _belowColor;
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
          6.5,
          Paint()..color = colorScheme.surfaceContainerLowest,
        )
        ..drawCircle(Offset(px, py), 4.5, Paint()..color = dotColor);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ThresholdChartPainter oldDelegate) =>
      threshold != oldDelegate.threshold ||
      colorScheme != oldDelegate.colorScheme;
}
