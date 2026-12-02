// Original code, not ported from D3: Variable-color line (@d3/variable-color-line).

import 'dart:math' as math;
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

enum _WeatherState(final String label, final Color color) {
  clear('Clear', Color(0xFFF59E0B)),
  partlyCloudy('Partly Cloudy', Color(0xFF0EA5E9)),
  overcast('Overcast', Color(0xFF64748B)),
  rain('Rain', Color(0xFF2563EB)),
  storm('Storm', Color(0xFF7C3AED)),
}

final class const _WeatherDay(
  final DateTime date,
  final double tempF,
  final _WeatherState condition,
);

List<_WeatherDay> _generateWeatherSeries() {
  final start = DateTime.utc(2024, 3);
  final rng = math.Random(108);
  final days = <_WeatherDay>[];
  var temp = 56.0;
  var regime = 0.0;

  for (var i = 0; i < 150; i++) {
    final seasonal = 58.0 + 13.5 * math.sin((i - 22) * math.pi / 150);
    regime = regime * 0.72 + (rng.nextDouble() - 0.5) * 1.4;
    final noise = (rng.nextDouble() - 0.5) * 3.4;
    temp = (temp * 0.45 + (seasonal + regime * 4.5 + noise) * 0.55).clamp(
      42.0,
      84.0,
    );

    final _WeatherState state;
    if (regime < -0.58) {
      state = _WeatherState.storm;
    } else if (regime < -0.2) {
      state = _WeatherState.rain;
    } else if (regime < 0.14) {
      state = _WeatherState.overcast;
    } else if (regime < 0.48) {
      state = _WeatherState.partlyCloudy;
    } else {
      state = _WeatherState.clear;
    }

    days.add(_WeatherDay(start.add(Duration(days: i)), temp, state));
  }
  return days;
}

final List<_WeatherDay> _weatherData = _generateWeatherSeries();

/// Adds the hard gradient step [t0]..[t1] in [color] to [stops] and [colors].
///
/// A step that repeats the color of the step before only moves its end stop,
/// so a run of days with one weather state costs two stops, not two per day.
/// The gradient is the same.
void _addColorStep(
  List<double> stops,
  List<Color> colors,
  double t0,
  double t1,
  Color color,
) {
  if (colors.isNotEmpty && colors.last == color) {
    stops.last = t1;
    return;
  }
  stops
    ..add(t0)
    ..add(t1);
  colors
    ..add(color)
    ..add(color);
}

/// Live miniature thumbnail for the Variable-color line gallery card.
class const VariableColorLineThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [VariableColorLineThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _VariableColorThumbPainter(
        axisColor: scheme.outlineVariant,
        devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
      ),
    );
  }
}

class _VariableColorThumbPainter({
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

    final x = scaleUtc(
      domain: [_weatherData.first.date, _weatherData.last.date],
      range: [pad, pad + w],
    );
    final ext = d3arr.extentBy<_WeatherDay, double>(
      _weatherData,
      (d) => d.tempF,
    )!;
    final y = scaleLinear(
      domain: [ext.$1 - 2, ext.$2 + 2],
      range: [pad + h, pad],
    );

    final stops = <double>[];
    final colors = <Color>[];
    for (var i = 0; i < _weatherData.length; i++) {
      final t0 = ((x(_weatherData[i].date) - pad) / w).clamp(0.0, 1.0);
      final t1 = i + 1 < _weatherData.length
          ? ((x(_weatherData[i + 1].date) - pad) / w).clamp(0.0, 1.0)
          : 1.0;
      _addColorStep(stops, colors, t0, t1, _weatherData[i].condition.color);
    }

    final lineGen = line<_WeatherDay>()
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
        lineGen.toUiPath(_weatherData),
        Paint()
          ..shader = ui.Gradient.linear(
            const Offset(pad, 0),
            Offset(pad + w, 0),
            colors,
            stops,
          )
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.1
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      );
  }

  @override
  bool shouldRepaint(covariant _VariableColorThumbPainter oldDelegate) =>
      axisColor != oldDelegate.axisColor ||
      devicePixelRatio != oldDelegate.devicePixelRatio;
}

/// Interactive variable-color weather line chart (`@d3/variable-color-line`).
class const VariableColorLinePage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [VariableColorLinePage].
  this;

  @override
  State<VariableColorLinePage> createState() => _VariableColorLinePageState();
}

