// Original code, not ported from D3: Diverging stacked bar chart example (@d3/diverging-stacked-bar-chart/2).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_axis_port/flutter_d3_axis_port.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:flutter_d3_shape_port/flutter_d3_shape_port.dart';
import 'package:material_ui/material_ui.dart' hide Axis;

/// Six-tier sentiment ratings ordered from most negative to most positive.
const List<String> _displayKeys = [
  'Strongly Disagree',
  'Disagree',
  'Somewhat Disagree',
  'Somewhat Agree',
  'Agree',
  'Strongly Agree',
];

/// Stack key order required by [stackOffsetDiverging]: inner categories first
/// so mild opinions sit next to 0% and extreme opinions extend outward.
const List<String> _stackKeys = [
  'Somewhat Disagree',
  'Disagree',
  'Strongly Disagree',
  'Somewhat Agree',
  'Agree',
  'Strongly Agree',
];

final class const _SurveyRow(
  final String topic,
  // Values in _displayKeys order, summing to 1.0.
  final List<double> shares,
) {
  double signedShareFor(String key) {
    final idx = _displayKeys.indexOf(key);
    final v = shares[idx];
    return idx < 3 ? -v : v;
  }

  double shareFor(String key) => shares[_displayKeys.indexOf(key)];

  double get positiveShare => shares[3] + shares[4] + shares[5];

  double get negativeShare => shares[0] + shares[1] + shares[2];

  double get netBalance => positiveShare - negativeShare;

  double get polarization => shares[0] + shares[5];
}

/// Civic and policy sentiment survey ratings across 14 topics (each row sums
/// to 100%, centered at 0% with negative disagreement left and positive
/// agreement right).
const List<_SurveyRow> _surveyData = [
  _SurveyRow('Clean Energy Grid', [0.04, 0.06, 0.08, 0.20, 0.30, 0.32]),
  _SurveyRow('Public Transit', [0.05, 0.08, 0.10, 0.22, 0.29, 0.26]),
  _SurveyRow('Open Science Data', [0.03, 0.07, 0.12, 0.26, 0.28, 0.24]),
  _SurveyRow('Broadband Access', [0.06, 0.09, 0.11, 0.24, 0.27, 0.23]),
  _SurveyRow('Urban Bike Lanes', [0.09, 0.11, 0.12, 0.21, 0.25, 0.22]),
  _SurveyRow('AI Safety Audits', [0.07, 0.10, 0.14, 0.23, 0.26, 0.20]),
  _SurveyRow('Remote Work Flex', [0.08, 0.12, 0.13, 0.20, 0.25, 0.22]),
  _SurveyRow('Nuclear Power', [0.14, 0.15, 0.14, 0.19, 0.21, 0.17]),
  _SurveyRow('Congestion Pricing', [0.19, 0.17, 0.15, 0.18, 0.17, 0.14]),
  _SurveyRow('Autonomous Taxis', [0.18, 0.19, 0.16, 0.20, 0.16, 0.11]),
  _SurveyRow('Carbon Border Tax', [0.17, 0.18, 0.18, 0.19, 0.16, 0.12]),
  _SurveyRow('Data Localization', [0.21, 0.20, 0.17, 0.18, 0.14, 0.10]),
  _SurveyRow('Algorithmic Feeds', [0.28, 0.22, 0.17, 0.15, 0.11, 0.07]),
  _SurveyRow('Targeted Ad Track', [0.36, 0.24, 0.15, 0.11, 0.09, 0.05]),
];

final List<Color> _rdBu6 = schemeRdBu[6]!.toUiColors();

Color _colorForKey(String key) => _rdBu6[_displayKeys.indexOf(key)];

enum _SurveySort(final String label) {
  netDesc('Net agreement ↓'),
  netAsc('Net agreement ↑'),
  polarized('Polarization ↓'),
  alphabetical('Topic A–Z'),
}

List<_SurveyRow> _sortedSurvey(_SurveySort sort) {
  final list = List<_SurveyRow>.of(_surveyData);
  switch (sort) {
    case _SurveySort.netDesc:
      list.sort((a, b) => b.netBalance.compareTo(a.netBalance));
    case _SurveySort.netAsc:
      list.sort((a, b) => a.netBalance.compareTo(b.netBalance));
    case _SurveySort.polarized:
      list.sort((a, b) => b.polarization.compareTo(a.polarization));
    case _SurveySort.alphabetical:
      list.sort((a, b) => a.topic.compareTo(b.topic));
  }
  return list;
}

final class const _DivergingStackHover(
  final _SurveyRow row,
  final String? tier,
);

/// Live miniature thumbnail for the Diverging stacked bar chart gallery card.
class const DivergingStackedBarThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [DivergingStackedBarThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _DivergingStackedThumbnailPainter(
        axisColor: scheme.outlineVariant,
      ),
    );
  }
}

