// Original code, not ported from D3: Horizontal bar chart example (@d3/horizontal-bar-chart/2).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_axis_port/flutter_d3_axis_port.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:material_ui/material_ui.dart' hide Axis;

final class const _LetterDatum(final String letter, final double frequency);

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

enum _HorizontalBarSort(final String label) {
  descending('Descending'),
  ascending('Ascending'),
  alphabetical('A–Z'),
}

List<_LetterDatum> _sortedLetters(_HorizontalBarSort order) {
  final list = List<_LetterDatum>.of(_letterFrequencies);
  switch (order) {
    case _HorizontalBarSort.descending:
      list.sort((a, b) => b.frequency.compareTo(a.frequency));
    case _HorizontalBarSort.ascending:
      list.sort((a, b) => a.frequency.compareTo(b.frequency));
    case _HorizontalBarSort.alphabetical:
      list.sort((a, b) => a.letter.compareTo(b.letter));
  }
  return list;
}

/// Live miniature thumbnail for the Horizontal bar chart gallery card.
class const HorizontalBarThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [HorizontalBarThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _HorizontalBarThumbnailPainter(
        barColor: const Color(0xFF4682B4),
        axisColor: scheme.outlineVariant,
        devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
      ),
    );
  }
}

class _HorizontalBarThumbnailPainter({
  required final Color barColor,
  required final Color axisColor,
  required final double devicePixelRatio,
}) extends CustomPainter {
  final List<_LetterDatum> _data = _sortedLetters(_HorizontalBarSort.descending)
      .take(14)
      .toList();

  @override
  void paint(Canvas canvas, Size size) {
    const padLeft = 10.0;
    const padRight = 10.0;
    const padTop = 8.0;
    const padBottom = 8.0;
    final w = math.max<double>(1, size.width - padLeft - padRight);
    final h = math.max<double>(1, size.height - padTop - padBottom);

    final y = scaleBand<String>(
      domain: [for (final d in _data) d.letter],
      range: [padTop, padTop + h],
    )..padding = 0.2;
    final x = scaleLinear(domain: [0, 0.13], range: [padLeft, padLeft + w]);

    final paint = Paint()..color = barColor;
    final bh = y.bandwidth;
    for (final d in _data) {
      final by = y(d.letter);
      if (by == null) continue;
      final bx = x(d.frequency);
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(padLeft, by, math.max<double>(1, bx - padLeft), bh),
          topRight: const Radius.circular(1.5),
          bottomRight: const Radius.circular(1.5),
        ),
        paint,
      );
    }

    // A hairline is the cheapest stroke on the web renderer; the alpha keeps
    // the ink of the old 1 logical px line.
    canvas.drawLine(
      const Offset(padLeft, padTop),
      Offset(padLeft, padTop + h),
      Paint()
        ..color = axisColor.withValues(
          alpha: (axisColor.a * devicePixelRatio).clamp(0.0, 1.0),
        )
        ..strokeWidth = 0,
    );
  }

  @override
  bool shouldRepaint(covariant _HorizontalBarThumbnailPainter oldDelegate) =>
      barColor != oldDelegate.barColor ||
      axisColor != oldDelegate.axisColor ||
      devicePixelRatio != oldDelegate.devicePixelRatio;
}

/// Interactive Horizontal bar chart visualization
/// (`@d3/horizontal-bar-chart/2`).
class const HorizontalBarPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [HorizontalBarPage].
  this;

  @override
  State<HorizontalBarPage> createState() => _HorizontalBarPageState();
}

class _HorizontalBarPageState() extends State<HorizontalBarPage> {
  _HorizontalBarSort _order = _HorizontalBarSort.descending;
  final ValueNotifier<String?> _hoveredLetter = ValueNotifier<String?>(null);
  final AxisPaintCache _axisCache = AxisPaintCache();
  final d3fmt.NumberFormat _pctFmt = d3fmt.format('.1%');

