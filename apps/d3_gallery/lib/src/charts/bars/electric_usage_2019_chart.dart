// Original code, not ported from D3: Electric usage, 2019 (@mbostock/electric-usage-2019).

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_axis_port/flutter_d3_axis_port.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:material_ui/material_ui.dart' hide Axis;

const int _daysIn2019 = 365;
const int _hoursInDay = 24;

const List<int> _monthStartDays = [
  0,
  31,
  59,
  90,
  120,
  151,
  181,
  212,
  243,
  273,
  304,
  334,
];

const List<String> _monthShort = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

const List<String> _weekdayShort = [
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

enum _UsageColormap(final String label) {
  ylGnBu('YlGnBu'),
  inferno('Inferno'),
  viridis('Viridis'),
  turbo('Turbo'),
}

Color Function(double) _colormapInterpolator(_UsageColormap map) =>
    switch (map) {
      _UsageColormap.ylGnBu => interpolateYlGnBu.toUiColorInterpolator(),
      _UsageColormap.inferno => interpolateInferno.toUiColorInterpolator(),
      _UsageColormap.viridis => interpolateViridis.toUiColorInterpolator(),
      _UsageColormap.turbo => interpolateTurbo.toUiColorInterpolator(),
    };

final class const _HoveredHour(
  final int dayIndex,
  final int hour,
  final double kwh,
  final double dayTotal,
);

/// Synthetic 2019 hourly household electricity demand (365 days × 24 hours,
/// in kWh), modeled after `@mbostock/electric-usage-2019`.
final ({Float64List grid, Float64List dailyTotals, double maxKwh}) _usage2019 =
    _buildElectricUsage2019();

({Float64List grid, Float64List dailyTotals, double maxKwh})
_buildElectricUsage2019() {
  final rng = math.Random(2019);
  final grid = Float64List(_daysIn2019 * _hoursInDay);
  final totals = Float64List(_daysIn2019);
  var maxKwh = 0.0;

  for (var d = 0; d < _daysIn2019; d++) {
    final date = DateTime.utc(2019).add(Duration(days: d));
    final isWeekend =
        date.weekday == DateTime.saturday || date.weekday == DateTime.sunday;
    // Summer cooling season peaks mid-July to mid-September.
    final summerWave = math.exp(-math.pow((d - 222) / 52, 2));
    // Two distinct August/September heatwaves.
    final heatwave1 = 1.45 * math.exp(-math.pow((d - 208) / 4.2, 2));
    final heatwave2 = 1.25 * math.exp(-math.pow((d - 246) / 3.8, 2));
    // Winter heating bump in January and December.
    final winterWave =
        0.45 * math.exp(-math.pow(d / 36, 2)) +
        0.5 * math.exp(-math.pow((d - 355) / 30, 2));
    // Away on a 9-day vacation in late June (low baseline load).
    final isVacation = d >= 166 && d <= 174;

    var daySum = 0.0;
    for (var h = 0; h < _hoursInDay; h++) {
      final base = 0.32 + 0.08 * rng.nextDouble();
      double val;
      if (isVacation) {
        val = base + 0.06 * math.sin(h * math.pi / 12).abs();
      } else {
        final morningCenter = isWeekend ? 9.5 : 7.5;
        final morningBump =
            (0.62 + winterWave * 0.65) *
            math.exp(-math.pow((h - morningCenter) / 1.9, 2));
        final middayAc =
            (1.15 * summerWave + heatwave1 + heatwave2) *
            math.exp(-math.pow((h - 15.8) / 3.2, 2));
        final eveningPeak =
            (1.25 + 0.75 * summerWave + 0.6 * winterWave) *
            math.exp(-math.pow((h - 19.6) / 2.4, 2));
        final evCharge = (d % 3 == 0 && h >= 22)
            ? 0.95 + 0.35 * rng.nextDouble()
            : 0.0;
        final noise = 0.84 + 0.32 * rng.nextDouble();
        val = (base + (morningBump + middayAc + eveningPeak) * noise + evCharge)
            .clamp(0.2, 5.2);
      }
      grid[d * _hoursInDay + h] = val;
      daySum += val;
      if (val > maxKwh) maxKwh = val;
    }
    totals[d] = daySum;
  }
  return (grid: grid, dailyTotals: totals, maxKwh: maxKwh);
}

String _formatHourLabel(int hour) {
  if (hour == 0) return '12 AM';
  if (hour < 12) return '$hour AM';
  if (hour == 12) return '12 PM';
  return '${hour - 12} PM';
}

String _formatDayIndex(int dayIndex) {
  final date = DateTime.utc(2019).add(Duration(days: dayIndex));
  final wd = _weekdayShort[date.weekday - 1];
  final m = _monthShort[date.month - 1];
  return '$wd, $m ${date.day}, 2019';
}

/// Live miniature thumbnail for the Electric usage 2019 gallery card.
class const ElectricUsage2019Thumbnail({super.key}) extends StatelessWidget {
  /// Creates an [ElectricUsage2019Thumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _ElectricUsageThumbnailPainter());
  }
}

