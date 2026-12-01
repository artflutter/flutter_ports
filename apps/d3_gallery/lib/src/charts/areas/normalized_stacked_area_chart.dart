// Original code, not ported from D3: Normalized stacked area chart example (@d3/normalized-stacked-area-chart/2).

import 'dart:math' as math;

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

const List<String> _normIndustries = [
  'Wholesale & Retail',
  'Manufacturing',
  'Leisure & Hospitality',
  'Business Services',
  'Construction',
  'Education & Health',
  'Government',
  'Finance',
  'Self-employed',
  'Transportation',
];

final class const _SectorSlice(
  final DateTime date,
  final Map<String, double> values,
);

List<_SectorSlice> _buildNormalizedData() {
  const months = 122;
  final baseLevels = [
    1250.0,
    1080.0,
    890.0,
    920.0,
    760.0,
    620.0,
    480.0,
    380.0,
    340.0,
    310.0,
  ];
  final growthSlope = [
    -0.08,
    -0.26,
    0.22,
    0.28,
    0.34,
    0.31,
    -0.05,
    0.18,
    0.04,
    -0.04,
  ];
  final rows = <_SectorSlice>[];
  for (var m = 0; m < months; m++) {
    final date = DateTime.utc(2000 + m ~/ 12, (m % 12) + 1);
    final t = m / (months - 1);
    final values = <String, double>{};
    for (var k = 0; k < _normIndustries.length; k++) {
      final wave = 0.14 * math.sin(t * math.pi * 3.5 + k * 0.9);
      final seasonal = 0.09 * math.cos((m % 12) * math.pi / 6 + k * 0.6);
      final trend = 1.0 + growthSlope[k] * t;
      values[_normIndustries[k]] =
          baseLevels[k] * (trend + wave + seasonal).clamp(0.35, 2.8);
    }
    rows.add(_SectorSlice(date, values));
  }
  return rows;
}

final List<_SectorSlice> _normalizedData = _buildNormalizedData();

enum _NormOrderMode(final String label, final StackOrder order) {
  none('Default', stackOrderNone),
  descending('Largest first', stackOrderDescending),
  insideOut('Inside-out', stackOrderInsideOut),
}

/// Live miniature thumbnail for the Normalized stacked area gallery card.
class const NormalizedStackedAreaThumbnail({super.key})
    extends StatelessWidget {
  /// Creates a [NormalizedStackedAreaThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _NormalizedThumbnailPainter());
  }
}

class _NormalizedThumbnailPainter() extends CustomPainter {
  static final List<Color> _palette = schemeTableau10.toUiColors();

