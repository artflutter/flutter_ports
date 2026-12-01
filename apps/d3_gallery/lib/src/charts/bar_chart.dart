// Original code, not ported from D3: Bar chart example (@d3/bar-chart/2).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_axis_port/flutter_d3_axis_port.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:material_ui/material_ui.dart' hide Axis;

final class const _LetterDatum(final String letter, final double frequency);

/// Standard English letter frequencies (matching `@d3/bar-chart/2`).
const List<_LetterDatum> _letterFrequencies = [
  _LetterDatum('A', 0.08167),
  _LetterDatum('B', 0.01492),
  _LetterDatum('C', 0.02782),
  _LetterDatum('D', 0.04253),
  _LetterDatum('E', 0.12702),
  _LetterDatum('F', 0.02288),
  _LetterDatum('G', 0.02015),
  _LetterDatum('H', 0.06094),
  _LetterDatum('I', 0.06966),
  _LetterDatum('J', 0.00153),
  _LetterDatum('K', 0.00772),
  _LetterDatum('L', 0.04025),
  _LetterDatum('M', 0.02406),
  _LetterDatum('N', 0.06749),
  _LetterDatum('O', 0.07507),
  _LetterDatum('P', 0.01929),
  _LetterDatum('Q', 0.00095),
  _LetterDatum('R', 0.05987),
  _LetterDatum('S', 0.06327),
  _LetterDatum('T', 0.09056),
  _LetterDatum('U', 0.02758),
  _LetterDatum('V', 0.00978),
  _LetterDatum('W', 0.02360),
  _LetterDatum('X', 0.00150),
  _LetterDatum('Y', 0.01974),
  _LetterDatum('Z', 0.00074),
];

enum _BarSortOrder(final String label) {
  descending('Descending'),
  ascending('Ascending'),
  alphabetical('A–Z'),
}

List<_LetterDatum> _sortedData(_BarSortOrder order) {
  final list = List<_LetterDatum>.of(_letterFrequencies);
  switch (order) {
    case _BarSortOrder.descending:
      list.sort((a, b) => b.frequency.compareTo(a.frequency));
    case _BarSortOrder.ascending:
      list.sort((a, b) => a.frequency.compareTo(b.frequency));
    case _BarSortOrder.alphabetical:
      list.sort((a, b) => a.letter.compareTo(b.letter));
  }
  return list;
}

/// Live miniature thumbnail for the Bar chart gallery card.
class const BarChartThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [BarChartThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _BarThumbnailPainter(
        barColor: const Color(0xFF4682B4),
        axisColor: scheme.outlineVariant,
      ),
    );
  }
}

class _BarThumbnailPainter({
  required final Color barColor,
  required final Color axisColor,
}) extends CustomPainter {
  final List<_LetterDatum> _data = _sortedData(_BarSortOrder.descending);

  @override
  void paint(Canvas canvas, Size size) {
    const padX = 8.0;
    const padTop = 8.0;
    const padBottom = 10.0;
    final w = math.max<double>(1, size.width - padX * 2);
    final h = math.max<double>(1, size.height - padTop - padBottom);

    final x = scaleBand<String>(
      domain: [for (final d in _data) d.letter],
      range: [padX, padX + w],
    )..padding = 0.18;
    final y = scaleLinear(domain: [0, 0.13], range: [padTop + h, padTop]);

    final barPaint = Paint()..color = barColor;
    final bw = x.bandwidth;
    for (final d in _data) {
      final bx = x(d.letter);
      if (bx == null) continue;
      final by = y(d.frequency);
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(bx, by, bw, padTop + h - by),
          topLeft: const Radius.circular(1.5),
          topRight: const Radius.circular(1.5),
        ),
        barPaint,
      );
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
  bool shouldRepaint(covariant _BarThumbnailPainter oldDelegate) =>
      barColor != oldDelegate.barColor || axisColor != oldDelegate.axisColor;
}

/// Interactive Bar chart visualization (`@d3/bar-chart/2`).
class const BarChartPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [BarChartPage].
  this;

  @override
  State<BarChartPage> createState() => _BarChartPageState();
}

class _BarChartPageState() extends State<BarChartPage> {
  _BarSortOrder _order = _BarSortOrder.descending;
  final ValueNotifier<String?> _hoveredLetter = ValueNotifier<String?>(null);
  final AxisPaintCache _axisCache = AxisPaintCache();
  final d3fmt.NumberFormat _pctFmt = d3fmt.format('.2%');

