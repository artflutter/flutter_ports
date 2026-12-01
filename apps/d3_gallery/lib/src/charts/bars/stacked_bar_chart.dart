// Original code, not ported from D3: Stacked bar chart example (@d3/stacked-bar-chart/2).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_axis_port/flutter_d3_axis_port.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:flutter_d3_shape_port/flutter_d3_shape_port.dart';
import 'package:material_ui/material_ui.dart' hide Axis;

const List<String> _ageGroups = [
  '<10',
  '10–19',
  '20–29',
  '30–39',
  '40–49',
  '50–59',
  '60–69',
  '70–79',
  '≥80',
];

final class const _StateAgeRow(
  final String state,
  final String name,
  final List<double> counts,
) {
  double countFor(String key) => counts[_ageGroups.indexOf(key)];

  double totalFor(Iterable<String> keys) {
    var sum = 0.0;
    for (final k in keys) {
      sum += countFor(k);
    }
    return sum;
  }
}

/// US state population (in people) by age group (representative Census values).
const List<_StateAgeRow> _stateAgeData = [
  _StateAgeRow('CA', 'California', [
    4810000,
    5120000,
    5890000,
    5620000,
    5110000,
    4940000,
    3960000,
    2280000,
    1380000,
  ]),
  _StateAgeRow('TX', 'Texas', [
    4120000,
    4180000,
    4210000,
    4090000,
    3680000,
    3380000,
    2690000,
    1490000,
    780000,
  ]),
  _StateAgeRow('FL', 'Florida', [
    2280000,
    2410000,
    2680000,
    2690000,
    2660000,
    2880000,
    2720000,
    1940000,
    1120000,
  ]),
  _StateAgeRow('NY', 'New York', [
    2210000,
    2360000,
    2820000,
    2680000,
    2510000,
    2680000,
    2220000,
    1310000,
    810000,
  ]),
  _StateAgeRow('PA', 'Pennsylvania', [
    1410000,
    1570000,
    1690000,
    1620000,
    1580000,
    1810000,
    1610000,
    980000,
    590000,
  ]),
  _StateAgeRow('IL', 'Illinois', [
    1520000,
    1640000,
    1760000,
    1740000,
    1640000,
    1690000,
    1410000,
    820000,
    480000,
  ]),
  _StateAgeRow('OH', 'Ohio', [
    1380000,
    1490000,
    1560000,
    1490000,
    1450000,
    1610000,
    1430000,
    850000,
    480000,
  ]),
  _StateAgeRow('GA', 'Georgia', [
    1360000,
    1440000,
    1490000,
    1420000,
    1390000,
    1360000,
    1090000,
    620000,
    310000,
  ]),
  _StateAgeRow('NC', 'North Carolina', [
    1240000,
    1340000,
    1420000,
    1350000,
    1340000,
    1380000,
    1180000,
    720000,
    370000,
  ]),
  _StateAgeRow('MI', 'Michigan', [
    1140000,
    1270000,
    1360000,
    1240000,
    1220000,
    1390000,
    1260000,
    740000,
    410000,
  ]),
  _StateAgeRow('NJ', 'New Jersey', [
    1030000,
    1120000,
    1140000,
    1180000,
    1200000,
    1280000,
    1040000,
    610000,
    360000,
  ]),
  _StateAgeRow('VA', 'Virginia', [
    1020000,
    1080000,
    1180000,
    1170000,
    1110000,
    1140000,
    960000,
    560000,
    290000,
  ]),
  _StateAgeRow('WA', 'Washington', [
    920000,
    930000,
    1080000,
    1110000,
    980000,
    980000,
    880000,
    510000,
    260000,
  ]),
  _StateAgeRow('AZ', 'Arizona', [
    880000,
    940000,
    1010000,
    950000,
    880000,
    890000,
    840000,
    590000,
    310000,
  ]),
  _StateAgeRow('MA', 'Massachusetts', [
    730000,
    830000,
    990000,
    940000,
    870000,
    960000,
    820000,
    490000,
    290000,
  ]),
  _StateAgeRow('TN', 'Tennessee', [
    820000,
    860000,
    930000,
    890000,
    870000,
    910000,
    800000,
    490000,
    250000,
  ]),
  _StateAgeRow('IN', 'Indiana', [
    850000,
    900000,
    920000,
    860000,
    830000,
    880000,
    760000,
    450000,
    240000,
  ]),
  _StateAgeRow('MO', 'Missouri', [
    750000,
    790000,
    830000,
    790000,
    740000,
    830000,
    740000,
    450000,
    240000,
  ]),
];

