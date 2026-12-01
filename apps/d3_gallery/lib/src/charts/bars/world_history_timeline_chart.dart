// Original code, not ported from D3: World history timeline (@tezzutezzu/world-history-timeline).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_axis_port/flutter_d3_axis_port.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:material_ui/material_ui.dart' hide Axis;

enum _WorldRegion(final String label, final int colorIndex) {
  europe('Europe', 0),
  asia('Asia', 1),
  middleEast('Middle East', 2),
  americas('Americas', 3),
  africa('Africa', 4),
}

final class const _Civilization(
  final String name,
  final _WorldRegion region,
  final int startYear,
  final int endYear,
);

/// Major world civilizations from 3500 BCE to 2000 CE (modeled after
/// `@tezzutezzu/world-history-timeline`).
const List<_Civilization> _civilizations = [
  _Civilization('Sumer', _WorldRegion.middleEast, -3500, -2000),
  _Civilization('Indus Valley', _WorldRegion.asia, -3300, -1300),
  _Civilization('Ancient Egypt', _WorldRegion.africa, -3100, -1070),
  _Civilization('Minoan & Mycenaean', _WorldRegion.europe, -2700, -1100),
  _Civilization('Maya Civilization', _WorldRegion.americas, -2000, 1500),
  _Civilization('Babylon', _WorldRegion.middleEast, -1894, -539),
  _Civilization('Shang & Zhou China', _WorldRegion.asia, -1600, -256),
  _Civilization('Hittite Empire', _WorldRegion.middleEast, -1600, -1178),
  _Civilization('Olmec', _WorldRegion.americas, -1500, -400),
  _Civilization('Kingdom of Kush', _WorldRegion.africa, -1070, 350),
  _Civilization('Assyrian Empire', _WorldRegion.middleEast, -911, -609),
  _Civilization('Carthage', _WorldRegion.africa, -814, -146),
  _Civilization('Classical Greece', _WorldRegion.europe, -800, -146),
  _Civilization('Achaemenid Persia', _WorldRegion.middleEast, -550, -330),
  _Civilization('Roman Republic & Empire', _WorldRegion.europe, -509, 476),
  _Civilization('Maurya Empire', _WorldRegion.asia, -322, -185),
  _Civilization('Parthian Empire', _WorldRegion.middleEast, -247, 224),
  _Civilization('Han Dynasty', _WorldRegion.asia, -202, 220),
  _Civilization('Teotihuacan', _WorldRegion.americas, -100, 550),
  _Civilization('Aksumite Empire', _WorldRegion.africa, 100, 940),
  _Civilization('Sassanid Empire', _WorldRegion.middleEast, 224, 651),
  _Civilization('Gupta Empire', _WorldRegion.asia, 320, 550),
  _Civilization('Byzantine Empire', _WorldRegion.europe, 330, 1453),
  _Civilization('Tang & Song China', _WorldRegion.asia, 618, 1279),
  _Civilization('Islamic Caliphates', _WorldRegion.middleEast, 661, 1258),
  _Civilization('Ghana & Mali Empires', _WorldRegion.africa, 700, 1600),
  _Civilization('Viking Age', _WorldRegion.europe, 793, 1066),
  _Civilization('Khmer Empire', _WorldRegion.asia, 802, 1431),
  _Civilization('Holy Roman Empire', _WorldRegion.europe, 962, 1806),
  _Civilization('Mongol Empire', _WorldRegion.asia, 1206, 1368),
  _Civilization('Ottoman Empire', _WorldRegion.middleEast, 1299, 1922),
  _Civilization('Ming & Qing China', _WorldRegion.asia, 1368, 1912),
  _Civilization('Aztec Empire', _WorldRegion.americas, 1428, 1521),
  _Civilization('Songhai Empire', _WorldRegion.africa, 1430, 1591),
  _Civilization('Inca Empire', _WorldRegion.americas, 1438, 1533),
  _Civilization('British Empire', _WorldRegion.europe, 1583, 1997),
  _Civilization('Tokugawa Shogunate', _WorldRegion.asia, 1603, 1868),
  _Civilization('United States', _WorldRegion.americas, 1776, 2000),
];

final class const _PlacedBar(final _Civilization civ, final int lane);

String _formatYear(num year) {
  final y = year.round();
  if (y < 0) return '${-y} BCE';
  if (y == 0) return '1 CE';
  return '$y CE';
}