class _DivergingStackedThumbnailPainter({required final Color axisColor})
    extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const padX = 10.0;
    const padY = 8.0;
    final w = math.max<double>(1, size.width - padX * 2);
    final h = math.max<double>(1, size.height - padY * 2);

    final subset = _sortedSurvey(_SurveySort.netDesc).take(10).toList();
    final gen = stack<_SurveyRow, String>(
      keys: _stackKeys,
      offset: stackOffsetDiverging,
    )..value = ((d, k, _, _) => d.signedShareFor(k));
    final series = gen(subset);

    final x = scaleLinear(domain: [-0.85, 0.85], range: [padX, padX + w]);
    final y = scaleBand<String>(
      domain: [for (final d in subset) d.topic],
      range: [padY, padY + h],
    )..padding = 0.2;

    final bh = y.bandwidth;
    final paint = Paint()..style = PaintingStyle.fill;
    for (final layer in series) {
      paint.color = _colorForKey(layer.key);
      for (final pt in layer.points) {
        final by = y(pt.data.topic);
        if (by == null) continue;
        final x0 = x(pt.y0);
        final x1 = x(pt.y1);
        canvas.drawRect(
          Rect.fromLTRB(
            math.min<double>(x0, x1),
            by,
            math.max<double>(x0, x1),
            by + bh,
          ),
          paint,
        );
      }
    }

    final zeroX = x(0);
    canvas.drawLine(
      Offset(zeroX, padY),
      Offset(zeroX, padY + h),
      Paint()
        ..color = axisColor
        ..strokeWidth = 1.2,
    );
  }

  @override
  bool shouldRepaint(covariant _DivergingStackedThumbnailPainter oldDelegate) =>
      axisColor != oldDelegate.axisColor;
}

/// Interactive Diverging stacked bar chart visualization
/// (`@d3/diverging-stacked-bar-chart/2`).
class const DivergingStackedBarPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [DivergingStackedBarPage].
  this;

  @override
  State<DivergingStackedBarPage> createState() =>
      _DivergingStackedBarPageState();
}

class _DivergingStackedBarPageState() extends State<DivergingStackedBarPage> {
  _SurveySort _sort = _SurveySort.netDesc;
  String? _highlightedTier;
  final ValueNotifier<_DivergingStackHover?> _hover =
      ValueNotifier<_DivergingStackHover?>(null);
  final AxisPaintCache _axisCache = AxisPaintCache();
  final d3fmt.NumberFormat _pctFmt = d3fmt.format('.0%');
  final d3fmt.NumberFormat _netFmt = d3fmt.format('+.0%');