final List<Color> _spectralPalette = schemeSpectral[_ageGroups.length]!
    .toUiColors();

final class const _StackedBarHover(
  final _StateAgeRow row,
  final String? ageGroup,
);

/// Live miniature thumbnail for the Stacked bar chart gallery card.
class const StackedBarThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [StackedBarThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _StackedBarThumbnailPainter(axisColor: scheme.outlineVariant),
    );
  }
}

class _StackedBarThumbnailPainter({required final Color axisColor})
    extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const padX = 8.0;
    const padTop = 8.0;
    const padBottom = 10.0;
    final w = math.max<double>(1, size.width - padX * 2);
    final h = math.max<double>(1, size.height - padTop - padBottom);

    final subset = _stateAgeData.take(12).toList();
    final gen = stack<_StateAgeRow, String>(keys: _ageGroups)
      ..value = ((d, k, _, _) => d.countFor(k));
    final series = gen(subset);

    var maxY = 0.0;
    for (final layer in series) {
      for (final pt in layer.points) {
        if (pt.y1 > maxY) maxY = pt.y1;
      }
    }

    final x = scaleBand<String>(
      domain: [for (final d in subset) d.state],
      range: [padX, padX + w],
    )..padding = 0.16;
    final y = scaleLinear(domain: [0, maxY], range: [padTop + h, padTop]);

    final bw = x.bandwidth;
    final paint = Paint()..style = PaintingStyle.fill;
    for (var sIdx = 0; sIdx < series.length; sIdx++) {
      paint.color = _spectralPalette[sIdx % _spectralPalette.length];
      final layer = series[sIdx];
      for (final pt in layer.points) {
        final bx = x(pt.data.state);
        if (bx == null) continue;
        final top = y(pt.y1);
        final bottom = y(pt.y0);
        canvas.drawRect(Rect.fromLTRB(bx, top, bx + bw, bottom), paint);
      }
    }

    canvas.drawLine(
      Offset(padX, padTop + h),
      Offset(padX + w, padTop + h),
      Paint()
        ..color = axisColor
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(covariant _StackedBarThumbnailPainter oldDelegate) =>
      axisColor != oldDelegate.axisColor;
}

/// Interactive Stacked bar chart visualization (`@d3/stacked-bar-chart/2`).
class const StackedBarPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [StackedBarPage].
  this;

  @override
  State<StackedBarPage> createState() => _StackedBarPageState();
}

class _StackedBarPageState() extends State<StackedBarPage> {
  final Set<String> _enabledAges = Set<String>.of(_ageGroups);
  final ValueNotifier<_StackedBarHover?> _hover =
      ValueNotifier<_StackedBarHover?>(null);
  final AxisPaintCache _axisCache = AxisPaintCache();
  final d3fmt.NumberFormat _siFmt = d3fmt.format('.2s');
  final d3fmt.NumberFormat _pctFmt = d3fmt.format('.1%');

  @override
  void dispose() {
    _hover.dispose();
    super.dispose();
  }

