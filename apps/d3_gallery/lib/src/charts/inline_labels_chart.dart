// Original code, not ported from D3: Inline labels (@d3/inline-labels).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_axis_port/flutter_d3_axis_port.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:flutter_d3_shape_port/flutter_d3_shape_port.dart';
import 'package:material_ui/material_ui.dart' hide Axis;

final class const _LabeledSeries(final String name, final List<double> values);

const List<int> _years = [2018, 2019, 2020, 2021, 2022, 2023, 2024, 2025, 2026];

/// Multi-series renewable generation trends (TWh-like index) for direct
/// inline labeling.
const List<_LabeledSeries> _labeledSeries = [
  _LabeledSeries('Solar', [18, 24, 32, 43, 58, 76, 98, 124, 152]),
  _LabeledSeries('Wind', [46, 52, 60, 68, 78, 88, 97, 108, 118]),
  _LabeledSeries('Hydro', [84, 86, 85, 87, 86, 88, 89, 90, 91]),
  _LabeledSeries('Storage', [4, 7, 11, 18, 27, 40, 56, 74, 95]),
];

enum _LabelPlacement(final String label) {
  inline('Inline values'),
  endOfLine('End-of-line tags'),
}

/// Live miniature thumbnail for the Inline labels gallery card.
class const InlineLabelsThumbnail({super.key}) extends StatelessWidget {
  /// Creates an [InlineLabelsThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _InlineLabelsPainter(
        placement: _LabelPlacement.inline,
        focusedSeries: null,
        colorScheme: scheme,
        axisCache: null,
        compact: true,
      ),
    );
  }
}

/// Interactive Inline labels chart (`@d3/inline-labels`).
class const InlineLabelsPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates an [InlineLabelsPage].
  this;

  @override
  State<InlineLabelsPage> createState() => _InlineLabelsPageState();
}

class _InlineLabelsPageState() extends State<InlineLabelsPage> {
  _LabelPlacement _placement = _LabelPlacement.inline;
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
            'Annotation',
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          for (final mode in _LabelPlacement.values)
            ChoiceChip(
              label: Text(mode.label),
              selected: _placement == mode,
              onSelected: (_) => setState(() => _placement = mode),
            ),
          const SizedBox(width: 8),
          for (final s in _labeledSeries)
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
              'Direct inline annotations eliminate eye travel between legend '
              'and data. Toggle a series chip to emphasize it.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            );
          }
          final s = _labeledSeries.firstWhere((e) => e.name == focused);
          return Text(
            'Focusing $focused · 2018 → 2026 growth from '
            '${s.values.first.round()} to ${s.values.last.round()}.',
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: scheme.onSurfaceVariant),
          );
        },
      ),
      chart: CustomPaint(
        painter: _InlineLabelsPainter(
          placement: _placement,
          focusedSeries: _focused,
          colorScheme: scheme,
          axisCache: _axisCache,
          compact: false,
        ),
      ),
      notes:
          'Built with flutter_d3_scale_port, flutter_d3_axis_port, '
          'flutter_d3_shape_port (line, curveMonotoneX), '
          'flutter_d3_scale_chromatic_port, and flutter_d3_format_port.',
    );
  }
}

class _InlineLabelsPainter({
  required final _LabelPlacement placement,
  required final String? focusedSeries,
  required final ColorScheme colorScheme,
  required final AxisPaintCache? axisCache,
  required final bool compact,
}) extends CustomPainter {
  static final List<Color> _palette = schemeTableau10.toUiColors();
  static final d3fmt.NumberFormat _valFmt = d3fmt.format('.0f');

  @override
  void paint(Canvas canvas, Size size) {
    final marginLeft = compact ? 10.0 : 48.0;
    final marginRight = compact ? 14.0 : 88.0;
    final marginTop = compact ? 10.0 : 28.0;
    final marginBottom = compact ? 10.0 : 38.0;

    final plotW = math.max<double>(20, size.width - marginLeft - marginRight);
    final plotH = math.max<double>(20, size.height - marginTop - marginBottom);

    final x = scaleLinear(
      domain: [_years.first, _years.last],
      range: [0, plotW],
    );
    final y = scaleLinear(domain: [0, 165], range: [plotH, 0]);

    if (!compact) {
      final bottomAxis = Axis.linear(AxisOrientation.bottom, x)
        ..ticksCount(_years.length)
        ..tickSizeOuter = 0
        ..tickFormat = (v) => '${v.round()}';

      paintAxis(
        canvas,
        bottomAxis.layout(),
        origin: Offset(marginLeft, marginTop + plotH),
        cache: axisCache,
        style: AxisStyle(
          domainColor: colorScheme.onSurface.withValues(alpha: 0.6),
          labelStyle: TextStyle(
            color: colorScheme.onSurface.withValues(alpha: 0.8),
            fontSize: 11,
          ),
        ),
      );
    }

    final lineGen = line<double>()
      ..x = ((_, i, _) => x(_years[i]))
      ..y = ((v, _, _) => y(v))
      ..curve = curveMonotoneX;

    canvas
      ..save()
      ..translate(marginLeft, marginTop);

    for (var sIdx = 0; sIdx < _labeledSeries.length; sIdx++) {
      final series = _labeledSeries[sIdx];
      final color = _palette[sIdx % _palette.length];
      final dimmed = focusedSeries != null && focusedSeries != series.name;
      final effectiveColor = dimmed ? color.withValues(alpha: 0.22) : color;

      canvas.drawPath(
        lineGen.toUiPath(series.values),
        Paint()
          ..color = effectiveColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = compact ? 1.8 : (dimmed ? 1.8 : 2.6)
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );

      if (compact) {
        final lx = x(_years.last);
        final ly = y(series.values.last);
        canvas.drawCircle(Offset(lx, ly), 2.8, Paint()..color = color);
        continue;
      }

      if (placement == _LabelPlacement.inline) {
        for (var i = 0; i < series.values.length; i++) {
          final px = x(_years[i]);
          final py = y(series.values[i]);
          final tp = TextPainter(
            text: TextSpan(
              text: _valFmt(series.values[i]),
              style: TextStyle(
                color: effectiveColor,
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                fontFamily: 'monospace',
              ),
            ),
            textDirection: TextDirection.ltr,
          )..layout();
          final pill = RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(px, py),
              width: tp.width + 8,
              height: tp.height + 4,
            ),
            const Radius.circular(4),
          );
          canvas.drawRRect(
            pill,
            Paint()..color = colorScheme.surfaceContainerLowest,
          );
          tp.paint(canvas, Offset(px - tp.width / 2, py - tp.height / 2));
        }
      } else {
        for (var i = 0; i < series.values.length; i++) {
          canvas.drawCircle(
            Offset(x(_years[i]), y(series.values[i])),
            3,
            Paint()..color = effectiveColor,
          );
        }
      }

      // Direct series name label at the right end of each line.
      final endX = x(_years.last) + 10;
      final endY = y(series.values.last);
      final nameTp = TextPainter(
        text: TextSpan(
          text: series.name,
          style: TextStyle(
            color: effectiveColor,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      nameTp.paint(canvas, Offset(endX, endY - nameTp.height / 2));
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _InlineLabelsPainter oldDelegate) =>
      placement != oldDelegate.placement ||
      focusedSeries != oldDelegate.focusedSeries ||
      colorScheme != oldDelegate.colorScheme;
}
