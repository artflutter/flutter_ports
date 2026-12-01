// Original code, not ported from D3: Grouped bar chart example (@d3/grouped-bar-chart/2).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_axis_port/flutter_d3_axis_port.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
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
}

/// Top 6 US states by population across 9 Census age bands (matching
/// `@d3/grouped-bar-chart/2`).
const List<_StateAgeRow> _groupedStateData = [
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
];

final List<Color> _spectralPalette = schemeSpectral[_ageGroups.length]!
    .toUiColors();

enum _GroupedSort(final String label) {
  totalDesc('Total ↓'),
  alphabetical('State A–Z'),
}

List<_StateAgeRow> _sortedGrouped(_GroupedSort sort) {
  final list = List<_StateAgeRow>.of(_groupedStateData);
  if (sort == _GroupedSort.totalDesc) {
    list.sort((a, b) => b.total.compareTo(a.total));
  } else {
    list.sort((a, b) => a.state.compareTo(b.state));
  }
  return list;
}

final class const _GroupedBarHover(
  final _StateAgeRow row,
  final String ageGroup,
);

/// Live miniature thumbnail for the Grouped bar chart gallery card.
class const GroupedBarThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [GroupedBarThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _GroupedBarThumbnailPainter(axisColor: scheme.outlineVariant),
    );
  }
}

class _GroupedBarThumbnailPainter({required final Color axisColor})
    extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const padX = 8.0;
    const padTop = 8.0;
    const padBottom = 10.0;
    final w = math.max<double>(1, size.width - padX * 2);
    final h = math.max<double>(1, size.height - padTop - padBottom);

    final subset = _groupedStateData.take(4).toList();
    final fx = scaleBand<String>(
      domain: [for (final d in subset) d.state],
      range: [padX, padX + w],
    )..paddingInner = 0.16;
    final x = scaleBand<String>(domain: _ageGroups, range: [0, fx.bandwidth])
      ..padding = 0.08;
    final y = scaleLinear(domain: [0, 6200000], range: [padTop + h, padTop]);

    final bw = math.max<double>(1, x.bandwidth);
    final paint = Paint()..style = PaintingStyle.fill;

    for (final row in subset) {
      final groupX = fx(row.state);
      if (groupX == null) continue;
      for (var i = 0; i < _ageGroups.length; i++) {
        final bx = x(_ageGroups[i]);
        if (bx == null) continue;
        paint.color = _spectralPalette[i];
        final top = y(row.counts[i]);
        canvas.drawRect(
          Rect.fromLTWH(groupX + bx, top, bw, padTop + h - top),
          paint,
        );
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
  bool shouldRepaint(covariant _GroupedBarThumbnailPainter oldDelegate) =>
      axisColor != oldDelegate.axisColor;
}

/// Interactive Grouped bar chart visualization (`@d3/grouped-bar-chart/2`).
class const GroupedBarPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [GroupedBarPage].
  this;

  @override
  State<GroupedBarPage> createState() => _GroupedBarPageState();
}

class _GroupedBarPageState() extends State<GroupedBarPage> {
  _GroupedSort _sort = _GroupedSort.totalDesc;
  String? _highlightedAge;
  final ValueNotifier<_GroupedBarHover?> _hover =
      ValueNotifier<_GroupedBarHover?>(null);
  final AxisPaintCache _axisCache = AxisPaintCache();
  final d3fmt.NumberFormat _siFmt = d3fmt.format('.2s');
  final d3fmt.NumberFormat _pctFmt = d3fmt.format('.1%');