  void _toggleAge(String age) {
    setState(() {
      if (_enabledAges.contains(age)) {
        if (_enabledAges.length > 1) {
          _enabledAges.remove(age);
        }
      } else {
        _enabledAges.add(age);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final activeKeys = [
      for (final k in _ageGroups)
        if (_enabledAges.contains(k)) k,
    ];
    final sortedData = List<_StateAgeRow>.of(
      _stateAgeData,
    )..sort((a, b) => b.totalFor(activeKeys).compareTo(a.totalFor(activeKeys)));
    final scheme = Theme.of(context).colorScheme;

    return GalleryChartScaffold(
      entry: widget.entry,
      controls: Wrap(
        spacing: 6,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'Age groups',
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          for (var i = 0; i < _ageGroups.length; i++)
            FilterChip(
              avatar: CircleAvatar(
                radius: 5,
                backgroundColor: _spectralPalette[i],
              ),
              label: Text(_ageGroups[i]),
              selected: _enabledAges.contains(_ageGroups[i]),
              showCheckmark: false,
              onSelected: (_) => _toggleAge(_ageGroups[i]),
            ),
          if (_enabledAges.length < _ageGroups.length)
            ActionChip(
              label: const Text('All'),
              onPressed: () => setState(() => _enabledAges.addAll(_ageGroups)),
            ),
        ],
      ),
      readout: ValueListenableBuilder<_StackedBarHover?>(
        valueListenable: _hover,
        builder: (context, hover, _) {
          if (hover == null) {
            return Text(
              'Hover or tap any stacked segment to inspect population by '
              'state and age group. Toggle chips above to filter bands.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            );
          }
          final row = hover.row;
          final total = row.totalFor(activeKeys);
          final age = hover.ageGroup;
          final ageVal = age == null ? null : row.countFor(age);
          return Wrap(
            spacing: 12,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '${row.name} (${row.state})',
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              if (age != null && ageVal != null) ...[
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: _spectralPalette[_ageGroups.indexOf(age)],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Text(
                  'Age $age: ${_siFmt(ageVal)} '
                  '(${total > 0 ? _pctFmt(ageVal / total) : '0%'})',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontFamily: 'monospace',
                    color: scheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
              Text(
                'Selected total: ${_siFmt(total)}',
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          );
        },
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          final gen = stack<_StateAgeRow, String>(keys: activeKeys)
            ..value = ((d, k, _, _) => d.countFor(k));
          final series = gen(sortedData);

          var maxY = 0.0;
          for (final layer in series) {
            for (final pt in layer.points) {
              if (pt.y1 > maxY) maxY = pt.y1;
            }
          }

          void updateHover(Offset pos) {
            const left = 54.0;
            const right = 20.0;
            const top = 20.0;
            const bottom = 36.0;
            final plotW = math.max<double>(40, size.width - left - right);
            final plotH = math.max<double>(40, size.height - top - bottom);
            if (pos.dx < left ||
                pos.dx > left + plotW ||
                pos.dy < top ||
                pos.dy > top + plotH) {
              _hover.value = null;
              return;
            }
            final x = scaleBand<String>(
              domain: [for (final d in sortedData) d.state],
              range: [left, left + plotW],
            )..padding = 0.14;
            final step = x.step;
            if (step <= 0) {
              _hover.value = null;
              return;
            }
            final idx = ((pos.dx - left) / step).floor().clamp(
              0,
              sortedData.length - 1,
            );
            final y = scaleLinear(
              domain: [0, math.max<double>(1, maxY)],
              range: [top + plotH, top],
            )..nice();

            String? hitKey;
            for (final layer in series) {
              final pt = layer.points[idx];
              final yTop = y(pt.y1);
              final yBot = y(pt.y0);
              if (pos.dy >= yTop && pos.dy <= yBot) {
                hitKey = layer.key;
                break;
              }
            }
            _hover.value = _StackedBarHover(sortedData[idx], hitKey);
          }

          return MouseRegion(
            onHover: (e) => updateHover(e.localPosition),
            onExit: (_) => _hover.value = null,
            child: GestureDetector(
              onTapDown: (d) => updateHover(d.localPosition),
              child: CustomPaint(
                size: size,
                painter: _StackedBarPainter(
                  data: sortedData,
                  series: series,
                  maxY: maxY,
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
          'Built with flutter_d3_shape_port (stack), flutter_d3_scale_port '
          '(scaleBand, scaleLinear), flutter_d3_axis_port (Axis.bottom, '
          'Axis.left), flutter_d3_scale_chromatic_port (schemeSpectral), '
          "and flutter_d3_format_port (format('.2s')).",
    );
  }
}

class _StackedBarPainter({
  required final List<_StateAgeRow> data,
  required final List<StackSeries<_StateAgeRow, String>> series,
  required final double maxY,
  required final ValueNotifier<_StackedBarHover?> hover,
  required final ColorScheme colorScheme,
  required final AxisPaintCache axisCache,
}) extends CustomPainter {
  this : super(repaint: hover);

  static final d3fmt.NumberFormat _yFmt = d3fmt.format('.2s');

  @override
  void paint(Canvas canvas, Size size) {
    const marginLeft = 54.0;
    const marginRight = 20.0;
    const marginTop = 20.0;
    const marginBottom = 36.0;

    final plotW = math.max<double>(40, size.width - marginLeft - marginRight);
    final plotH = math.max<double>(40, size.height - marginTop - marginBottom);

    final x = scaleBand<String>(
      domain: [for (final d in data) d.state],
      range: [0, plotW],
    )..padding = 0.14;
    final y = scaleLinear(
      domain: [0, math.max<double>(1, maxY)],
      range: [plotH, 0],
    )..nice();

    final domainColor = colorScheme.onSurface.withValues(alpha: 0.65);
    final gridColor = colorScheme.outlineVariant.withValues(alpha: 0.55);
    final labelStyle = TextStyle(
      color: colorScheme.onSurface.withValues(alpha: 0.85),
      fontSize: 11,
      fontFamily: 'sans-serif',
    );

    final leftAxis = Axis.linear(AxisOrientation.left, y)
      ..ticksCount(6)
      ..tickSizeOuter = 0
      ..tickFormat = _yFmt.call;
    final bottomAxis = Axis.band<String>(AxisOrientation.bottom, x)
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
        gridLength: plotW,
      ),
    );

    final h = hover.value;
    final bw = x.bandwidth;
    final paint = Paint()..style = PaintingStyle.fill;
    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..color = colorScheme.onSurface
      ..strokeWidth = 1.6;

    Rect? highlightedRect;

    for (final layer in series) {
      final colorIdx = _ageGroups.indexOf(layer.key);
      final baseColor = _spectralPalette[colorIdx % _spectralPalette.length];
      for (final pt in layer.points) {
        final bx = x(pt.data.state);
        if (bx == null) continue;
        final top = y(pt.y1);
        final bottom = y(pt.y0);
        final isStateHovered = h?.row.state == pt.data.state;
        final isSegHovered = isStateHovered && h?.ageGroup == layer.key;
        final alpha = h == null
            ? 1.0
            : isSegHovered
            ? 1.0
            : isStateHovered
            ? 0.85
            : 0.4;
        paint.color = baseColor.withValues(alpha: alpha);
        final rect = Rect.fromLTRB(
          marginLeft + bx,
          marginTop + top,
          marginLeft + bx + bw,
          marginTop + bottom,
        );
        canvas.drawRect(rect, paint);
        if (isSegHovered) highlightedRect = rect;
      }
    }

    if (highlightedRect != null) {
      canvas.drawRect(highlightedRect, strokePaint);
    }

    paintAxis(
      canvas,
      bottomAxis.layout(),
      origin: Offset(marginLeft, marginTop + plotH),
      cache: axisCache,
      style: AxisStyle(domainColor: domainColor, labelStyle: labelStyle),
    );
  }

  @override
  bool shouldRepaint(covariant _StackedBarPainter oldDelegate) =>
      data != oldDelegate.data ||
      series != oldDelegate.series ||
      colorScheme != oldDelegate.colorScheme;
}
