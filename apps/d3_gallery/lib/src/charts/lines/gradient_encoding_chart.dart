// Original code, not ported from D3: Gradient encoding (@d3/gradient-encoding).

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_array_port/flutter_d3_array_port.dart' as d3arr;
import 'package:flutter_d3_axis_port/flutter_d3_axis_port.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:flutter_d3_shape_port/flutter_d3_shape_port.dart';
import 'package:flutter_d3_time_format_port/flutter_d3_time_format_port.dart'
    as d3tfmt;
import 'package:material_ui/material_ui.dart' hide Axis;

final class const _SfTempPoint(final DateTime date, final double tempF);

List<_SfTempPoint> _generateSfTemps() {
  final start = DateTime.utc(2024);
  final rng = math.Random(415);
  final points = <_SfTempPoint>[];
  var drift = 0.0;
  for (var i = 0; i < 365; i++) {
    // San Francisco coastal temperature profile: mild winter, warm Sept peak.
    final angle = (i - 70) * 2 * math.pi / 365;
    final baseline = 58.0 + 7.2 * math.sin(angle) - 2.6 * math.cos(angle * 2);
    final heatwave = (i > 248 && i < 276)
        ? 11.0 * math.sin((i - 248) * math.pi / 28)
        : 0.0;
    drift = drift * 0.68 + (rng.nextDouble() - 0.5) * 4.8;
    final temp = (baseline + heatwave + drift).clamp(43.0, 86.0);
    points.add(_SfTempPoint(start.add(Duration(days: i)), temp));
  }
  return points;
}

final List<_SfTempPoint> _sfTemps = _generateSfTemps();

enum _GradientRamp(final String label) {
  turbo('Turbo'),
  rdYlBu('RdYlBu'),
  viridis('Viridis'),
  inferno('Inferno'),
}

Color Function(double) _rampInterpolator(_GradientRamp ramp) => switch (ramp) {
  _GradientRamp.turbo => interpolateTurbo.toUiColorInterpolator(),
  _GradientRamp.rdYlBu => (t) => interpolateRdYlBu.toUiColorInterpolator()(
    (1 - t).clamp(0.0, 1.0),
  ),
  _GradientRamp.viridis => interpolateViridis.toUiColorInterpolator(),
  _GradientRamp.inferno => interpolateInferno.toUiColorInterpolator(),
};

/// Live miniature thumbnail for the Gradient encoding gallery card.
class const GradientEncodingThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [GradientEncodingThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _GradientEncodingThumbPainter(
        axisColor: scheme.outlineVariant,
        devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
      ),
    );
  }
}

class _GradientEncodingThumbPainter({
  required final Color axisColor,

  /// The device pixel ratio of the view: the axis line is a hairline whose
  /// alpha keeps the ink of its logical width.
  required final double devicePixelRatio,
}) extends CustomPainter {
  static final Color Function(double) _turbo = interpolateTurbo
      .toUiColorInterpolator();

  @override
  void paint(Canvas canvas, Size size) {
    const pad = 10.0;
    final w = math.max<double>(1, size.width - pad * 2);
    final h = math.max<double>(1, size.height - pad * 2);

    final x = scaleUtc(
      domain: [_sfTemps.first.date, _sfTemps.last.date],
      range: [pad, pad + w],
    );
    final ext = d3arr.extentBy<_SfTempPoint, double>(_sfTemps, (d) => d.tempF)!;
    final y = scaleLinear(domain: [ext.$1, ext.$2], range: [pad + h, pad]);

    const stopCount = 16;
    final stops = <double>[for (var i = 0; i <= stopCount; i++) i / stopCount];
    final colors = <Color>[
      for (var i = 0; i <= stopCount; i++) _turbo(1 - i / stopCount),
    ];

    final lineGen = line<_SfTempPoint>()
      ..x = ((d, _, _) => x(d.date))
      ..y = ((d, _, _) => y(d.tempF))
      // Straight segments: the cubic curve costs raster time and its
      // smoothing is invisible at thumbnail size.
      ..curve = curveLinear;

    canvas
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
      )
      ..drawPath(
        lineGen.toUiPath(_sfTemps),
        Paint()
          ..shader = ui.Gradient.linear(
            const Offset(0, pad),
            Offset(0, pad + h),
            colors,
            stops,
          )
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.9
          ..strokeJoin = StrokeJoin.round,
      );
  }

  @override
  bool shouldRepaint(covariant _GradientEncodingThumbPainter oldDelegate) =>
      axisColor != oldDelegate.axisColor ||
      devicePixelRatio != oldDelegate.devicePixelRatio;
}

/// Interactive temperature chart with vertical gradient encoding
/// (`@d3/gradient-encoding`).
class const GradientEncodingPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [GradientEncodingPage].
  this;

  @override
  State<GradientEncodingPage> createState() => _GradientEncodingPageState();
}

class _GradientEncodingPageState() extends State<GradientEncodingPage> {
  _GradientRamp _ramp = _GradientRamp.turbo;
  final ValueNotifier<int?> _hoveredIndex = ValueNotifier<int?>(null);
  final AxisPaintCache _axisCache = AxisPaintCache();
  final d3fmt.NumberFormat _tempFmt = d3fmt.format('.1f');
  final d3tfmt.TimeFormat _dateFmt = d3tfmt.utcFormat('%b %d, %Y');
  final d3arr.Bisector<_SfTempPoint, DateTime> _bisector = d3arr
      .bisector<_SfTempPoint, DateTime>((d) => d.date);

