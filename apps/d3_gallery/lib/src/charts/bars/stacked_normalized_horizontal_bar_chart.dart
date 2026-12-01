// Original code, not ported from D3: Stacked normalized horizontal bar chart example (@d3/stacked-normalized-horizontal-bar/2).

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

  double get total {
    var sum = 0.0;
    for (final v in counts) {
      sum += v;
    }
    return sum;
  }

  double get under20Share => (counts[0] + counts[1]) / total;

  double get over60Share => (counts[6] + counts[7] + counts[8]) / total;
}

/// US state populations by age group including notably young (UT, TX, AK)
/// and notably older (ME, VT, FL, WV) states so 100% shares contrast sharply.
const List<_StateAgeRow> _stateAgeData = [
  _StateAgeRow('UT', 'Utah', [
    530000,
    540000,
    520000,
    470000,
    390000,
    310000,
    250000,
    130000,
    65000,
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
  _StateAgeRow('AK', 'Alaska', [
    102000,
    98000,
    112000,
    109000,
    91000,
    92000,
    78000,
    35000,
    15000,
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
  _StateAgeRow('CO', 'Colorado', [
    680000,
    720000,
    840000,
    870000,
    750000,
    720000,
    630000,
    350000,
    180000,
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
  _StateAgeRow('WV', 'West Virginia', [
    190000,
    210000,
    220000,
    215000,
    225000,
    250000,
    245000,
    155000,
    82000,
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
  _StateAgeRow('VT', 'Vermont', [
    59000,
    73000,
    82000,
    74000,
    74000,
    92000,
    91000,
    52000,
    27000,
  ]),
  _StateAgeRow('ME', 'Maine', [
    128000,
    152000,
    161000,
    161000,
    165000,
    203000,
    195000,
    119000,
    60000,
  ]),
];

final List<Color> _spectralPalette = schemeSpectral[_ageGroups.length]!
    .toUiColors();

enum _NormalizedSort(final String label) {
  youngest('Under 20 % ↓'),
  oldest('60+ % ↓'),
  alphabetical('State A–Z'),
}

List<_StateAgeRow> _sortedNormalizedRows(_NormalizedSort sort) {
  final list = List<_StateAgeRow>.of(_stateAgeData);
  switch (sort) {
    case _NormalizedSort.youngest:
      list.sort((a, b) => b.under20Share.compareTo(a.under20Share));
    case _NormalizedSort.oldest:
      list.sort((a, b) => b.over60Share.compareTo(a.over60Share));
    case _NormalizedSort.alphabetical:
      list.sort((a, b) => a.state.compareTo(b.state));
  }
  return list;
}

final class const _NormalizedHover(
  final _StateAgeRow row,
  final String? ageGroup,
);

/// Live miniature thumbnail for the Stacked normalized horizontal bar gallery
/// card.
class const StackedNormalizedHorizontalBarThumbnail({super.key})
    extends StatelessWidget {
  /// Creates a [StackedNormalizedHorizontalBarThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _NormalizedThumbnailPainter());
  }
}

class _NormalizedThumbnailPainter() extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const padX = 10.0;
    const padY = 8.0;
    final w = math.max<double>(1, size.width - padX * 2);
    final h = math.max<double>(1, size.height - padY * 2);

    final subset = _sortedNormalizedRows(_NormalizedSort.youngest)
        .take(10)
        .toList();
    final gen = stack<_StateAgeRow, String>(
      keys: _ageGroups,
      offset: stackOffsetExpand,
    )..value = ((d, k, _, _) => d.countFor(k));
    final series = gen(subset);

    final y = scaleBand<String>(
      domain: [for (final d in subset) d.state],
      range: [padY, padY + h],
    )..padding = 0.16;
    final x = scaleLinear(domain: [0, 1], range: [padX, padX + w]);

    final bh = y.bandwidth;
    final paint = Paint()..style = PaintingStyle.fill;
    for (var sIdx = 0; sIdx < series.length; sIdx++) {
      paint.color = _spectralPalette[sIdx % _spectralPalette.length];
      for (final pt in series[sIdx].points) {
        final by = y(pt.data.state);
        if (by == null) continue;
        canvas.drawRect(Rect.fromLTRB(x(pt.y0), by, x(pt.y1), by + bh), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _NormalizedThumbnailPainter oldDelegate) =>
      false;
}

/// Interactive 100% normalized stacked horizontal bar chart
/// (`@d3/stacked-normalized-horizontal-bar/2`).
class const StackedNormalizedHorizontalBarPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [StackedNormalizedHorizontalBarPage].
  this;

  @override
  State<StackedNormalizedHorizontalBarPage> createState() =>
      _StackedNormalizedHorizontalBarPageState();
}

class _StackedNormalizedHorizontalBarPageState()
    extends State<StackedNormalizedHorizontalBarPage> {
  _NormalizedSort _sort = _NormalizedSort.youngest;
  String? _highlightedAge;
  final ValueNotifier<_NormalizedHover?> _hover =
      ValueNotifier<_NormalizedHover?>(null);
  final AxisPaintCache _axisCache = AxisPaintCache();
  final d3fmt.NumberFormat _pctFmt = d3fmt.format('.1%');
  final d3fmt.NumberFormat _siFmt = d3fmt.format('.2s');

  @override
  void dispose() {
    _hover.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = _sortedNormalizedRows(_sort);
    final scheme = Theme.of(context).colorScheme;

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 520,
      controls: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Order',
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              for (final s in _NormalizedSort.values)
                ChoiceChip(
                  label: Text(s.label),
                  selected: _sort == s,
                  onSelected: (_) => setState(() => _sort = s),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Highlight',
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
              for (var i = 0; i < _ageGroups.length; i++)
                InkWell(
                  borderRadius: BorderRadius.circular(999),
                  onTap: () => setState(() {
                    final key = _ageGroups[i];
                    _highlightedAge = _highlightedAge == key ? null : key;
                  }),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: _highlightedAge == _ageGroups[i]
                          ? _spectralPalette[i].withValues(alpha: 0.25)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: _highlightedAge == _ageGroups[i]
                            ? _spectralPalette[i]
                            : scheme.outlineVariant.withValues(alpha: 0.5),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 9,
                          height: 9,
                          decoration: BoxDecoration(
                            color: _spectralPalette[i],
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          _ageGroups[i],
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                fontWeight: _highlightedAge == _ageGroups[i]
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      readout: ValueListenableBuilder<_NormalizedHover?>(
        valueListenable: _hover,
        builder: (context, hover, _) {
          if (hover == null) {
            return Text(
              'Hover or tap any segment to inspect 100%-normalized age shares '
              'computed with stackOffsetExpand.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            );
          }
          final row = hover.row;
          final age = hover.ageGroup;
          final count = age == null ? null : row.countFor(age);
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
              if (age != null && count != null) ...[
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: _spectralPalette[_ageGroups.indexOf(age)],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Text(
                  'Age $age: ${_pctFmt(count / row.total)} (${_siFmt(count)})',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontFamily: 'monospace',
                    color: scheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
              Text(
                'Under 20: ${_pctFmt(row.under20Share)} · '
                '60+: ${_pctFmt(row.over60Share)}',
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
          final gen = stack<_StateAgeRow, String>(
            keys: _ageGroups,
            offset: stackOffsetExpand,
          )..value = ((d, k, _, _) => d.countFor(k));
          final series = gen(data);

          void updateHover(Offset pos) {
            const left = 42.0;
            const right = 22.0;
            const top = 34.0;
            const bottom = 14.0;
            final plotW = math.max<double>(40, size.width - left - right);
            final plotH = math.max<double>(40, size.height - top - bottom);
            if (pos.dx < left ||
                pos.dx > left + plotW ||
                pos.dy < top ||
                pos.dy > top + plotH) {
              _hover.value = null;
              return;
            }
            final y = scaleBand<String>(
              domain: [for (final d in data) d.state],
              range: [top, top + plotH],
            )..padding = 0.14;
            final step = y.step;
            if (step <= 0) {
              _hover.value = null;
              return;
            }
            final idx = ((pos.dy - top) / step).floor().clamp(
              0,
              data.length - 1,
            );
            final x = scaleLinear(domain: [0, 1], range: [left, left + plotW]);

            String? hitKey;
            for (final layer in series) {
              final pt = layer.points[idx];
              if (pos.dx >= x(pt.y0) && pos.dx <= x(pt.y1)) {
                hitKey = layer.key;
                break;
              }
            }
            _hover.value = _NormalizedHover(data[idx], hitKey);
          }

          return MouseRegion(
            onHover: (e) => updateHover(e.localPosition),
            onExit: (_) => _hover.value = null,
            child: GestureDetector(
              onTapDown: (d) => updateHover(d.localPosition),
              child: CustomPaint(
                size: size,
                painter: _NormalizedBarPainter(
                  data: data,
                  series: series,
                  highlightedAge: _highlightedAge,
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
          'Built with flutter_d3_shape_port (stack, stackOffsetExpand), '
          'flutter_d3_scale_port (scaleBand, scaleLinear), '
          'flutter_d3_axis_port (Axis.linear top, Axis.band left), '
          'flutter_d3_scale_chromatic_port (schemeSpectral), and '
          "flutter_d3_format_port (format('.0%')).",
    );
  }
}

class _NormalizedBarPainter({
  required final List<_StateAgeRow> data,
  required final List<StackSeries<_StateAgeRow, String>> series,
  required final String? highlightedAge,
  required final ValueNotifier<_NormalizedHover?> hover,
  required final ColorScheme colorScheme,
  required final AxisPaintCache axisCache,
}) extends CustomPainter {
  this : super(repaint: hover);

  static final d3fmt.NumberFormat _pctAxisFmt = d3fmt.format('.0%');

  @override
  void paint(Canvas canvas, Size size) {
    const marginLeft = 42.0;
    const marginRight = 22.0;
    const marginTop = 34.0;
    const marginBottom = 14.0;

    final plotW = math.max<double>(40, size.width - marginLeft - marginRight);
    final plotH = math.max<double>(40, size.height - marginTop - marginBottom);

    final x = scaleLinear(domain: [0, 1], range: [0, plotW]);
    final y = scaleBand<String>(
      domain: [for (final d in data) d.state],
      range: [0, plotH],
    )..padding = 0.14;

    final domainColor = colorScheme.onSurface.withValues(alpha: 0.65);
    final labelStyle = TextStyle(
      color: colorScheme.onSurface.withValues(alpha: 0.85),
      fontSize: 11,
      fontFamily: 'sans-serif',
    );

    final topAxis = Axis.linear(AxisOrientation.top, x)
      ..ticksCount(5)
      ..tickSizeOuter = 0
      ..tickFormat = _pctAxisFmt.call;
    final leftAxis = Axis.band<String>(AxisOrientation.left, y)
      ..tickSizeOuter = 0;

    paintAxis(
      canvas,
      topAxis.layout(),
      origin: const Offset(marginLeft, marginTop),
      cache: axisCache,
      style: AxisStyle(
        domainColor: domainColor,
        showDomain: false,
        labelStyle: labelStyle,
      ),
    );

    final h = hover.value;
    final bh = y.bandwidth;
    final paint = Paint()..style = PaintingStyle.fill;
    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..color = colorScheme.onSurface
      ..strokeWidth = 1.6;
    Rect? highlightedRect;

    for (var sIdx = 0; sIdx < series.length; sIdx++) {
      final layer = series[sIdx];
      final baseColor = _spectralPalette[sIdx % _spectralPalette.length];
      final isLegendDimmed =
          highlightedAge != null && highlightedAge != layer.key;
      for (final pt in layer.points) {
        final by = y(pt.data.state);
        if (by == null) continue;
        final x0 = x(pt.y0);
        final x1 = x(pt.y1);
        final isStateHovered = h?.row.state == pt.data.state;
        final isSegHovered = isStateHovered && h?.ageGroup == layer.key;
        var alpha = isLegendDimmed ? 0.18 : 1.0;
        if (h != null && !isSegHovered) {
          alpha *= isStateHovered ? 0.85 : 0.45;
        }
        paint.color = baseColor.withValues(alpha: alpha);
        final rect = Rect.fromLTRB(
          marginLeft + x0,
          marginTop + by,
          marginLeft + x1,
          marginTop + by + bh,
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
  }

  @override
  bool shouldRepaint(covariant _NormalizedBarPainter oldDelegate) =>
      data != oldDelegate.data ||
      series != oldDelegate.series ||
      highlightedAge != oldDelegate.highlightedAge ||
      colorScheme != oldDelegate.colorScheme;
}