class _VariableColorLinePageState() extends State<VariableColorLinePage> {
  _WeatherState? _focusedState;
  bool _smoothCurve = true;
  final ValueNotifier<int?> _hoveredIndex = ValueNotifier<int?>(null);
  final AxisPaintCache _axisCache = AxisPaintCache();
  final d3fmt.NumberFormat _tempFmt = d3fmt.format('.1f');
  final d3tfmt.TimeFormat _dateFmt = d3tfmt.utcFormat('%b %d, %Y');
  final d3arr.Bisector<_WeatherDay, DateTime> _bisector = d3arr
      .bisector<_WeatherDay, DateTime>((d) => d.date);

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
            'Condition',
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          ChoiceChip(
            label: const Text('All'),
            selected: _focusedState == null,
            onSelected: (_) => setState(() => _focusedState = null),
          ),
          for (final state in _WeatherState.values)
            ChoiceChip(
              avatar: CircleAvatar(backgroundColor: state.color, radius: 5),
              label: Text(state.label),
              selected: _focusedState == state,
              onSelected: (_) => setState(
                () => _focusedState = _focusedState == state ? null : state,
              ),
            ),
          const SizedBox(width: 6),
          FilterChip(
            label: const Text('Smooth curve'),
            selected: _smoothCurve,
            onSelected: (v) => setState(() => _smoothCurve = v),
          ),
        ],
      ),
      readout: ValueListenableBuilder<int?>(
        valueListenable: _hoveredIndex,
        builder: (context, idx, _) {
          if (idx == null) {
            return Text(
              'Move pointer across the timeline to inspect daily temperature '
              'and weather state.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            );
          }
          final day = _weatherData[idx];
          return Wrap(
            spacing: 12,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                _dateFmt(day.date),
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              Text(
                '${_tempFmt(day.tempF)}°F',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: day.condition.color.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: day.condition.color.withValues(alpha: 0.65),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: day.condition.color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      day.condition.label,
                      style: Theme.of(context).textTheme.labelSmall
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ],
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
              domain: [_weatherData.first.date, _weatherData.last.date],
              range: [marginLeft, marginLeft + plotW],
            );
            final target = x.invert(local.dx);
            final i = _bisector
                .center(_weatherData, target)
                .clamp(0, _weatherData.length - 1);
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
                painter: _VariableColorChartPainter(
                  focusedState: _focusedState,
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
          'Built with flutter_d3_scale_port (scaleUtc, scaleLinear), '
          'flutter_d3_shape_port (line, curveMonotoneX), flutter_d3_axis_port, '
          'and a piecewise step horizontal ui.Gradient.linear shader encoding '
          'each day segment by weather state.',
    );
  }
}

class _VariableColorChartPainter({
  required final _WeatherState? focusedState,
  required final bool smoothCurve,
  required final ValueNotifier<int?> hoveredIndex,
  required final ColorScheme colorScheme,
  required final AxisPaintCache axisCache,
}) extends CustomPainter {
  this : super(repaint: hoveredIndex);

  static final d3fmt.NumberFormat _yFmt = d3fmt.format('.0f');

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
      domain: [_weatherData.first.date, _weatherData.last.date],
      range: [0, plotWidth],
    );
    final ext = d3arr.extentBy<_WeatherDay, double>(
      _weatherData,
      (d) => d.tempF,
    )!;
    final y = scaleLinear(
      domain: [ext.$1 - 4, ext.$2 + 4],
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
      ..ticksCount(math.max(4, (plotWidth / 110).floor()))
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

    // Piecewise step gradient along X matching Observable's variable-color
    // linearGradient encoding.
    final stops = <double>[];
    final colors = <Color>[];
    for (var i = 0; i < _weatherData.length; i++) {
      final d = _weatherData[i];
      final t0 = (x(d.date) / plotWidth).clamp(0.0, 1.0);
      final t1 = i + 1 < _weatherData.length
          ? (x(_weatherData[i + 1].date) / plotWidth).clamp(0.0, 1.0)
          : 1.0;
      final isMuted = focusedState != null && d.condition != focusedState;
      final segColor = isMuted
          ? colorScheme.outlineVariant.withValues(alpha: 0.35)
          : d.condition.color;
      _addColorStep(stops, colors, t0, t1, segColor);
    }

    final lineGen = line<_WeatherDay>()
      ..x = ((d, _, _) => x(d.date))
      ..y = ((d, _, _) => y(d.tempF))
      ..curve = smoothCurve ? curveMonotoneX : curveLinear;

    canvas.drawPath(
      lineGen.toUiPath(_weatherData),
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(plotWidth, 0),
          colors,
          stops,
        )
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.8
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );

    final idx = hoveredIndex.value;
    if (idx != null) {
      final pt = _weatherData[idx];
      final px = x(pt.date);
      final py = y(pt.tempF);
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
        ..drawCircle(Offset(px, py), 4.5, Paint()..color = pt.condition.color);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _VariableColorChartPainter oldDelegate) =>
      focusedState != oldDelegate.focusedState ||
      smoothCurve != oldDelegate.smoothCurve ||
      colorScheme != oldDelegate.colorScheme;
}