  @override
  void dispose() {
    _hoveredLetter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = _sortedData(_order);
    final scheme = Theme.of(context).colorScheme;
    final byLetter = <String, double>{
      for (final d in data) d.letter: d.frequency,
    };

    return GalleryChartScaffold(
      entry: widget.entry,
      controls: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'Order',
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          for (final order in _BarSortOrder.values)
            ChoiceChip(
              label: Text(order.label),
              selected: _order == order,
              onSelected: (_) => setState(() => _order = order),
            ),
        ],
      ),
      readout: ValueListenableBuilder<String?>(
        valueListenable: _hoveredLetter,
        builder: (context, letter, _) {
          if (letter == null) {
            return Text(
              'Hover or tap any bar to inspect relative letter frequency '
              '(26 letters, English corpus).',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            );
          }
          final freq = byLetter[letter] ?? 0;
          return Row(
            children: [
              Text(
                'Letter "$letter"',
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(width: 12),
              Text(
                _pctFmt(freq),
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
          void updateHover(Offset localPosition) {
            const left = 54.0;
            const right = 24.0;
            final plotW = math.max<double>(1, size.width - left - right);
            final x = scaleBand<String>(
              domain: [for (final d in data) d.letter],
              range: [left, left + plotW],
            )..padding = 0.14;
            final step = x.step;
            if (step <= 0 ||
                localPosition.dx < left ||
                localPosition.dx > left + plotW) {
              _hoveredLetter.value = null;
              return;
            }
            final idx = ((localPosition.dx - left) / step).floor().clamp(
              0,
              data.length - 1,
            );
            _hoveredLetter.value = data[idx].letter;
          }

          return MouseRegion(
            onHover: (e) => updateHover(e.localPosition),
            onExit: (_) => _hoveredLetter.value = null,
            child: GestureDetector(
              onTapDown: (d) => updateHover(d.localPosition),
              child: CustomPaint(
                size: size,
                painter: _BarChartPainter(
                  data: data,
                  hoveredLetter: _hoveredLetter,
                  colorScheme: scheme,
                  axisCache: _axisCache,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_scale_port (scaleBand, scaleLinear), '
          'flutter_d3_axis_port (Axis.band, Axis.linear, paintAxis), and '
          'flutter_d3_format_port (format).',
    );
  }
}

class _BarChartPainter({
  required final List<_LetterDatum> data,
  required final ValueNotifier<String?> hoveredLetter,
  required final ColorScheme colorScheme,
  required final AxisPaintCache axisCache,
}) extends CustomPainter {
  this : super(repaint: hoveredLetter);

  static final d3fmt.NumberFormat _yTickFmt = d3fmt.format('.0%');

  @override
  void paint(Canvas canvas, Size size) {
    const marginLeft = 54.0;
    const marginRight = 24.0;
    const marginTop = 28.0;
    const marginBottom = 38.0;

    final plotWidth = math.max<double>(
      40,
      size.width - marginLeft - marginRight,
    );
    final plotHeight = math.max<double>(
      40,
      size.height - marginTop - marginBottom,
    );

    final x = scaleBand<String>(
      domain: [for (final d in data) d.letter],
      range: [0, plotWidth],
    )..padding = 0.14;

    final y = scaleLinear(domain: [0, 0.13], range: [plotHeight, 0])..nice();

    final domainColor = colorScheme.onSurface.withValues(alpha: 0.65);
    final gridColor = colorScheme.outlineVariant.withValues(alpha: 0.6);
    final labelStyle = TextStyle(
      color: colorScheme.onSurface.withValues(alpha: 0.8),
      fontSize: 11,
      fontFamily: 'sans-serif',
    );

    final leftAxis = Axis.linear(AxisOrientation.left, y)
      ..ticksCount(6)
      ..tickSizeOuter = 0
      ..tickFormat = _yTickFmt.call;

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
        gridLength: plotWidth,
      ),
    );

    final hovered = hoveredLetter.value;
    final bw = x.bandwidth;
    final baseColor = colorScheme.brightness == Brightness.dark
        ? const Color(0xFF60A5FA)
        : const Color(0xFF4682B4);
    final highlightColor = colorScheme.primary;
    final paint = Paint()..style = PaintingStyle.fill;

    for (final d in data) {
      final bx = x(d.letter);
      if (bx == null) continue;
      final top = y(d.frequency);
      final isHovered = hovered == d.letter;
      paint.color = isHovered
          ? highlightColor
          : hovered == null
          ? baseColor
          : baseColor.withValues(alpha: 0.55);
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(marginLeft + bx, marginTop + top, bw, plotHeight - top),
          topLeft: const Radius.circular(3),
          topRight: const Radius.circular(3),
        ),
        paint,
      );
    }

    paintAxis(
      canvas,
      bottomAxis.layout(),
      origin: Offset(marginLeft, marginTop + plotHeight),
      cache: axisCache,
      style: AxisStyle(domainColor: domainColor, labelStyle: labelStyle),
    );
  }

  @override
  bool shouldRepaint(covariant _BarChartPainter oldDelegate) =>
      data != oldDelegate.data || colorScheme != oldDelegate.colorScheme;
}