  @override
  void dispose() {
    _hover.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = _sortedSurvey(_sort);
    final scheme = Theme.of(context).colorScheme;

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 500,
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
              for (final s in _SurveySort.values)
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
              for (var i = 0; i < _displayKeys.length; i++)
                InkWell(
                  borderRadius: BorderRadius.circular(999),
                  onTap: () => setState(() {
                    final key = _displayKeys[i];
                    _highlightedTier = _highlightedTier == key ? null : key;
                  }),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: _highlightedTier == _displayKeys[i]
                          ? _rdBu6[i].withValues(alpha: 0.22)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: _highlightedTier == _displayKeys[i]
                            ? _rdBu6[i]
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
                            color: _rdBu6[i],
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          _displayKeys[i],
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                fontWeight: _highlightedTier == _displayKeys[i]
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
      readout: ValueListenableBuilder<_DivergingStackHover?>(
        valueListenable: _hover,
        builder: (context, hover, _) {
          if (hover == null) {
            return Text(
              'Hover or tap any sentiment segment to inspect survey responses '
              'centered at 0% (disagreement left, agreement right).',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            );
          }
          final row = hover.row;
          final tier = hover.tier;
          final netColor = row.netBalance >= 0 ? _rdBu6[5] : _rdBu6[0];
          return Wrap(
            spacing: 12,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                row.topic,
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              if (tier != null) ...[
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: _colorForKey(tier),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Text(
                  '$tier: ${_pctFmt(row.shareFor(tier))}',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontFamily: 'monospace',
                    color: scheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
              Text(
                'Net ${_netFmt(row.netBalance)} '
                '(${_pctFmt(row.positiveShare)} agree / '
                '${_pctFmt(row.negativeShare)} disagree)',
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: netColor, fontWeight: FontWeight.w600),
              ),
            ],
          );
        },
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          final gen = stack<_SurveyRow, String>(
            keys: _stackKeys,
            offset: stackOffsetDiverging,
          )..value = ((d, k, _, _) => d.signedShareFor(k));
          final series = gen(data);

          var minX = 0.0;
          var maxX = 0.0;
          for (final layer in series) {
            for (final pt in layer.points) {
              if (pt.y0 < minX) minX = pt.y0;
              if (pt.y1 < minX) minX = pt.y1;
              if (pt.y0 > maxX) maxX = pt.y0;
              if (pt.y1 > maxX) maxX = pt.y1;
            }
          }
          final bound = math.max<double>(minX.abs(), maxX.abs());

          void updateHover(Offset pos) {
            const left = 136.0;
            const right = 24.0;
            const top = 36.0;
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
              domain: [for (final d in data) d.topic],
              range: [top, top + plotH],
            )..padding = 0.18;
            final step = y.step;
            if (step <= 0) {
              _hover.value = null;
              return;
            }
            final idx = ((pos.dy - top) / step).floor().clamp(
              0,
              data.length - 1,
            );
            final x = scaleLinear(
              domain: [-bound, bound],
              range: [left, left + plotW],
            )..nice();

            String? hitTier;
            for (final layer in series) {
              final pt = layer.points[idx];
              final x0 = x(pt.y0);
              final x1 = x(pt.y1);
              final lo = math.min<double>(x0, x1);
              final hi = math.max<double>(x0, x1);
              if (pos.dx >= lo && pos.dx <= hi) {
                hitTier = layer.key;
                break;
              }
            }
            _hover.value = _DivergingStackHover(data[idx], hitTier);
          }

          return MouseRegion(
            onHover: (e) => updateHover(e.localPosition),
            onExit: (_) => _hover.value = null,
            child: GestureDetector(
              onTapDown: (d) => updateHover(d.localPosition),
              child: CustomPaint(
                size: size,
                painter: _DivergingStackedBarPainter(
                  data: data,
                  series: series,
                  bound: bound,
                  highlightedTier: _highlightedTier,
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
          'Built with flutter_d3_shape_port (stack, stackOffsetDiverging), '
          'flutter_d3_scale_port (scaleBand, scaleLinear), '
          'flutter_d3_axis_port (Axis.linear top, Axis.band left), '
          'flutter_d3_scale_chromatic_port (schemeRdBu), and '
          "flutter_d3_format_port (format('.0%')).",
    );
  }
}

class _DivergingStackedBarPainter({
  required final List<_SurveyRow> data,
  required final List<StackSeries<_SurveyRow, String>> series,
  required final double bound,
  required final String? highlightedTier,
  required final ValueNotifier<_DivergingStackHover?> hover,
  required final ColorScheme colorScheme,
  required final AxisPaintCache axisCache,
}) extends CustomPainter {
  this : super(repaint: hover);

  static final d3fmt.NumberFormat _absPctFmt = d3fmt.format('.0%');

  @override
  void paint(Canvas canvas, Size size) {
    const marginLeft = 136.0;
    const marginRight = 24.0;
    const marginTop = 36.0;
    const marginBottom = 14.0;

    final plotW = math.max<double>(40, size.width - marginLeft - marginRight);
    final plotH = math.max<double>(40, size.height - marginTop - marginBottom);

    final x = scaleLinear(domain: [-bound, bound], range: [0, plotW])..nice();
    final y = scaleBand<String>(
      domain: [for (final d in data) d.topic],
      range: [0, plotH],
    )..padding = 0.18;

    final domainColor = colorScheme.onSurface.withValues(alpha: 0.7);
    final gridColor = colorScheme.outlineVariant.withValues(alpha: 0.55);
    final labelStyle = TextStyle(
      color: colorScheme.onSurface.withValues(alpha: 0.85),
      fontSize: 11,
      fontFamily: 'sans-serif',
    );

    final topAxis = Axis.linear(AxisOrientation.top, x)
      ..ticksCount(7)
      ..tickSizeOuter = 0
      ..tickFormat = (v) => _absPctFmt(v.abs());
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
        showTicks: false,
        labelStyle: labelStyle,
        gridColor: gridColor,
        gridLength: plotH,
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

    for (final layer in series) {
      final baseColor = _colorForKey(layer.key);
      final isLegendDimmed =
          highlightedTier != null && highlightedTier != layer.key;
      for (final pt in layer.points) {
        final by = y(pt.data.topic);
        if (by == null) continue;
        final x0 = x(pt.y0);
        final x1 = x(pt.y1);
        final lo = math.min<double>(x0, x1);
        final hi = math.max<double>(x0, x1);
        final isRowHovered = h?.row.topic == pt.data.topic;
        final isSegHovered = isRowHovered && h?.tier == layer.key;

        var alpha = isLegendDimmed ? 0.16 : 1.0;
        if (h != null && !isSegHovered) {
          alpha *= isRowHovered ? 0.85 : 0.4;
        }
        paint.color = baseColor.withValues(alpha: alpha);

        final rect = Rect.fromLTRB(
          marginLeft + lo,
          marginTop + by,
          marginLeft + hi,
          marginTop + by + bh,
        );
        canvas.drawRect(rect, paint);
        if (isSegHovered) highlightedRect = rect;
      }
    }

    if (highlightedRect != null) {
      canvas.drawRect(highlightedRect, strokePaint);
    }

    // Center 0% baseline.
    final zeroX = marginLeft + x(0);
    canvas.drawLine(
      Offset(zeroX, marginTop),
      Offset(zeroX, marginTop + plotH),
      Paint()
        ..color = domainColor
        ..strokeWidth = 1.4,
    );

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
  bool shouldRepaint(covariant _DivergingStackedBarPainter oldDelegate) =>
      data != oldDelegate.data ||
      series != oldDelegate.series ||
      highlightedTier != oldDelegate.highlightedTier ||
      colorScheme != oldDelegate.colorScheme;
}