({List<_PlacedBar> bars, int laneCount}) _packLanes(List<_Civilization> civs) {
  final sorted = List<_Civilization>.of(civs)
    ..sort((a, b) => a.startYear.compareTo(b.startYear));
  final laneEnds = <int>[];
  final placed = <_PlacedBar>[];
  const gapYears = 140;

  for (final c in sorted) {
    var assigned = -1;
    for (var i = 0; i < laneEnds.length; i++) {
      if (c.startYear >= laneEnds[i] + gapYears) {
        assigned = i;
        laneEnds[i] = c.endYear;
        break;
      }
    }
    if (assigned < 0) {
      assigned = laneEnds.length;
      laneEnds.add(c.endYear);
    }
    placed.add(_PlacedBar(c, assigned));
  }
  return (bars: placed, laneCount: math.max(1, laneEnds.length));
}

/// Live miniature thumbnail for the World history timeline gallery card.
class const WorldHistoryTimelineThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [WorldHistoryTimelineThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _WorldHistoryThumbnailPainter(
        gridColor: Theme.of(context).colorScheme.outlineVariant,
      ),
    );
  }
}

class _WorldHistoryThumbnailPainter({required final Color gridColor})
    extends CustomPainter {
  static final List<Color> _palette = schemeTableau10.toUiColors();
  static final ({List<_PlacedBar> bars, int laneCount}) _packed = _packLanes(
    _civilizations,
  );

  @override
  void paint(Canvas canvas, Size size) {
    const padX = 6.0;
    const padY = 8.0;
    final w = math.max<double>(1, size.width - padX * 2);
    final h = math.max<double>(1, size.height - padY * 2);

    final x = scaleLinear(domain: [-3500, 2000], range: [padX, padX + w]);
    final laneH = h / _packed.laneCount;
    final barH = math.max<double>(2, laneH * 0.68);

    // Subtle 0 CE divider line.
    final zeroX = x(0);
    canvas.drawLine(
      Offset(zeroX, padY),
      Offset(zeroX, padY + h),
      Paint()
        ..color = gridColor
        ..strokeWidth = 0.8,
    );

    final paint = Paint()..style = PaintingStyle.fill;
    for (final item in _packed.bars) {
      final x0 = x(item.civ.startYear);
      final x1 = x(item.civ.endYear);
      final y0 = padY + item.lane * laneH + (laneH - barH) / 2;
      paint.color = _palette[item.civ.region.colorIndex % _palette.length]
          .withValues(alpha: 0.88);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x0, y0, math.max(2.5, x1 - x0), barH),
          const Radius.circular(1.5),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WorldHistoryThumbnailPainter oldDelegate) =>
      gridColor != oldDelegate.gridColor;
}

/// Interactive World history timeline (`@tezzutezzu/world-history-timeline`).
class const WorldHistoryTimelinePage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [WorldHistoryTimelinePage].
  this;

  @override
  State<WorldHistoryTimelinePage> createState() =>
      _WorldHistoryTimelinePageState();
}

class _WorldHistoryTimelinePageState() extends State<WorldHistoryTimelinePage> {
  _WorldRegion? _selectedRegion;
  final ValueNotifier<_Civilization?> _hoveredCiv =
      ValueNotifier<_Civilization?>(null);
  final ValueNotifier<double?> _hoveredYear = ValueNotifier<double?>(null);
  final AxisPaintCache _axisCache = AxisPaintCache();
  final d3fmt.NumberFormat _durFmt = d3fmt.format(',.0f');
  static final List<Color> _palette = schemeTableau10.toUiColors();