class _ElectricUsageThumbnailPainter() extends CustomPainter {
  // Stride every 4 days for fast, crisp thumbnail rendering.
  static const int _step = 4;
  static final int _cols = (_daysIn2019 / _step).ceil();

  /// One ARGB color per vertex (6 vertices per cell), computed once.
  static final Int32List _colors = _buildColors();

  /// The cell mesh of the last thumbnail size.
  static final Map<Size, ui.Vertices> _verticesBySize = {};

  static Int32List _buildColors() {
    final color = scaleSequential<Color>(
      interpolateYlGnBu.toUiColorInterpolator(),
      domain: [0, _usage2019.maxKwh],
    )..clamp = true;
    final colors = Int32List(_cols * _hoursInDay * 6);
    var i = 0;
    for (var ci = 0; ci < _cols; ci++) {
      final d = math.min(_daysIn2019 - 1, ci * _step);
      for (var hr = 0; hr < _hoursInDay; hr++) {
        final argb = color(_usage2019.grid[d * _hoursInDay + hr]).toARGB32();
        colors.fillRange(i, i + 6, argb);
        i += 6;
      }
    }
    return colors;
  }

  @override
  void paint(Canvas canvas, Size size) {
    var vertices = _verticesBySize[size];
    if (vertices == null) {
      const padX = 6.0;
      const padY = 8.0;
      final w = math.max<double>(1, size.width - padX * 2);
      final h = math.max<double>(1, size.height - padY * 2);
      final cellW = w / _cols;
      final cellH = h / _hoursInDay;
      final positions = Float32List(_cols * _hoursInDay * 12);
      var q = 0;
      for (var ci = 0; ci < _cols; ci++) {
        for (var hr = 0; hr < _hoursInDay; hr++) {
          final l = padX + ci * cellW;
          final t = padY + hr * cellH;
          _putQuad(positions, q++, l, t, l + cellW + 0.4, t + cellH + 0.3);
        }
      }
      vertices = ui.Vertices.raw(
        ui.VertexMode.triangles,
        positions,
        colors: _colors,
      );
      _verticesBySize
        ..clear()
        ..[size] = vertices;
    }
    canvas.drawVertices(vertices, BlendMode.dst, Paint());
  }

  @override
  bool shouldRepaint(covariant _ElectricUsageThumbnailPainter oldDelegate) =>
      false;
}

/// Writes the two triangles of the rectangle [l], [t], [r], [b] as quad
/// number [quad] into [positions] (12 floats per quad).
void _putQuad(
  Float32List positions,
  int quad,
  double l,
  double t,
  double r,
  double b,
) {
  final p = quad * 12;
  positions[p] = l;
  positions[p + 1] = t;
  positions[p + 2] = r;
  positions[p + 3] = t;
  positions[p + 4] = r;
  positions[p + 5] = b;
  positions[p + 6] = l;
  positions[p + 7] = t;
  positions[p + 8] = r;
  positions[p + 9] = b;
  positions[p + 10] = l;
  positions[p + 11] = b;
}

