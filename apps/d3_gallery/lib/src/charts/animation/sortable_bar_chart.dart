// Original code, not ported from D3: Sortable Bar Chart (@d3/bar-chart-transitions/2).

import 'dart:async';
import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_axis_port/flutter_d3_axis_port.dart';
import 'package:flutter_d3_ease_port/flutter_d3_ease_port.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:material_ui/material_ui.dart' hide Axis;

final class const _SortableLetter(final String letter, final double frequency);

const List<_SortableLetter> _englishLetters = [
  _SortableLetter('A', 0.08167),
  _SortableLetter('B', 0.01492),
  _SortableLetter('C', 0.02782),
  _SortableLetter('D', 0.04253),
  _SortableLetter('E', 0.12702),
  _SortableLetter('F', 0.02288),
  _SortableLetter('G', 0.02015),
  _SortableLetter('H', 0.06094),
  _SortableLetter('I', 0.06966),
  _SortableLetter('J', 0.00153),
  _SortableLetter('K', 0.00772),
  _SortableLetter('L', 0.04025),
  _SortableLetter('M', 0.02406),
  _SortableLetter('N', 0.06749),
  _SortableLetter('O', 0.07507),
  _SortableLetter('P', 0.01929),
  _SortableLetter('Q', 0.00095),
  _SortableLetter('R', 0.05987),
  _SortableLetter('S', 0.06327),
  _SortableLetter('T', 0.09056),
  _SortableLetter('U', 0.02758),
  _SortableLetter('V', 0.00978),
  _SortableLetter('W', 0.02360),
  _SortableLetter('X', 0.00150),
  _SortableLetter('Y', 0.01974),
  _SortableLetter('Z', 0.00074),
];

enum _BarSortOrder(final String label) {
  alphabetical('Alphabetical'),
  descending('Descending'),
  ascending('Ascending'),
}

List<String> _orderedLetters(_BarSortOrder order) {
  final list = List<_SortableLetter>.of(_englishLetters);
  switch (order) {
    case _BarSortOrder.alphabetical:
      list.sort((a, b) => a.letter.compareTo(b.letter));
    case _BarSortOrder.descending:
      list.sort((a, b) => b.frequency.compareTo(a.frequency));
    case _BarSortOrder.ascending:
      list.sort((a, b) => a.frequency.compareTo(b.frequency));
  }
  return [for (final d in list) d.letter];
}

Map<String, int> _rankMap() {
  final desc = _orderedLetters(_BarSortOrder.descending);
  return {for (var i = 0; i < desc.length; i++) desc[i]: i + 1};
}

final Map<String, int> _frequencyRank = _rankMap();
final Map<String, double> _frequencyByLetter = {
  for (final d in _englishLetters) d.letter: d.frequency,
};

/// Static miniature thumbnail for the Sortable Bar Chart gallery card.
class const SortableBarChartThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [SortableBarChartThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _SortableBarThumbnailPainter(
        barColor: scheme.brightness == Brightness.dark
            ? const Color(0xFF60A5FA)
            : const Color(0xFF4682B4),
        axisColor: scheme.outlineVariant,
      ),
    );
  }
}

class _SortableBarThumbnailPainter({
  required final Color barColor,
  required final Color axisColor,
}) extends CustomPainter {
  static final List<_SortableLetter> _sorted = List<_SortableLetter>.of(
    _englishLetters,
  )..sort((a, b) => b.frequency.compareTo(a.frequency));

  @override
  void paint(Canvas canvas, Size size) {
    const padX = 10.0;
    const padY = 10.0;
    final w = math.max<double>(10, size.width - padX * 2);
    final h = math.max<double>(10, size.height - padY * 2);

    final x = scaleBand<String>(
      domain: [for (final d in _sorted) d.letter],
      range: [padX, padX + w],
    )..padding = 0.16;
    final y = scaleLinear(domain: [0, 0.13], range: [padY + h, padY]);

    final paint = Paint()..color = barColor;
    final bw = x.bandwidth;
    for (final d in _sorted) {
      final bx = x(d.letter);
      if (bx == null) continue;
      final by = y(d.frequency);
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTRB(bx, by, bx + bw, padY + h),
          topLeft: const Radius.circular(1.5),
          topRight: const Radius.circular(1.5),
        ),
        paint,
      );
    }

    canvas.drawLine(
      Offset(padX, padY + h),
      Offset(padX + w, padY + h),
      Paint()
        ..color = axisColor
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(covariant _SortableBarThumbnailPainter oldDelegate) =>
      barColor != oldDelegate.barColor || axisColor != oldDelegate.axisColor;
}

/// Interactive Sortable Bar Chart visualization
/// (`@d3/bar-chart-transitions/2`).
class const SortableBarChartPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [SortableBarChartPage].
  this;

  @override
  State<SortableBarChartPage> createState() => _SortableBarChartPageState();
}