  @override
  void dispose() {
    _hoveredCiv.dispose();
    _hoveredYear.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final filtered = _selectedRegion == null
        ? _civilizations
        : [
            for (final c in _civilizations)
              if (c.region == _selectedRegion) c,
          ];
    final packed = _packLanes(filtered);

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 500,
      controls: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'Region',
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          ChoiceChip(
            label: Text('All (${_civilizations.length})'),
            selected: _selectedRegion == null,
            onSelected: (_) {
              _hoveredCiv.value = null;
              setState(() => _selectedRegion = null);
            },
          ),
          for (final region in _WorldRegion.values)
            ChoiceChip(
              avatar: CircleAvatar(
                radius: 5,
                backgroundColor: _palette[region.colorIndex % _palette.length],
              ),
              label: Text(region.label),
              selected: _selectedRegion == region,
              onSelected: (_) {
                _hoveredCiv.value = null;
                setState(() => _selectedRegion = region);
              },
            ),
        ],
      ),
      readout: ValueListenableBuilder<_Civilization?>(
        valueListenable: _hoveredCiv,
        builder: (context, civ, _) {
          if (civ == null) {
            return Text(
              'Hover or tap any civilization bar to inspect its historical '
              'span (3500 BCE – 2000 CE, ${filtered.length} civilizations).',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            );
          }
          final color = _palette[civ.region.colorIndex % _palette.length];
          final duration = civ.endYear - civ.startYear;
          return Wrap(
            spacing: 12,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    civ.name,
                    style: Theme.of(context).textTheme.labelLarge
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              Text(
                civ.region.label,
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
              Text(
                '${_formatYear(civ.startYear)} – ${_formatYear(civ.endYear)}',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '(${_durFmt(duration)} years)',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          );
        },
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          const marginLeft = 24.0;
          const marginRight = 24.0;
          const marginTop = 34.0;
          const marginBottom = 34.0;

          final plotW = math.max<double>(
            40,
            size.width - marginLeft - marginRight,
          );
          final plotH = math.max<double>(
            40,
            size.height - marginTop - marginBottom,
          );
          final x = scaleLinear(domain: [-3500, 2000], range: [0, plotW]);
          final laneH = plotH / packed.laneCount;

          void hitTest(Offset local) {
            final lx = local.dx - marginLeft;
            final ly = local.dy - marginTop;
            if (lx < 0 || lx > plotW || ly < 0 || ly > plotH) {
              _hoveredCiv.value = null;
              _hoveredYear.value = null;
              return;
            }
            _hoveredYear.value = x.invert(lx);
            final laneIdx = (ly / laneH).floor();
            for (final item in packed.bars) {
              if (item.lane != laneIdx) continue;
              final x0 = x(item.civ.startYear);
              final x1 = math.max(x0 + 8, x(item.civ.endYear));
              if (lx >= x0 - 3 && lx <= x1 + 3) {
                _hoveredCiv.value = item.civ;
                return;
              }
            }
            _hoveredCiv.value = null;
          }

          return MouseRegion(
            onHover: (e) => hitTest(e.localPosition),
            onExit: (_) {
              _hoveredCiv.value = null;
              _hoveredYear.value = null;
            },
            child: GestureDetector(
              onTapDown: (d) => hitTest(d.localPosition),
              child: CustomPaint(
                size: size,
                painter: _WorldHistoryPainter(
                  bars: packed.bars,
                  laneCount: packed.laneCount,
                  hoveredCiv: _hoveredCiv,
                  hoveredYear: _hoveredYear,
                  colorScheme: scheme,
                  axisCache: _axisCache,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_scale_port (scaleLinear), '
          'flutter_d3_axis_port (Axis.top, Axis.bottom, paintAxis), and '
          'flutter_d3_scale_chromatic_port (schemeTableau10).',
    );
  }
}

class _WorldHistoryPainter({
  required final List<_PlacedBar> bars,
  required final int laneCount,
  required final ValueNotifier<_Civilization?> hoveredCiv,
  required final ValueNotifier<double?> hoveredYear,
  required final ColorScheme colorScheme,
  required final AxisPaintCache axisCache,
}) extends CustomPainter {
  this : super(repaint: Listenable.merge([hoveredCiv, hoveredYear]));

  static final List<Color> _palette = schemeTableau10.toUiColors();

  @override
  void paint(Canvas canvas, Size size) {
    const marginLeft = 24.0;
    const marginRight = 24.0;
    const marginTop = 34.0;
    const marginBottom = 34.0;

    final plotW = math.max<double>(40, size.width - marginLeft - marginRight);
    final plotH = math.max<double>(40, size.height - marginTop - marginBottom);

    final x = scaleLinear(domain: [-3500, 2000], range: [0, plotW]);
    final domainColor = colorScheme.onSurface.withValues(alpha: 0.6);
    final gridColor = colorScheme.outlineVariant.withValues(alpha: 0.55);
    final labelStyle = TextStyle(
      color: colorScheme.onSurface.withValues(alpha: 0.8),
      fontSize: 10.5,
      fontFamily: 'sans-serif',
    );

    final topAxis = Axis.top(x.toAxisScale())
      ..ticksCount(10)
      ..tickSizeOuter = 0
      ..tickFormat = _formatYear;

    final bottomAxis = Axis.bottom(x.toAxisScale())
      ..ticksCount(10)
      ..tickSizeOuter = 0
      ..tickFormat = _formatYear;

    paintAxis(
      canvas,
      topAxis.layout(),
      origin: const Offset(marginLeft, marginTop),
      cache: axisCache,
      style: AxisStyle(
        domainColor: domainColor,
        labelStyle: labelStyle,
        gridColor: gridColor,
        gridLength: plotH,
      ),
    );

    paintAxis(
      canvas,
      bottomAxis.layout(),
      origin: Offset(marginLeft, marginTop + plotH),
      cache: axisCache,
      style: AxisStyle(domainColor: domainColor, labelStyle: labelStyle),
    );

    // Emphasize the BCE / CE boundary at year 0.
    final zeroX = marginLeft + x(0);
    canvas.drawLine(
      Offset(zeroX, marginTop),
      Offset(zeroX, marginTop + plotH),
      Paint()
        ..color = colorScheme.onSurface.withValues(alpha: 0.28)
        ..strokeWidth = 1.2,
    );

    // Alternating subtle lane bands.
    final laneH = plotH / laneCount;
    final stripePaint = Paint()
      ..color = colorScheme.surfaceContainerHighest.withValues(alpha: 0.25);
    for (var i = 0; i < laneCount; i += 2) {
      canvas.drawRect(
        Rect.fromLTWH(marginLeft, marginTop + i * laneH, plotW, laneH),
        stripePaint,
      );
    }

    // Draw civilization Gantt bars.
    final active = hoveredCiv.value;
    final barH = math.min<double>(22, math.max<double>(10, laneH * 0.72));
    final fillPaint = Paint()..style = PaintingStyle.fill;
    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..color = colorScheme.onSurface;

    for (final item in bars) {
      final x0 = marginLeft + x(item.civ.startYear);
      final x1 = marginLeft + x(item.civ.endYear);
      final barW = math.max<double>(6, x1 - x0);
      final y0 = marginTop + item.lane * laneH + (laneH - barH) / 2;
      final base = _palette[item.civ.region.colorIndex % _palette.length];
      final isHovered = active == item.civ;

      fillPaint.color = isHovered
          ? base
          : base.withValues(alpha: active == null ? 0.82 : 0.36);

      final rect = Rect.fromLTWH(x0, y0, barW, barH);
      final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(4));
      canvas.drawRRect(rrect, fillPaint);
      if (isHovered) {
        canvas.drawRRect(rrect, borderPaint);
      }

      if (barH >= 12) {
        final inside = barW >= 62;
        final textColor = inside
            ? Colors.white
            : colorScheme.onSurface.withValues(
                alpha: active == null || isHovered ? 0.88 : 0.45,
              );
        final tp = TextPainter(
          text: TextSpan(
            text: item.civ.name,
            style: TextStyle(
              color: textColor,
              fontSize: 10,
              fontWeight: isHovered ? FontWeight.w700 : FontWeight.w600,
            ),
          ),
          textDirection: TextDirection.ltr,
          maxLines: 1,
          ellipsis: '…',
        )..layout(maxWidth: inside ? barW - 8 : 110);

        final textY = y0 + (barH - tp.height) / 2;
        if (inside) {
          tp.paint(canvas, Offset(x0 + 5, textY));
        } else if (x1 + 5 + tp.width < marginLeft + plotW) {
          tp.paint(canvas, Offset(x1 + 5, textY));
        } else if (x0 - 5 - tp.width > marginLeft) {
          tp.paint(canvas, Offset(x0 - 5 - tp.width, textY));
        }
      }
    }

    // Hover crosshair guide line.
    if (hoveredYear.value case final yr?) {
      final hx = marginLeft + x(yr);
      canvas.drawLine(
        Offset(hx, marginTop),
        Offset(hx, marginTop + plotH),
        Paint()
          ..color = colorScheme.primary.withValues(alpha: 0.45)
          ..strokeWidth = 1,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WorldHistoryPainter oldDelegate) =>
      bars != oldDelegate.bars ||
      laneCount != oldDelegate.laneCount ||
      colorScheme != oldDelegate.colorScheme;
}