  @override
  void dispose() {
    _hover.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = _sortedGrouped(_sort);
    final scheme = Theme.of(context).colorScheme;

    return GalleryChartScaffold(
      entry: widget.entry,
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
              for (final s in _GroupedSort.values)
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
                'Age cohort',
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
      readout: ValueListenableBuilder<_GroupedBarHover?>(
        valueListenable: _hover,
        builder: (context, hover, _) {
          if (hover == null) {
            return Text(
              'Hover or tap any bar to compare age cohorts across states '
              '(nested outer state + inner age-group scaleBand).',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            );
          }
          final row = hover.row;
          final count = row.countFor(hover.ageGroup);
          final colorIdx = _ageGroups.indexOf(hover.ageGroup);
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
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: _spectralPalette[colorIdx],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Text(
                'Age ${hover.ageGroup}: ${_siFmt(count)} '
                '(${_pctFmt(count / row.total)})',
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

            final fx = scaleBand<String>(
              domain: [for (final d in data) d.state],
              range: [left, left + plotW],
            )..paddingInner = 0.14;
            final x = scaleBand<String>(
              domain: _ageGroups,
              range: [0, fx.bandwidth],
            )..padding = 0.06;

            for (final row in data) {
              final gx = fx(row.state);
              if (gx == null) continue;
              if (pos.dx >= gx && pos.dx <= gx + fx.bandwidth) {
                final relX = pos.dx - gx;
                final innerStep = x.step;
                if (innerStep <= 0) break;
                final ageIdx = (relX / innerStep).floor().clamp(
                  0,
                  _ageGroups.length - 1,
                );
                _hover.value = _GroupedBarHover(row, _ageGroups[ageIdx]);
                return;
              }
            }
            _hover.value = null;
          }

          return MouseRegion(
            onHover: (e) => updateHover(e.localPosition),
            onExit: (_) => _hover.value = null,
            child: GestureDetector(
              onTapDown: (d) => updateHover(d.localPosition),
              child: CustomPaint(
                size: size,
                painter: _GroupedBarPainter(
                  data: data,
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
          'Built with flutter_d3_scale_port (nested scaleBand for states and '
          'age groups, scaleLinear for population), flutter_d3_axis_port '
          '(Axis.band bottom, Axis.linear left), '
          'flutter_d3_scale_chromatic_port (schemeSpectral), and '
          "flutter_d3_format_port (format('.2s')).",
    );
  }
}

class _GroupedBarPainter({
  required final List<_StateAgeRow> data,
  required final String? highlightedAge,
  required final ValueNotifier<_GroupedBarHover?> hover,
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

    var maxY = 0.0;
    for (final row in data) {
      for (final c in row.counts) {
        if (c > maxY) maxY = c;
      }
    }

    final fx = scaleBand<String>(
      domain: [for (final d in data) d.state],
      range: [0, plotW],
    )..paddingInner = 0.14;
    final x = scaleBand<String>(domain: _ageGroups, range: [0, fx.bandwidth])
      ..padding = 0.06;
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
    final bottomAxis = Axis.band<String>(AxisOrientation.bottom, fx)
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
      ..strokeWidth = 1.5;
    RRect? highlightedRRect;

    for (final row in data) {
      final groupX = fx(row.state);
      if (groupX == null) continue;
      for (var i = 0; i < _ageGroups.length; i++) {
        final age = _ageGroups[i];
        final bx = x(age);
        if (bx == null) continue;
        final top = y(row.counts[i]);
        final baseColor = _spectralPalette[i];
        final isLegendDimmed = highlightedAge != null && highlightedAge != age;
        final isBarHovered =
            h != null && h.row.state == row.state && h.ageGroup == age;
        final isCohortHovered = h != null && h.ageGroup == age;

        var alpha = isLegendDimmed ? 0.16 : 1.0;
        if (h != null && !isBarHovered) {
          alpha *= isCohortHovered ? 0.78 : 0.35;
        }
        paint.color = baseColor.withValues(alpha: alpha);

        final rrect = RRect.fromRectAndCorners(
          Rect.fromLTWH(
            marginLeft + groupX + bx,
            marginTop + top,
            bw,
            plotH - top,
          ),
          topLeft: const Radius.circular(2),
          topRight: const Radius.circular(2),
        );
        canvas.drawRRect(rrect, paint);
        if (isBarHovered) highlightedRRect = rrect;
      }
    }

    if (highlightedRRect != null) {
      canvas.drawRRect(highlightedRRect, strokePaint);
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
  bool shouldRepaint(covariant _GroupedBarPainter oldDelegate) =>
      data != oldDelegate.data ||
      highlightedAge != oldDelegate.highlightedAge ||
      colorScheme != oldDelegate.colorScheme;
}
