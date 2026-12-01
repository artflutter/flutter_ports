// Original code, not ported from D3: Stacked area chart example (@d3/stacked-area-chart/2).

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

const List<String> _industries = [
  'Wholesale & Retail',
  'Manufacturing',
  'Leisure & Hospitality',
  'Business Services',
  'Construction',
  'Education & Health',
  'Government',
  'Finance',
  'Self-employed',
  'Transportation & Utilities',
];

final class const _UnemploymentRow(
  final DateTime date,
  final Map<String, double> values,
);

List<_UnemploymentRow> _buildUnemploymentData() {
  const months = 122; // Jan 2000 – Feb 2010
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
  final recessionSensitivity = [
    1.18,
    1.55,
    1.05,
    1.28,
    1.85,
    0.72,
    0.58,
    1.35,
    0.95,
    1.12,
  ];
  final rows = <_UnemploymentRow>[];
  for (var m = 0; m < months; m++) {
    final date = DateTime.utc(2000 + m ~/ 12, (m % 12) + 1);
    final t = m / (months - 1);
    // Two historical peaks: mild 2002–2003 downturn + sharp 2008–2010 surge.
    final dotComBump = 0.42 * math.exp(-math.pow((t - 0.28) / 0.14, 2));
    final greatRecession = 1.45 * math.exp(-math.pow((t - 0.96) / 0.16, 2));
    final macro = 1.0 + dotComBump + greatRecession;
    final values = <String, double>{};
    for (var k = 0; k < _industries.length; k++) {
      final seasonal = 0.08 * math.sin((m % 12) * math.pi / 6 + k * 0.7);
      final ripple = 0.05 * math.cos(m * 0.23 + k * 1.3);
      final factor = 1.0 + (macro - 1.0) * recessionSensitivity[k];
      values[_industries[k]] =
          baseLevels[k] * (factor + seasonal + ripple).clamp(0.45, 4.0);
    }
    rows.add(_UnemploymentRow(date, values));
  }
  return rows;
}

final List<_UnemploymentRow> _unemploymentData = _buildUnemploymentData();

enum _StackOrderMode(final String label, final StackOrder order) {
  none('Default', stackOrderNone),
  descending('Largest first', stackOrderDescending),
  insideOut('Inside-out', stackOrderInsideOut),
}

/// Live miniature thumbnail for the Stacked area chart gallery card.
class const StackedAreaThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [StackedAreaThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _StackedAreaThumbnailPainter());
  }
}

class _StackedAreaThumbnailPainter() extends CustomPainter {
  static final List<Color> _palette = schemeTableau10.toUiColors();

  @override
  void paint(Canvas canvas, Size size) {
    const pad = 8.0;
    final s = stack<_UnemploymentRow, String>(keys: _industries)
      ..value = ((row, key, _, _) => row.values[key] ?? 0);
    final series = s(_unemploymentData);
    var yMax = 0.0;
    for (final layer in series) {
      for (final pt in layer.points) {
        if (pt.y1 > yMax) yMax = pt.y1;
      }
    }

    final x = scaleUtc(
      domain: [_unemploymentData.first.date, _unemploymentData.last.date],
      range: [pad, size.width - pad],
    );
    final y = scaleLinear(
      domain: [0, yMax * 1.04],
      range: [size.height - pad, pad],
    );

    final areaGen = area<StackPoint<_UnemploymentRow>>()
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
  bool shouldRepaint(covariant _StackedAreaThumbnailPainter oldDelegate) =>
      false;
}

/// Interactive U.S. unemployment by industry Stacked area chart
/// (`@d3/stacked-area-chart/2`).
class const StackedAreaPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [StackedAreaPage].
  this;

  @override
  State<StackedAreaPage> createState() => _StackedAreaPageState();
}