  @override
  void dispose() {
    _hoveredLetter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = _sortedLetters(_order);
    final scheme = Theme.of(context).colorScheme;
    final byLetter = <String, double>{
      for (final d in data) d.letter: d.frequency,
    };

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 540,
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
          for (final order in _HorizontalBarSort.values)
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
              'Hover or tap any horizontal bar to inspect English letter '
              'frequency (26 letters, formatted with d3-format).',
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
            const top = 34.0;
            const bottom = 14.0;
            final plotH = math.max<double>(1, size.height - top - bottom);
            final y = scaleBand<String>(
              domain: [for (final d in data) d.letter],
              range: [top, top + plotH],
            )..padding = 0.14;
            final step = y.step;
            if (step <= 0 ||
                localPosition.dy < top ||
                localPosition.dy > top + plotH) {
              _hoveredLetter.value = null;
              return;
            }
            final idx = ((localPosition.dy - top) / step).floor().clamp(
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
                painter: _HorizontalBarPainter(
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
          'flutter_d3_axis_port (Axis.linear top, Axis.band left, paintAxis), '
          "and flutter_d3_format_port (format('.1%')). Value labels sit "
          'inside wide bars and outside narrow ones.',
    );
  }
}

class _HorizontalBarPainter({
  required final List<_LetterDatum> data,
  required final ValueNotifier<String?> hoveredLetter,
  required final ColorScheme colorScheme,
  required final AxisPaintCache axisCache,
}) extends CustomPainter {
  this : super(repaint: hoveredLetter);

  static final d3fmt.NumberFormat _tickFmt = d3fmt.format('.0%');
  static final d3fmt.NumberFormat _barFmt = d3fmt.format('.1%');

  @override
  void paint(Canvas canvas, Size size) {
    const marginLeft = 36.0;
    const marginRight = 46.0;
    const marginTop = 34.0;
    const marginBottom = 14.0;

    final plotW = math.max<double>(40, size.width - marginLeft - marginRight);
    final plotH = math.max<double>(40, size.height - marginTop - marginBottom);

    final x = scaleLinear(domain: [0, 0.13], range: [0, plotW])..nice();
    final y = scaleBand<String>(
      domain: [for (final d in data) d.letter],
      range: [0, plotH],
    )..padding = 0.14;

    final domainColor = colorScheme.onSurface.withValues(alpha: 0.65);
    final gridColor = colorScheme.outlineVariant.withValues(alpha: 0.55);
    final labelStyle = TextStyle(
      color: colorScheme.onSurface.withValues(alpha: 0.85),
      fontSize: 11,
      fontFamily: 'sans-serif',
    );

    final topAxis = Axis.linear(AxisOrientation.top, x)
      ..ticksCount(6)
      ..tickSizeOuter = 0
      ..tickFormat = _tickFmt.call;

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

    final hovered = hoveredLetter.value;
    final bh = y.bandwidth;
    final baseColor = colorScheme.brightness == Brightness.dark
        ? const Color(0xFF60A5FA)
        : const Color(0xFF4682B4);
    final highlightColor = colorScheme.primary;
    final barPaint = Paint()..style = PaintingStyle.fill;

    final insideLabelStyle = TextStyle(
      color: colorScheme.brightness == Brightness.dark
          ? const Color(0xFF0F172A)
          : Colors.white,
      fontSize: 10,
      fontWeight: FontWeight.w600,
      fontFamily: 'sans-serif',
    );
    final outsideLabelStyle = TextStyle(
      color: colorScheme.onSurface.withValues(alpha: 0.82),
      fontSize: 10,
      fontWeight: FontWeight.w500,
      fontFamily: 'sans-serif',
    );

    for (final d in data) {
      final by = y(d.letter);
      if (by == null) continue;
      final bw = x(d.frequency);
      final isHovered = hovered == d.letter;
      barPaint.color = isHovered
          ? highlightColor
          : hovered == null
          ? baseColor
          : baseColor.withValues(alpha: 0.45);
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(marginLeft, marginTop + by, bw, bh),
          topRight: const Radius.circular(3),
          bottomRight: const Radius.circular(3),
        ),
        barPaint,
      );

      final label = _barFmt(d.frequency);
      final isInside = bw >= 44;
      final tp = TextPainter(
        text: TextSpan(
          text: label,
          style: isInside ? insideLabelStyle : outsideLabelStyle,
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final textY = marginTop + by + (bh - tp.height) / 2;
      final textX = isInside
          ? marginLeft + bw - tp.width - 5
          : marginLeft + bw + 5;
      tp.paint(canvas, Offset(textX, textY));
    }

    paintAxis(
      canvas,
      leftAxis.layout(),
      origin: const Offset(marginLeft, marginTop),
      cache: axisCache,
      style: AxisStyle(domainColor: domainColor, labelStyle: labelStyle),
    );
  }

  @override
  bool shouldRepaint(covariant _HorizontalBarPainter oldDelegate) =>
      data != oldDelegate.data || colorScheme != oldDelegate.colorScheme;
}