class _SortableBarChartPageState()
    extends State<SortableBarChartPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1150),
  );

  _BarSortOrder _order = _BarSortOrder.alphabetical;
  bool _autoCycle = false;
  Timer? _cycleTimer;

  // Normalized index positions in [0, 25] per letter so bars slide smoothly
  // regardless of layout resizes, with staggered per-letter delays.
  late Map<String, double> _fromPos = _indexMap(_order);
  late Map<String, double> _toPos = Map<String, double>.of(_fromPos);
  late Map<String, int> _staggerRank = _intIndexMap(_order);

  final ValueNotifier<String?> _hoveredLetter = ValueNotifier<String?>(null);
  final AxisPaintCache _axisCache = AxisPaintCache();
  final d3fmt.NumberFormat _pctFmt = d3fmt.format('.2%');

  static Map<String, double> _indexMap(_BarSortOrder order) {
    final letters = _orderedLetters(order);
    return {for (var i = 0; i < letters.length; i++) letters[i]: i.toDouble()};
  }

  static Map<String, int> _intIndexMap(_BarSortOrder order) {
    final letters = _orderedLetters(order);
    return {for (var i = 0; i < letters.length; i++) letters[i]: i};
  }

  double _staggeredT(String letter, double rawT) {
    const moveFraction = 0.56;
    const maxDelay = 1.0 - moveFraction;
    final rank = _staggerRank[letter] ?? 0;
    final delay = (rank / 25) * maxDelay;
    final local = ((rawT - delay) / moveFraction).clamp(0.0, 1.0);
    return easeCubicInOut(local);
  }

  double _currentPos(String letter) {
    final from = _fromPos[letter] ?? 0;
    final to = _toPos[letter] ?? 0;
    final t = _staggeredT(letter, _controller.value);
    return from + (to - from) * t;
  }

  void _setOrder(_BarSortOrder next) {
    if (next == _order) return;
    final snapshot = {
      for (final d in _englishLetters) d.letter: _currentPos(d.letter),
    };
    final target = _indexMap(next);
    final stagger = _intIndexMap(next);
    setState(() {
      _order = next;
      _fromPos = snapshot;
      _toPos = target;
      _staggerRank = stagger;
    });
    _controller
      ..value = 0
      ..forward();
  }

  void _setAutoCycle(bool enabled) {
    _cycleTimer?.cancel();
    _cycleTimer = null;
    setState(() => _autoCycle = enabled);
    if (enabled) {
      const cycle = _BarSortOrder.values;
      _cycleTimer = Timer.periodic(const Duration(milliseconds: 2200), (_) {
        if (!mounted) return;
        final nextIdx = (cycle.indexOf(_order) + 1) % cycle.length;
        _setOrder(cycle[nextIdx]);
      });
    }
  }

  @override
  void dispose() {
    _cycleTimer?.cancel();
    _controller.dispose();
    _hoveredLetter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 460,
      controls: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'Order',
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          for (final order in _BarSortOrder.values)
            ChoiceChip(
              label: Text(order.label),
              selected: _order == order,
              onSelected: (_) => _setOrder(order),
            ),
          const SizedBox(width: 6),
          FilterChip(
            label: const Text('Auto-cycle'),
            avatar: Icon(
              _autoCycle ? Icons.pause_circle_outline : Icons.autorenew,
              size: 16,
            ),
            selected: _autoCycle,
            onSelected: _setAutoCycle,
          ),
        ],
      ),
      readout: ValueListenableBuilder<String?>(
        valueListenable: _hoveredLetter,
        builder: (context, letter, _) {
          if (letter == null) {
            return Text(
              'Switch order to watch staggered horizontal bar transitions. '
              'Hover any bar to inspect English letter frequency.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            );
          }
          final freq = _frequencyByLetter[letter] ?? 0;
          final rank = _frequencyRank[letter] ?? 0;
          return Wrap(
            spacing: 12,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Letter "$letter"',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                _pctFmt(freq),
                style: theme.textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'Rank #$rank of 26',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontFamily: 'monospace',
                ),
              ),
            ],
          );
        },
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          const marginLeft = 48.0;
          const marginRight = 20.0;
          const marginTop = 22.0;
          const marginBottom = 34.0;
          final plotW = math.max<double>(
            40,
            size.width - marginLeft - marginRight,
          );
          final plotH = math.max<double>(
            40,
            size.height - marginTop - marginBottom,
          );

          void hitTest(Offset local) {
            final px = local.dx - marginLeft;
            final py = local.dy - marginTop;
            if (px < 0 || px > plotW || py < 0 || py > plotH) {
              _hoveredLetter.value = null;
              return;
            }
            final slotScale = scaleBand<int>(
              domain: List<int>.generate(26, (i) => i),
              range: [0, plotW],
            )..padding = 0.14;
            final bw = slotScale.bandwidth;
            final step = slotScale.step;
            final x0 = slotScale(0) ?? 0;

            String? match;
            var bestDist = double.infinity;
            for (final d in _englishLetters) {
              final cx = x0 + _currentPos(d.letter) * step + bw / 2;
              final dist = (px - cx).abs();
              if (dist <= bw * 0.65 && dist < bestDist) {
                bestDist = dist;
                match = d.letter;
              }
            }
            _hoveredLetter.value = match;
          }

          return MouseRegion(
            onHover: (e) => hitTest(e.localPosition),
            onExit: (_) => _hoveredLetter.value = null,
            child: GestureDetector(
              onTapDown: (d) => hitTest(d.localPosition),
              child: CustomPaint(
                size: size,
                painter: _SortableBarPainter(
                  fromPos: _fromPos,
                  toPos: _toPos,
                  staggerRank: _staggerRank,
                  animation: _controller,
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
          'flutter_d3_ease_port (easeCubicInOut), flutter_d3_axis_port '
          '(Axis.linear, paintAxis), and flutter_d3_format_port.',
    );
  }
}

class _SortableBarPainter({
  required final Map<String, double> fromPos,
  required final Map<String, double> toPos,
  required final Map<String, int> staggerRank,
  required final Animation<double> animation,
  required final ValueNotifier<String?> hoveredLetter,
  required final ColorScheme colorScheme,
  required final AxisPaintCache axisCache,
}) extends CustomPainter {
  this : super(repaint: Listenable.merge([animation, hoveredLetter]));

  static final d3fmt.NumberFormat _tickFmt = d3fmt.format('.0%');
  static final d3fmt.NumberFormat _valFmt = d3fmt.format('.1%');

  @override
  void paint(Canvas canvas, Size size) {
    const marginLeft = 48.0;
    const marginRight = 20.0;
    const marginTop = 22.0;
    const marginBottom = 34.0;

    final plotW = math.max<double>(40, size.width - marginLeft - marginRight);
    final plotH = math.max<double>(40, size.height - marginTop - marginBottom);

    final slotScale = scaleBand<int>(
      domain: List<int>.generate(26, (i) => i),
      range: [0, plotW],
    )..padding = 0.14;
    final y = scaleLinear(domain: [0, 0.13], range: [plotH, 0])..nice();

    final domainColor = colorScheme.onSurface.withValues(alpha: 0.6);
    final gridColor = colorScheme.outlineVariant.withValues(alpha: 0.55);
    final labelStyle = TextStyle(
      color: colorScheme.onSurface.withValues(alpha: 0.85),
      fontSize: 11,
      fontFamily: 'sans-serif',
    );

    final leftAxis = Axis.linear(AxisOrientation.left, y)
      ..ticksCount(6)
      ..tickSizeOuter = 0
      ..tickFormat = _tickFmt.call;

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

    // X-axis baseline.
    canvas.drawLine(
      Offset(marginLeft, marginTop + plotH),
      Offset(marginLeft + plotW, marginTop + plotH),
      Paint()
        ..color = domainColor
        ..strokeWidth = 1,
    );

    final bw = slotScale.bandwidth;
    final step = slotScale.step;
    final x0 = slotScale(0) ?? 0;
    final rawT = animation.value.clamp(0.0, 1.0);
    final hovered = hoveredLetter.value;

    final baseColor = colorScheme.brightness == Brightness.dark
        ? const Color(0xFF60A5FA)
        : const Color(0xFF4682B4);
    final highlightColor = colorScheme.primary;
    final barPaint = Paint()..style = PaintingStyle.fill;

    const moveFraction = 0.56;
    const maxDelay = 1.0 - moveFraction;

    for (final d in _englishLetters) {
      final rank = staggerRank[d.letter] ?? 0;
      final delay = (rank / 25) * maxDelay;
      final localT = easeCubicInOut(
        ((rawT - delay) / moveFraction).clamp(0.0, 1.0),
      );
      final from = fromPos[d.letter] ?? 0;
      final to = toPos[d.letter] ?? 0;
      final pos = from + (to - from) * localT;

      final bx = marginLeft + x0 + pos * step;
      final by = marginTop + y(d.frequency);
      final bh = math.max<double>(1, marginTop + plotH - by);
      final isHovered = hovered == d.letter;

      barPaint.color = isHovered
          ? highlightColor
          : hovered == null
          ? baseColor
          : baseColor.withValues(alpha: 0.42);

      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(bx, by, bw, bh),
          topLeft: const Radius.circular(3),
          topRight: const Radius.circular(3),
        ),
        barPaint,
      );

      // Sliding X-axis letter tick label moves with its bar.
      final tickTp = TextPainter(
        text: TextSpan(
          text: d.letter,
          style: TextStyle(
            color: isHovered
                ? colorScheme.primary
                : colorScheme.onSurface.withValues(alpha: 0.85),
            fontSize: 11,
            fontWeight: isHovered ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tickTp.paint(
        canvas,
        Offset(bx + (bw - tickTp.width) / 2, marginTop + plotH + 7),
      );

      if (isHovered) {
        final valTp = TextPainter(
          text: TextSpan(
            text: _valFmt(d.frequency),
            style: TextStyle(
              color: colorScheme.primary,
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              fontFamily: 'monospace',
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        valTp.paint(
          canvas,
          Offset(bx + (bw - valTp.width) / 2, math.max<double>(4, by - 16)),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SortableBarPainter oldDelegate) =>
      fromPos != oldDelegate.fromPos ||
      toPos != oldDelegate.toPos ||
      colorScheme != oldDelegate.colorScheme;
}