/// The band scales of the page heatmap for one chart size.
final class const _UsageBands(
  final ScaleBand<int> x,
  final ScaleBand<int> y,
  final double plotW,
  final double plotH,
);

const double _marginLeft = 58;
const double _marginRight = 20;
const double _marginTop = 34;
const double _marginBottom = 20;

/// The band scales of the last page size.
final Map<Size, _UsageBands> _bandsBySize = {};

_UsageBands _usageBands(Size size) {
  final cached = _bandsBySize[size];
  if (cached != null) return cached;
  final plotW = math.max<double>(40, size.width - _marginLeft - _marginRight);
  final plotH = math.max<double>(40, size.height - _marginTop - _marginBottom);
  final bands = _UsageBands(
    scaleBand<int>(
      domain: List<int>.generate(_daysIn2019, (i) => i),
      range: [0, plotW],
    ),
    scaleBand<int>(
      domain: List<int>.generate(_hoursInDay, (i) => i),
      range: [0, plotH],
    )..paddingInner = 0.06,
    plotW,
    plotH,
  );
  _bandsBySize
    ..clear()
    ..[size] = bands;
  return bands;
}

/// Interactive Electric usage 2019 heatmap (`@mbostock/electric-usage-2019`).
class const ElectricUsage2019Page({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates an [ElectricUsage2019Page].
  this;

  @override
  State<ElectricUsage2019Page> createState() => _ElectricUsage2019PageState();
}

class _ElectricUsage2019PageState() extends State<ElectricUsage2019Page> {
  _UsageColormap _colormap = _UsageColormap.ylGnBu;
  final ValueNotifier<_HoveredHour?> _hovered = ValueNotifier<_HoveredHour?>(
    null,
  );
  final AxisPaintCache _axisCache = AxisPaintCache();
  final d3fmt.NumberFormat _kwhFmt = d3fmt.format('.2f');
  final d3fmt.NumberFormat _totFmt = d3fmt.format('.1f');

  @override
  void dispose() {
    _hovered.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colorScale = scaleSequential<Color>(
      _colormapInterpolator(_colormap),
      domain: [0, _usage2019.maxKwh],
    )..clamp = true;

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 480,
      controls: Wrap(
        spacing: 10,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'Colormap',
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          for (final cmap in _UsageColormap.values)
            ChoiceChip(
              label: Text(cmap.label),
              selected: _colormap == cmap,
              onSelected: (_) => setState(() => _colormap = cmap),
            ),
          const SizedBox(width: 6),
          _SequentialUsageLegend(
            colormap: _colormap,
            maxKwh: _usage2019.maxKwh,
            colorScheme: scheme,
          ),
        ],
      ),
      readout: ValueListenableBuilder<_HoveredHour?>(
        valueListenable: _hovered,
        builder: (context, item, _) {
          if (item == null) {
            return Text(
              'Hover or tap any hour × day cell to inspect electricity demand '
              '(365 days × 24 hours, 8,760 hourly readings).',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            );
          }
          return Wrap(
            spacing: 12,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 11,
                    height: 11,
                    decoration: BoxDecoration(
                      color: colorScale(item.kwh),
                      borderRadius: BorderRadius.circular(2),
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${_formatDayIndex(item.dayIndex)} · '
                    '${_formatHourLabel(item.hour)}',
                    style: Theme.of(context).textTheme.labelLarge
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              Text(
                '${_kwhFmt(item.kwh)} kWh',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'Daily total ${_totFmt(item.dayTotal)} kWh',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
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
          final bands = _usageBands(size);
          final plotW = bands.plotW;
          final plotH = bands.plotH;

          void hitTest(Offset local) {
            final lx = local.dx - _marginLeft;
            final ly = local.dy - _marginTop;
            if (lx < 0 || lx > plotW || ly < 0 || ly > plotH) {
              _hovered.value = null;
              return;
            }
            final day = ((lx / plotW) * _daysIn2019).floor().clamp(
              0,
              _daysIn2019 - 1,
            );
            final hour = ((ly / plotH) * _hoursInDay).floor().clamp(
              0,
              _hoursInDay - 1,
            );
            _hovered.value = _HoveredHour(
              day,
              hour,
              _usage2019.grid[day * _hoursInDay + hour],
              _usage2019.dailyTotals[day],
            );
          }

          return MouseRegion(
            onHover: (e) => hitTest(e.localPosition),
            onExit: (_) => _hovered.value = null,
            child: GestureDetector(
              onTapDown: (d) => hitTest(d.localPosition),
              child: CustomPaint(
                size: size,
                painter: _ElectricUsagePainter(
                  colormap: _colormap,
                  colorScheme: scheme,
                  axisCache: _axisCache,
                ),
                foregroundPainter: _ElectricUsageHoverPainter(
                  hovered: _hovered,
                  colorScheme: scheme,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_scale_port (scaleBand, scaleSequential), '
          'flutter_d3_scale_chromatic_port (interpolateYlGnBu, '
          'interpolateInferno, interpolateViridis, interpolateTurbo), '
          'flutter_d3_axis_port (Axis.top, Axis.left, paintAxis), and '
          'flutter_d3_format_port (format).',
    );
  }
}

class _ElectricUsagePainter({
  required final _UsageColormap colormap,
  required final ColorScheme colorScheme,
  required final AxisPaintCache axisCache,
}) extends CustomPainter {
  /// Vertex colors (6 per cell) for each colormap, computed once.
  static final Map<_UsageColormap, Int32List> _colorsByMap = {};

  /// The cell positions of the last page size.
  static final Map<Size, Float32List> _positionsBySize = {};

  static Int32List _colorsOf(_UsageColormap colormap) =>
      _colorsByMap.putIfAbsent(colormap, () {
        final colorScale = scaleSequential<Color>(
          _colormapInterpolator(colormap),
          domain: [0, _usage2019.maxKwh],
        )..clamp = true;
        final colors = Int32List(_daysIn2019 * _hoursInDay * 6);
        for (var i = 0; i < _daysIn2019 * _hoursInDay; i++) {
          final argb = colorScale(_usage2019.grid[i]).toARGB32();
          colors.fillRange(i * 6, i * 6 + 6, argb);
        }
        return colors;
      });

  static Float32List _positionsOf(Size size, _UsageBands bands) {
    final cached = _positionsBySize[size];
    if (cached != null) return cached;
    final x = bands.x;
    final y = bands.y;
    final cellW = x.bandwidth;
    final cellH = math.max<double>(1, y.bandwidth);
    final positions = Float32List(_daysIn2019 * _hoursInDay * 12);
    for (var d = 0; d < _daysIn2019; d++) {
      final l = _marginLeft + (x(d) ?? 0);
      for (var hr = 0; hr < _hoursInDay; hr++) {
        final t = _marginTop + (y(hr) ?? 0);
        _putQuad(
          positions,
          d * _hoursInDay + hr,
          l,
          t,
          l + cellW + 0.35,
          t + cellH,
        );
      }
    }
    _positionsBySize
      ..clear()
      ..[size] = positions;
    return positions;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final bands = _usageBands(size);
    final x = bands.x;
    final y = bands.y;
    final plotH = bands.plotH;

    final domainColor = colorScheme.onSurface.withValues(alpha: 0.65);
    final labelStyle = TextStyle(
      color: colorScheme.onSurface.withValues(alpha: 0.82),
      fontSize: 10.5,
      fontFamily: 'sans-serif',
    );

    final topAxis = Axis.top(x.toAxisScale())
      ..tickValues = _monthStartDays
      ..tickSizeOuter = 0
      ..tickFormat = ((d) {
        final idx = _monthStartDays.indexOf(d);
        return idx >= 0 ? _monthShort[idx] : '';
      });

    final leftAxis = Axis.left(y.toAxisScale())
      ..tickValues = const [0, 3, 6, 9, 12, 15, 18, 21]
      ..tickSizeOuter = 0
      ..tickFormat = _formatHourLabel;

    paintAxis(
      canvas,
      topAxis.layout(),
      origin: const Offset(_marginLeft, _marginTop),
      cache: axisCache,
      style: AxisStyle(
        domainColor: domainColor,
        showDomain: false,
        labelStyle: labelStyle,
      ),
    );

    paintAxis(
      canvas,
      leftAxis.layout(),
      origin: const Offset(_marginLeft, _marginTop),
      cache: axisCache,
      style: AxisStyle(
        domainColor: domainColor,
        showDomain: false,
        labelStyle: labelStyle,
      ),
    );

    // Draw 365 × 24 heatmap cells as one vertex mesh.
    canvas.drawVertices(
      ui.Vertices.raw(
        ui.VertexMode.triangles,
        _positionsOf(size, bands),
        colors: _colorsOf(colormap),
      ),
      BlendMode.dst,
      Paint(),
    );

    // Subtle month separator hairlines.
    final sepPaint = Paint()
      ..color = colorScheme.surfaceContainerLowest.withValues(alpha: 0.4)
      ..strokeWidth = 0.8;
    for (var m = 1; m < _monthStartDays.length; m++) {
      final mx = x(_monthStartDays[m]);
      if (mx == null) continue;
      canvas.drawLine(
        Offset(_marginLeft + mx, _marginTop),
        Offset(_marginLeft + mx, _marginTop + plotH),
        sepPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ElectricUsagePainter oldDelegate) =>
      colormap != oldDelegate.colormap ||
      colorScheme != oldDelegate.colorScheme;
}

/// Draws the hover crosshair and cell highlight over the heatmap, so a hover
/// repaints only this layer.
class _ElectricUsageHoverPainter({
  required final ValueNotifier<_HoveredHour?> hovered,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  this : super(repaint: hovered);

  @override
  void paint(Canvas canvas, Size size) {
    final item = hovered.value;
    if (item == null) return;
    final bands = _usageBands(size);
    final bx = bands.x(item.dayIndex);
    final by = bands.y(item.hour);
    if (bx == null || by == null) return;
    final cellW = bands.x.bandwidth;
    final cellH = bands.y.bandwidth;
    final guide = Paint()
      ..color = colorScheme.onSurface.withValues(alpha: 0.45)
      ..strokeWidth = 1;
    canvas
      ..drawLine(
        Offset(_marginLeft + bx + cellW / 2, _marginTop),
        Offset(_marginLeft + bx + cellW / 2, _marginTop + bands.plotH),
        guide,
      )
      ..drawLine(
        Offset(_marginLeft, _marginTop + by + cellH / 2),
        Offset(_marginLeft + bands.plotW, _marginTop + by + cellH / 2),
        guide,
      )
      ..drawRect(
        Rect.fromLTWH(
          _marginLeft + bx - 1,
          _marginTop + by - 1,
          cellW + 2,
          cellH + 2,
        ),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8
          ..color = colorScheme.onSurface,
      );
  }

  @override
  bool shouldRepaint(covariant _ElectricUsageHoverPainter oldDelegate) =>
      hovered != oldDelegate.hovered || colorScheme != oldDelegate.colorScheme;
}

class const _SequentialUsageLegend({
  required final _UsageColormap colormap,
  required final double maxKwh,
  required final ColorScheme colorScheme,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final interp = _colormapInterpolator(colormap);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '0 kWh',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            fontFamily: 'monospace',
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: 6),
        Container(
          width: 110,
          height: 10,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: colorScheme.outlineVariant),
            gradient: LinearGradient(
              colors: [for (var i = 0; i <= 10; i++) interp(i / 10)],
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          '${maxKwh.toStringAsFixed(1)} kWh',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            fontFamily: 'monospace',
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
