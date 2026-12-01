// Original code, not ported from D3: Directly labelling lines (@harrystevens/directly-labelling-lines).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_axis_port/flutter_d3_axis_port.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:flutter_d3_shape_port/flutter_d3_shape_port.dart';
import 'package:material_ui/material_ui.dart' hide Axis;

final class const _EnergySeries(final String name, final List<double> values);

const List<int> _years = [2016, 2017, 2018, 2019, 2020, 2021, 2022, 2023, 2024];

/// Multi-series clean-electricity share (%) with intentionally clustered right
/// endpoints so collision relaxation visibly resolves overlapping labels.
const List<_EnergySeries> _seriesData = [
  _EnergySeries('Norway', [
    97.2,
    97.4,
    97.6,
    97.5,
    98.1,
    98.4,
    98.2,
    98.5,
    98.7,
  ]),
  _EnergySeries('Sweden', [
    58.4,
    60.1,
    61.8,
    63.2,
    66.5,
    67.8,
    69.2,
    70.1,
    71.0,
  ]),
  _EnergySeries('Denmark', [
    56.2,
    62.5,
    64.0,
    68.4,
    71.2,
    72.1,
    73.8,
    72.9,
    72.4,
  ]),
  _EnergySeries('Portugal', [
    54.0,
    46.8,
    52.3,
    54.1,
    59.6,
    61.5,
    61.0,
    68.4,
    69.8,
  ]),
  _EnergySeries('Spain', [
    39.1,
    33.4,
    38.9,
    39.8,
    44.0,
    46.6,
    44.8,
    50.8,
    53.2,
  ]),
  _EnergySeries('Germany', [
    31.6,
    36.1,
    38.0,
    42.1,
    45.4,
    41.1,
    46.2,
    51.8,
    52.4,
  ]),
  _EnergySeries('UK', [24.5, 29.2, 33.1, 37.1, 43.1, 39.7, 42.4, 48.2, 51.1]),
  _EnergySeries('France', [
    18.9,
    17.8,
    20.6,
    21.4,
    24.8,
    22.9,
    24.5,
    26.8,
    28.4,
  ]),
];

enum _RelaxMode(final String label) {
  relaxed('Collision-relaxed'),
  naive('Naive (overlapping)'),
}

final class _LabelAnchor({
  required final int seriesIndex,
  required final double targetY,
  required var double y,
});

/// Iterative force-like relaxation that pushes colliding vertical label slots
/// apart while keeping them close to line endpoints inside `[0, maxY]`.
List<_LabelAnchor> _computeLabelAnchors(
  List<double> rawYs,
  double minSpacing,
  double maxY, {
  required bool relax,
}) {
  final anchors = [
    for (var i = 0; i < rawYs.length; i++)
      _LabelAnchor(seriesIndex: i, targetY: rawYs[i], y: rawYs[i]),
  ];
  if (!relax || anchors.length < 2) return anchors;

  anchors.sort((a, b) => a.targetY.compareTo(b.targetY));

  const iterations = 60;
  for (var iter = 0; iter < iterations; iter++) {
    var moved = false;
    // Push overlapping pairs apart symmetrically.
    for (var i = 0; i < anchors.length - 1; i++) {
      final a = anchors[i];
      final b = anchors[i + 1];
      final overlap = minSpacing - (b.y - a.y);
      if (overlap > 0.05) {
        final shift = overlap * 0.52;
        a.y -= shift;
        b.y += shift;
        moved = true;
      }
    }
    // Gentle spring pull toward the true endpoint y.
    for (final a in anchors) {
      a.y += (a.targetY - a.y) * 0.04;
      a.y = a.y.clamp(minSpacing * 0.5, math.max(minSpacing, maxY));
    }
    if (!moved) break;
  }

  // Final downward + upward sweep to guarantee strict separation.
  for (var i = 1; i < anchors.length; i++) {
    final prev = anchors[i - 1];
    final cur = anchors[i];
    if (cur.y - prev.y < minSpacing) {
      cur.y = prev.y + minSpacing;
    }
  }
  final overflow = anchors.last.y - maxY;
  if (overflow > 0) {
    anchors.last.y -= overflow;
    for (var i = anchors.length - 2; i >= 0; i--) {
      final next = anchors[i + 1];
      final cur = anchors[i];
      if (next.y - cur.y < minSpacing) {
        cur.y = next.y - minSpacing;
      }
    }
  }

  return anchors;
}