  @override
  void paint(Canvas canvas, Size size) {
    const pad = 8.0;
    final s = stack<_SectorSlice, String>(
      keys: _normIndustries,
      offset: stackOffsetExpand,
    )..value = ((row, key, _, _) => row.values[key] ?? 0);
    final series = s(_normalizedData);

    final x = scaleUtc(
      domain: [_normalizedData.first.date, _normalizedData.last.date],
      range: [pad, size.width - pad],
    );
    final y = scaleLinear(domain: [0, 1], range: [size.height - pad, pad]);

    final areaGen = area<StackPoint<_SectorSlice>>()
      ..x = ((d, _, _) => x(d.data.date))
      ..y0 = ((d, _, _) => y(d.y0))
      ..y1 = ((d, _, _) => y(d.y1));

    final paint = Paint()..style = PaintingStyle.fill;
    for (var i = 0; i < series.length; i++) {
      paint.color = _palette[i % _palette.length];
      canvas.drawPath(areaGen.toUiPath(series[i].points), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _NormalizedThumbnailPainter oldDelegate) =>
      false;
}

/// Interactive 100% Normalized stacked area chart
/// (`@d3/normalized-stacked-area-chart/2`).
class const NormalizedStackedAreaPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [NormalizedStackedAreaPage].
  this;

  @override
  State<NormalizedStackedAreaPage> createState() =>
      _NormalizedStackedAreaPageState();
}

class _NormalizedStackedAreaPageState()
    extends State<NormalizedStackedAreaPage> {
  _NormOrderMode _orderMode = _NormOrderMode.none;
  String? _highlightedIndustry;
  final ValueNotifier<int?> _hoveredIndex = ValueNotifier<int?>(null);
  final AxisPaintCache _axisCache = AxisPaintCache();
  final d3fmt.NumberFormat _shareFmt = d3fmt.format('.1%');
  final d3tfmt.TimeFormat _dateFmt = d3tfmt.utcFormat('%b %Y');
  final d3arr.Bisector<_SectorSlice, DateTime> _bisector = d3arr
      .bisector<_SectorSlice, DateTime>((d) => d.date);
  static final List<Color> _palette = schemeTableau10.toUiColors();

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
      controls: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Order',
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              for (final mode in _NormOrderMode.values)
                ChoiceChip(
                  label: Text(mode.label),
                  selected: _orderMode == mode,
                  onSelected: (_) => setState(() => _orderMode = mode),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (var i = 0; i < _normIndustries.length; i++)
                InkWell(
                  borderRadius: BorderRadius.circular(999),
                  onTap: () => setState(() {
                    final key = _normIndustries[i];
                    _highlightedIndustry = _highlightedIndustry == key
                        ? null
                        : key;
                  }),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: _highlightedIndustry == _normIndustries[i]
                          ? _palette[i % _palette.length].withValues(
                              alpha: 0.22,
                            )
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: _highlightedIndustry == _normIndustries[i]
                            ? _palette[i % _palette.length]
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
                            color: _palette[i % _palette.length],
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          _normIndustries[i],
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                fontWeight:
                                    _highlightedIndustry == _normIndustries[i]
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
      readout: ValueListenableBuilder<int?>(
        valueListenable: _hoveredIndex,
        builder: (context, idx, _) {
          if (idx == null) {
            return Text(
              'Tap an industry to highlight its proportional share, or hover '
              'to inspect the 100% breakdown by month.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            );
          }
          final row = _normalizedData[idx];
          final total = row.values.values.fold<double>(0, (a, b) => a + b);
          final focusKey = _highlightedIndustry ?? _normIndustries.first;
          final share = (row.values[focusKey] ?? 0) / total;
          return Wrap(
            spacing: 14,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                _dateFmt(row.date),
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              Text(
                '$focusKey: ${_shareFmt(share)}',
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
            const marginLeft = 54.0;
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
              domain: [_normalizedData.first.date, _normalizedData.last.date],
              range: [marginLeft, marginLeft + plotW],
            );
            final target = x.invert(local.dx);
            final i = _bisector
                .center(_normalizedData, target)
                .clamp(0, _normalizedData.length - 1);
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
                painter: _NormalizedStackedAreaPainter(
                  order: _orderMode.order,
                  highlightedIndustry: _highlightedIndustry,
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
          'Built with flutter_d3_shape_port (stack with stackOffsetExpand, '
          'area), flutter_d3_format_port (format(".0%")), '
          'flutter_d3_scale_chromatic_port (schemeTableau10), and '
          'flutter_d3_axis_port.',
    );
  }
}

class _NormalizedStackedAreaPainter({
  required final StackOrder order,
  required final String? highlightedIndustry,
  required final ValueNotifier<int?> hoveredIndex,
  required final ColorScheme colorScheme,
  required final AxisPaintCache axisCache,
}) extends CustomPainter {
  this : super(repaint: hoveredIndex);

  static final List<Color> _palette = schemeTableau10.toUiColors();
  static final d3fmt.NumberFormat _pctFmt = d3fmt.format('.0%');

  @override
  void paint(Canvas canvas, Size size) {
    const marginLeft = 54.0;
    const marginRight = 24.0;
    const marginTop = 20.0;
    const marginBottom = 38.0;

    final plotWidth = math.max<double>(
      40,
      size.width - marginLeft - marginRight,
    );
    final plotHeight = math.max<double>(
      40,
      size.height - marginTop - marginBottom,
    );

    final s = stack<_SectorSlice, String>(
      keys: _normIndustries,
      order: order,
      offset: stackOffsetExpand,
    )..value = ((row, key, _, _) => row.values[key] ?? 0);
    final series = s(_normalizedData);

    final x = scaleUtc(
      domain: [_normalizedData.first.date, _normalizedData.last.date],
      range: [0, plotWidth],
    );
    final y = scaleLinear(domain: [0, 1], range: [plotHeight, 0]);

    final domainColor = colorScheme.onSurface.withValues(alpha: 0.65);
    final labelStyle = TextStyle(
      color: colorScheme.onSurface.withValues(alpha: 0.8),
      fontSize: 11,
      fontFamily: 'sans-serif',
    );

    final areaGen = area<StackPoint<_SectorSlice>>()
      ..x = ((d, _, _) => x(d.data.date))
      ..y0 = ((d, _, _) => y(d.y0))
      ..y1 = ((d, _, _) => y(d.y1));

    canvas
      ..save()
      ..translate(marginLeft, marginTop);

    final fillPaint = Paint()..style = PaintingStyle.fill;
    for (final layer in series) {
      final colorIdx = _normIndustries.indexOf(layer.key);
      final baseColor = _palette[colorIdx % _palette.length];
      final dimmed =
          highlightedIndustry != null && highlightedIndustry != layer.key;
      fillPaint.color = dimmed ? baseColor.withValues(alpha: 0.16) : baseColor;
      canvas.drawPath(areaGen.toUiPath(layer.points), fillPaint);
    }

    final idx = hoveredIndex.value;
    if (idx != null) {
      final px = x(_normalizedData[idx].date);
      canvas.drawLine(
        Offset(px, 0),
        Offset(px, plotHeight),
        Paint()
          ..color = colorScheme.onSurface.withValues(alpha: 0.8)
          ..strokeWidth = 1.2,
      );
    }

    canvas.restore();

    final leftAxis = Axis.linear(AxisOrientation.left, y)
      ..ticksCount(5)
      ..tickSizeOuter = 0
      ..tickFormat = _pctFmt.call;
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
        labelStyle: labelStyle,
      ),
    );
    paintAxis(
      canvas,
      bottomAxis.layout(),
      origin: Offset(marginLeft, marginTop + plotHeight),
      cache: axisCache,
      style: AxisStyle(domainColor: domainColor, labelStyle: labelStyle),
    );
  }

  @override
  bool shouldRepaint(covariant _NormalizedStackedAreaPainter oldDelegate) =>
      order != oldDelegate.order ||
      highlightedIndustry != oldDelegate.highlightedIndustry ||
      colorScheme != oldDelegate.colorScheme;
}