class _StackedAreaPageState() extends State<StackedAreaPage> {
  _StackOrderMode _orderMode = _StackOrderMode.none;
  String? _selectedIndustry;
  final ValueNotifier<int?> _hoveredIndex = ValueNotifier<int?>(null);
  final AxisPaintCache _axisCache = AxisPaintCache();
  final d3fmt.NumberFormat _countFmt = d3fmt.format(',.0f');
  final d3tfmt.TimeFormat _dateFmt = d3tfmt.utcFormat('%b %Y');
  final d3arr.Bisector<_UnemploymentRow, DateTime> _bisector = d3arr
      .bisector<_UnemploymentRow, DateTime>((d) => d.date);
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
              for (final mode in _StackOrderMode.values)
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
              for (var i = 0; i < _industries.length; i++)
                InkWell(
                  borderRadius: BorderRadius.circular(999),
                  onTap: () => setState(() {
                    final key = _industries[i];
                    _selectedIndustry = _selectedIndustry == key ? null : key;
                  }),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: _selectedIndustry == _industries[i]
                          ? _palette[i % _palette.length].withValues(
                              alpha: 0.22,
                            )
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: _selectedIndustry == _industries[i]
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
                          _industries[i],
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                fontWeight: _selectedIndustry == _industries[i]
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
              'Tap an industry pill to isolate its band, or hover the chart '
              'to inspect monthly unemployment (thousands).',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            );
          }
          final row = _unemploymentData[idx];
          final total = row.values.values.fold<double>(0, (a, b) => a + b);
          final focusKey = _selectedIndustry;
          final focusVal = focusKey != null ? row.values[focusKey] : null;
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
                'Total ${_countFmt(total)}k',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (focusKey != null && focusVal != null)
                Text(
                  '$focusKey: ${_countFmt(focusVal)}k '
                  '(${(focusVal / total * 100).toStringAsFixed(1)}%)',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.w600,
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
            const marginLeft = 62.0;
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
              domain: [
                _unemploymentData.first.date,
                _unemploymentData.last.date,
              ],
              range: [marginLeft, marginLeft + plotW],
            );
            final target = x.invert(local.dx);
            final i = _bisector
                .center(_unemploymentData, target)
                .clamp(0, _unemploymentData.length - 1);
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
                painter: _StackedAreaPainter(
                  order: _orderMode.order,
                  selectedIndustry: _selectedIndustry,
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
          'Built with flutter_d3_shape_port (stack, area), '
          'flutter_d3_scale_port (scaleUtc, scaleLinear), '
          'flutter_d3_scale_chromatic_port (schemeTableau10), and '
          'flutter_d3_axis_port.',
    );
  }
}

class _StackedAreaPainter({
  required final StackOrder order,
  required final String? selectedIndustry,
  required final ValueNotifier<int?> hoveredIndex,
  required final ColorScheme colorScheme,
  required final AxisPaintCache axisCache,
}) extends CustomPainter {
  this : super(repaint: hoveredIndex);

  static final List<Color> _palette = schemeTableau10.toUiColors();
  static final d3fmt.NumberFormat _yFmt = d3fmt.format(',.0f');

  @override
  void paint(Canvas canvas, Size size) {
    const marginLeft = 62.0;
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

    final s = stack<_UnemploymentRow, String>(keys: _industries, order: order)
      ..value = ((row, key, _, _) => row.values[key] ?? 0);
    final series = s(_unemploymentData);
    var yMax = 0.0;
    for (final layer in series) {
      for (final pt in layer.points) {
        if (pt.y1 > yMax) yMax = pt.y1;
      }
    }

    final x = scaleUtc(
      domain: [_unemploymentData.first.date, _unemploymentData.last.date],
      range: [0, plotWidth],
    );
    final y = scaleLinear(domain: [0, yMax], range: [plotHeight, 0])..nice();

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
      ..tickFormat = (v) => '${_yFmt(v)}k';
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

    final areaGen = area<StackPoint<_UnemploymentRow>>()
      ..x = ((d, _, _) => x(d.data.date))
      ..y0 = ((d, _, _) => y(d.y0))
      ..y1 = ((d, _, _) => y(d.y1));

    canvas
      ..save()
      ..translate(marginLeft, marginTop);

    final fillPaint = Paint()..style = PaintingStyle.fill;
    for (final layer in series) {
      final colorIdx = _industries.indexOf(layer.key);
      final baseColor = _palette[colorIdx % _palette.length];
      final dimmed = selectedIndustry != null && selectedIndustry != layer.key;
      fillPaint.color = dimmed ? baseColor.withValues(alpha: 0.16) : baseColor;
      canvas.drawPath(areaGen.toUiPath(layer.points), fillPaint);
    }

    final idx = hoveredIndex.value;
    if (idx != null) {
      final px = x(_unemploymentData[idx].date);
      canvas.drawLine(
        Offset(px, 0),
        Offset(px, plotHeight),
        Paint()
          ..color = colorScheme.onSurface.withValues(alpha: 0.7)
          ..strokeWidth = 1.2,
      );
    }

    canvas.restore();

    paintAxis(
      canvas,
      bottomAxis.layout(),
      origin: Offset(marginLeft, marginTop + plotHeight),
      cache: axisCache,
      style: AxisStyle(domainColor: domainColor, labelStyle: labelStyle),
    );
  }

  @override
  bool shouldRepaint(covariant _StackedAreaPainter oldDelegate) =>
      order != oldDelegate.order ||
      selectedIndustry != oldDelegate.selectedIndustry ||
      colorScheme != oldDelegate.colorScheme;
}