/// Live miniature thumbnail for the Directly labelling lines gallery card.
class const DirectlyLabellingLinesThumbnail({super.key})
    extends StatelessWidget {
  /// Creates a [DirectlyLabellingLinesThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _DirectlyLabellingLinesPainter(
        mode: _RelaxMode.relaxed,
        showLeaders: true,
        focusedSeries: null,
        colorScheme: scheme,
        axisCache: null,
        compact: true,
      ),
    );
  }
}

/// Interactive Directly labelling lines chart
/// (`@harrystevens/directly-labelling-lines`).
class const DirectlyLabellingLinesPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [DirectlyLabellingLinesPage].
  this;

  @override
  State<DirectlyLabellingLinesPage> createState() =>
      _DirectlyLabellingLinesPageState();
}

class _DirectlyLabellingLinesPageState()
    extends State<DirectlyLabellingLinesPage> {
  _RelaxMode _mode = _RelaxMode.relaxed;
  bool _showLeaders = true;
  String? _focused;
  final AxisPaintCache _axisCache = AxisPaintCache();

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
            'Placement',
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          for (final m in _RelaxMode.values)
            ChoiceChip(
              label: Text(m.label),
              selected: _mode == m,
              onSelected: (_) => setState(() => _mode = m),
            ),
          FilterChip(
            label: const Text('Leader lines'),
            selected: _showLeaders,
            onSelected: (v) => setState(() => _showLeaders = v),
          ),
          const SizedBox(width: 4),
          for (final s in _seriesData.take(5))
            FilterChip(
              label: Text(s.name),
              selected: _focused == s.name,
              onSelected: (_) => setState(() {
                _focused = _focused == s.name ? null : s.name;
              }),
            ),
        ],
      ),
      readout: Builder(
        builder: (context) {
          final focused = _focused;
          if (focused == null) {
            return Text(
              _mode == _RelaxMode.relaxed
                  ? 'Iterative vertical relaxation separates clustered right '
                        'labels (Denmark/Sweden/Portugal and Spain/Germany/UK).'
                  : 'Naive endpoint placement causes clustered labels to '
                        'collide and become unreadable.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            );
          }
          final s = _seriesData.firstWhere((e) => e.name == focused);
          return Text(
            '$focused · ${s.values.first.toStringAsFixed(1)}% (2016) → '
            '${s.values.last.toStringAsFixed(1)}% (2024)',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontFamily: 'monospace',
              color: scheme.onSurfaceVariant,
            ),
          );
        },
      ),
      chart: CustomPaint(
        painter: _DirectlyLabellingLinesPainter(
          mode: _mode,
          showLeaders: _showLeaders,
          focusedSeries: _focused,
          colorScheme: scheme,
          axisCache: _axisCache,
          compact: false,
        ),
      ),
      notes:
          'Built with flutter_d3_scale_port, flutter_d3_axis_port, '
          'flutter_d3_shape_port (line, curveMonotoneX), '
          'flutter_d3_scale_chromatic_port (schemeTableau10), and '
          'flutter_d3_format_port.',
    );
  }
}