  @override
  void dispose() {
    _hoveredIndex.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ext = d3arr.extentBy<_SfTempPoint, double>(_sfTemps, (d) => d.tempF)!;
    final colorScale = scaleSequential<Color>(
      _rampInterpolator(_ramp),
      domain: [ext.$1, ext.$2],
    )..clamp = true;

    return GalleryChartScaffold(
      entry: widget.entry,
      controls: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'Colormap',
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          for (final ramp in _GradientRamp.values)
            ChoiceChip(
              label: Text(ramp.label),
              selected: _ramp == ramp,
              onSelected: (_) => setState(() => _ramp = ramp),
            ),
        ],
      ),
      readout: ValueListenableBuilder<int?>(
        valueListenable: _hoveredIndex,
        builder: (context, idx, _) {
          if (idx == null) {
            return Text(
              'San Francisco daily temperature (°F). Hover to inspect exact '
              'temperature and sequential color value.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            );
          }
          final pt = _sfTemps[idx];
          final swatch = colorScale(pt.tempF);
          return Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: swatch,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                _dateFmt(pt.date),
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(width: 12),
              Text(
                '${_tempFmt(pt.tempF)}°F',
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
          void updateHover(Offset local) {
            const marginLeft = 56.0;
            const marginRight = 46.0;
            final plotW = math.max<double>(
              1,
              size.width - marginLeft - marginRight,
            );
            if (local.dx < marginLeft || local.dx > marginLeft + plotW) {
              _hoveredIndex.value = null;
              return;
            }
            final x = scaleUtc(
              domain: [_sfTemps.first.date, _sfTemps.last.date],
              range: [marginLeft, marginLeft + plotW],
            );
            final target = x.invert(local.dx);
            final i = _bisector
                .center(_sfTemps, target)
                .clamp(0, _sfTemps.length - 1);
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
                painter: _GradientEncodingPainter(
                  ramp: _ramp,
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
          'Built with flutter_d3_scale_port (scaleUtc, scaleLinear, '
          'scaleSequential), flutter_d3_scale_chromatic_port '
          '(interpolateTurbo, interpolateRdYlBu, interpolateViridis, '
          'interpolateInferno), flutter_d3_shape_port, and a vertical '
          'ui.Gradient.linear shader.',
    );
  }
}

class _GradientEncodingPainter({
  required final _GradientRamp ramp,
  required final ValueNotifier<int?> hoveredIndex,
  required final ColorScheme colorScheme,
  required final AxisPaintCache axisCache,
}) extends CustomPainter {
  this : super(repaint: hoveredIndex);

  static final d3fmt.NumberFormat _yFmt = d3fmt.format('.0f');

  @override
  void paint(Canvas canvas, Size size) {
    const marginLeft = 56.0;
    const marginRight = 46.0;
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
      domain: [_sfTemps.first.date, _sfTemps.last.date],
      range: [0, plotWidth],
    );
    final ext = d3arr.extentBy<_SfTempPoint, double>(_sfTemps, (d) => d.tempF)!;
    final y = scaleLinear(
      domain: [ext.$1 - 2, ext.$2 + 2],
      range: [plotHeight, 0],
    )..nice();

    final colorScale = scaleSequential<Color>(
      _rampInterpolator(ramp),
      domain: [ext.$1, ext.$2],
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
      ..tickFormat = ((v) => '${_yFmt(v)}°F');
    final bottomAxis = Axis.time(AxisOrientation.bottom, x)
      ..ticksCount(math.max(4, (plotWidth / 90).floor()))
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

    // Sample vertical gradient aligned to data temperature extent in Y pixels.
    final yTop = y(ext.$2);
    final yBottom = y(ext.$1);
    const sampleCount = 24;
    final stops = <double>[
      for (var i = 0; i <= sampleCount; i++) i / sampleCount,
    ];
    final colors = <Color>[
      for (var i = 0; i <= sampleCount; i++)
        colorScale(ext.$2 - (ext.$2 - ext.$1) * (i / sampleCount)),
    ];

    final verticalShader = ui.Gradient.linear(
      Offset(0, yTop),
      Offset(0, yBottom),
      colors,
      stops,
    );

    canvas
      ..save()
      ..translate(marginLeft, marginTop);

    final lineGen = line<_SfTempPoint>()
      ..x = ((d, _, _) => x(d.date))
      ..y = ((d, _, _) => y(d.tempF))
      ..curve = curveMonotoneX;

    canvas.drawPath(
      lineGen.toUiPath(_sfTemps),
      Paint()
        ..shader = verticalShader
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );

    // Vertical colorbar legend on the right margin.
    final barRect = Rect.fromLTWH(
      plotWidth + 14,
      yTop,
      10,
      math.max<double>(1, yBottom - yTop),
    );
    canvas
      ..drawRRect(
        RRect.fromRectAndRadius(barRect, const Radius.circular(5)),
        Paint()..shader = verticalShader,
      )
      ..drawRRect(
        RRect.fromRectAndRadius(barRect, const Radius.circular(5)),
        Paint()
          ..color = colorScheme.outlineVariant
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8,
      );

    final idx = hoveredIndex.value;
    if (idx != null) {
      final pt = _sfTemps[idx];
      final px = x(pt.date);
      final py = y(pt.tempF);
      final ptColor = colorScale(pt.tempF);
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
        ..drawCircle(Offset(px, py), 4.5, Paint()..color = ptColor);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _GradientEncodingPainter oldDelegate) =>
      ramp != oldDelegate.ramp || colorScheme != oldDelegate.colorScheme;
}