class _DirectlyLabellingLinesPainter({
  required final _RelaxMode mode,
  required final bool showLeaders,
  required final String? focusedSeries,
  required final ColorScheme colorScheme,
  required final AxisPaintCache? axisCache,
  required final bool compact,
}) extends CustomPainter {
  static final List<Color> _palette = schemeTableau10.toUiColors();
  static final d3fmt.NumberFormat _pctFmt = d3fmt.format('.1f');

  @override
  void paint(Canvas canvas, Size size) {
    final marginLeft = compact ? 8.0 : 48.0;
    final marginRight = compact ? 34.0 : 146.0;
    final marginTop = compact ? 8.0 : 24.0;
    final marginBottom = compact ? 8.0 : 38.0;

    final plotW = math.max<double>(20, size.width - marginLeft - marginRight);
    final plotH = math.max<double>(20, size.height - marginTop - marginBottom);

    final x = scaleLinear(
      domain: [_years.first, _years.last],
      range: [0, plotW],
    );
    final y = scaleLinear(domain: [0, 105], range: [plotH, 0]);

    if (!compact) {
      final yAxis = Axis.linear(AxisOrientation.left, y)
        ..ticksCount(5)
        ..tickSizeOuter = 0
        ..tickFormat = (v) => '${v.round()}%';
      paintAxis(
        canvas,
        yAxis.layout(),
        origin: Offset(marginLeft, marginTop),
        cache: axisCache,
        style: AxisStyle(
          showDomain: false,
          showTicks: false,
          gridColor: colorScheme.outlineVariant.withValues(alpha: 0.45),
          gridLength: plotW,
          labelStyle: TextStyle(
            color: colorScheme.onSurfaceVariant,
            fontSize: 11,
          ),
        ),
      );

      final xAxis = Axis.linear(AxisOrientation.bottom, x)
        ..ticksCount(_years.length)
        ..tickSizeOuter = 0
        ..tickFormat = (v) => '${v.round()}';
      paintAxis(
        canvas,
        xAxis.layout(),
        origin: Offset(marginLeft, marginTop + plotH),
        cache: axisCache,
        style: AxisStyle(
          domainColor: colorScheme.outlineVariant,
          labelStyle: TextStyle(
            color: colorScheme.onSurfaceVariant,
            fontSize: 11,
          ),
        ),
      );
    }

    final lineGen = line<double>()
      ..x = ((_, i, _) => x(_years[i]))
      ..y = ((v, _, _) => y(v))
      ..curve = curveMonotoneX;

    final rawYs = [for (final s in _seriesData) y(s.values.last)];
    final anchors = _computeLabelAnchors(
      rawYs,
      compact ? 11.0 : 18.0,
      plotH,
      relax: mode == _RelaxMode.relaxed,
    );

    canvas
      ..save()
      ..translate(marginLeft, marginTop);

    // Draw lines first.
    for (var i = 0; i < _seriesData.length; i++) {
      final series = _seriesData[i];
      final color = _palette[i % _palette.length];
      final dimmed = focusedSeries != null && focusedSeries != series.name;
      final strokeColor = dimmed ? color.withValues(alpha: 0.2) : color;

      canvas.drawPath(
        lineGen.toUiPath(series.values),
        Paint()
          ..color = strokeColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = compact ? 1.4 : (dimmed ? 1.4 : 2.3)
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );

      final endX = x(_years.last);
      final endY = y(series.values.last);
      canvas.drawCircle(
        Offset(endX, endY),
        compact ? 1.8 : (dimmed ? 2.2 : 3.2),
        Paint()..color = strokeColor,
      );
    }

    // Draw leader lines and direct labels.
    final endX = x(_years.last);
    final labelStartX = endX + (compact ? 6.0 : 22.0);
    for (final anchor in anchors) {
      final idx = anchor.seriesIndex;
      final series = _seriesData[idx];
      final color = _palette[idx % _palette.length];
      final dimmed = focusedSeries != null && focusedSeries != series.name;
      final effectiveColor = dimmed ? color.withValues(alpha: 0.25) : color;

      if (compact) {
        // Miniature label bar representing separated tags.
        canvas.drawLine(
          Offset(labelStartX, anchor.y),
          Offset(labelStartX + 20, anchor.y),
          Paint()
            ..color = effectiveColor
            ..strokeWidth = 2.0
            ..strokeCap = StrokeCap.round,
        );
        continue;
      }

      if (showLeaders && (anchor.y - anchor.targetY).abs() > 1.0) {
        final elbowPath = Path()
          ..moveTo(endX + 4, anchor.targetY)
          ..lineTo(endX + 10, anchor.targetY)
          ..lineTo(labelStartX - 6, anchor.y)
          ..lineTo(labelStartX - 2, anchor.y);
        canvas.drawPath(
          elbowPath,
          Paint()
            ..color = effectiveColor.withValues(alpha: 0.55)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.1,
        );
      }

      final tp = TextPainter(
        text: TextSpan(
          children: [
            TextSpan(
              text: series.name,
              style: TextStyle(
                color: effectiveColor,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
            TextSpan(
              text: ' ${_pctFmt(series.values.last)}%',
              style: TextStyle(
                color: colorScheme.onSurfaceVariant.withValues(
                  alpha: dimmed ? 0.3 : 0.85,
                ),
                fontSize: 10.5,
                fontFamily: 'monospace',
              ),
            ),
          ],
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(labelStartX, anchor.y - tp.height / 2));
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _DirectlyLabellingLinesPainter oldDelegate) =>
      mode != oldDelegate.mode ||
      showLeaders != oldDelegate.showLeaders ||
      focusedSeries != oldDelegate.focusedSeries ||
      colorScheme != oldDelegate.colorScheme;
}
