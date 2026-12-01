// Original code, not ported from D3: Slope chart (@d3/slope-chart/3).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_array_port/flutter_d3_array_port.dart' as d3arr;
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:material_ui/material_ui.dart';

final class const _CountryReceipts({
  required final String country,
  required final double y1970,
  required final double y1979,
}) {
  double get delta => y1979 - y1970;
}

const List<_CountryReceipts> _receiptsData = [
  _CountryReceipts(country: 'Sweden', y1970: 46.9, y1979: 57.4),
  _CountryReceipts(country: 'Netherlands', y1970: 44, y1979: 55.8),
  _CountryReceipts(country: 'Norway', y1970: 43.5, y1979: 52.2),
  _CountryReceipts(country: 'Britain', y1970: 40.7, y1979: 39),
  _CountryReceipts(country: 'France', y1970: 39, y1979: 43.4),
  _CountryReceipts(country: 'Germany', y1970: 37.5, y1979: 42.9),
  _CountryReceipts(country: 'Belgium', y1970: 35.2, y1979: 43.2),
  _CountryReceipts(country: 'Canada', y1970: 35.2, y1979: 35.8),
  _CountryReceipts(country: 'Finland', y1970: 34.9, y1979: 38.2),
  _CountryReceipts(country: 'Italy', y1970: 30.4, y1979: 35.7),
  _CountryReceipts(country: 'United States', y1970: 30.3, y1979: 32.5),
  _CountryReceipts(country: 'Greece', y1970: 26.8, y1979: 30.6),
  _CountryReceipts(country: 'Switzerland', y1970: 26.5, y1979: 33.2),
  _CountryReceipts(country: 'Spain', y1970: 22.5, y1979: 27.1),
  _CountryReceipts(country: 'Japan', y1970: 20.7, y1979: 26.6),
];

enum _SlopeFilter(final String label) {
  all('All countries'),
  topRisers('Biggest risers (+6 pp)'),
  topShare('Above 35% in 1979'),
}

/// Collision-avoidance relaxation modeled after Observable's `dodge`.
List<double> _dodge(
  List<double> rawPositions, {
  required double separation,
  required double minY,
  required double maxY,
}) {
  final n = rawPositions.length;
  if (n == 0) return const <double>[];
  final order = List<int>.generate(n, (i) => i)
    ..sort((a, b) => rawPositions[a].compareTo(rawPositions[b]));
  final y = [for (final i in order) rawPositions[i]];

  for (var iter = 0; iter < 40; iter++) {
    var moved = false;
    for (var i = 1; i < n; i++) {
      final overlap = (y[i - 1] + separation) - y[i];
      if (overlap > 0.01) {
        y[i - 1] -= overlap * 0.5;
        y[i] += overlap * 0.5;
        moved = true;
      }
    }
    if (y.first < minY) {
      final shift = minY - y.first;
      y[0] += shift;
      for (var i = 1; i < n; i++) {
        if (y[i] < y[i - 1] + separation) y[i] = y[i - 1] + separation;
      }
    }
    if (y.last > maxY) {
      final shift = y.last - maxY;
      y[n - 1] -= shift;
      for (var i = n - 2; i >= 0; i--) {
        if (y[i] > y[i + 1] - separation) y[i] = y[i + 1] - separation;
      }
    }
    if (!moved) break;
  }

  final out = List<double>.filled(n, 0);
  for (var i = 0; i < n; i++) {
    out[order[i]] = y[i];
  }
  return out;
}

double _distToSegment(Offset p, Offset a, Offset b) {
  final abx = b.dx - a.dx;
  final aby = b.dy - a.dy;
  final len2 = abx * abx + aby * aby;
  if (len2 == 0) return (p - a).distance;
  final t = (((p.dx - a.dx) * abx + (p.dy - a.dy) * aby) / len2).clamp(
    0.0,
    1.0,
  );
  final proj = Offset(a.dx + t * abx, a.dy + t * aby);
  return (p - proj).distance;
}

/// Live miniature thumbnail for the Slope chart gallery card.
class const SlopeChartThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [SlopeChartThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _SlopeThumbnailPainter(
        lineColor: scheme.onSurface.withValues(alpha: 0.45),
        accentColor: const Color(0xFF4682B4),
        declineColor: const Color(0xFFDC2626),
      ),
    );
  }
}

class _SlopeThumbnailPainter({
  required final Color lineColor,
  required final Color accentColor,
  required final Color declineColor,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const padX = 24.0;
    const padY = 12.0;
    final x = scalePoint<int>(
      domain: [1970, 1979],
      range: [padX, math.max<double>(padX + 10, size.width - padX)],
    );
    final y = scaleLinear(
      domain: [19, 60],
      range: [math.max<double>(padY + 10, size.height - padY), padY],
    );

    final x0 = x(1970)!;
    final x1 = x(1979)!;

    for (var i = 0; i < _receiptsData.length; i++) {
      final d = _receiptsData[i];
      final y0 = y(d.y1970);
      final y1 = y(d.y1979);
      final isDecline = d.delta < 0;
      final isTop = i == 0;
      final color = isDecline
          ? declineColor
          : (isTop ? accentColor : lineColor);
      canvas
        ..drawLine(
          Offset(x0, y0),
          Offset(x1, y1),
          Paint()
            ..color = color
            ..strokeWidth = isDecline || isTop ? 1.8 : 1.0,
        )
        ..drawCircle(Offset(x0, y0), 1.8, Paint()..color = color)
        ..drawCircle(Offset(x1, y1), 1.8, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(covariant _SlopeThumbnailPainter oldDelegate) =>
      lineColor != oldDelegate.lineColor ||
      accentColor != oldDelegate.accentColor ||
      declineColor != oldDelegate.declineColor;
}

/// Interactive two-year OECD slope chart (`@d3/slope-chart/3`).
class const SlopeChartPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [SlopeChartPage].
  this;

  @override
  State<SlopeChartPage> createState() => _SlopeChartPageState();
}

class _SlopeChartPageState() extends State<SlopeChartPage> {
  _SlopeFilter _filter = _SlopeFilter.all;
  bool _colorByChange = true;
  final ValueNotifier<String?> _hoveredCountry = ValueNotifier<String?>(null);
  final d3fmt.NumberFormat _valFmt = d3fmt.format('.1f');
  final d3fmt.NumberFormat _deltaFmt = d3fmt.format('+.1f');

  List<_CountryReceipts> get _visible => switch (_filter) {
    _SlopeFilter.all => _receiptsData,
    _SlopeFilter.topRisers => [
      for (final d in _receiptsData)
        if (d.delta >= 6.0) d,
    ],
    _SlopeFilter.topShare => [
      for (final d in _receiptsData)
        if (d.y1979 >= 35.0) d,
    ],
  };

  @override
  void dispose() {
    _hoveredCountry.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final visible = _visible;

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 520,
      controls: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'Filter',
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          for (final f in _SlopeFilter.values)
            ChoiceChip(
              label: Text(f.label),
              selected: _filter == f,
              onSelected: (_) => setState(() {
                _filter = f;
                _hoveredCountry.value = null;
              }),
            ),
          const SizedBox(width: 8),
          FilterChip(
            label: const Text('Color by change'),
            selected: _colorByChange,
            onSelected: (v) => setState(() => _colorByChange = v),
          ),
        ],
      ),
      readout: ValueListenableBuilder<String?>(
        valueListenable: _hoveredCountry,
        builder: (context, country, _) {
          if (country == null) {
            return Text(
              'Current government receipts as % of GDP (1970 → 1979). '
              'Hover any slope or country label to focus.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            );
          }
          final item = visible.firstWhere(
            (d) => d.country == country,
            orElse: () => _receiptsData.first,
          );
          final deltaColor = item.delta < 0
              ? const Color(0xFFDC2626)
              : const Color(0xFF16A34A);
          return Wrap(
            spacing: 14,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                item.country,
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              Text(
                '1970: ${_valFmt(item.y1970)}%',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.onSurfaceVariant,
                ),
              ),
              Text(
                '1979: ${_valFmt(item.y1979)}%',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.onSurfaceVariant,
                ),
              ),
              Text(
                '${_deltaFmt(item.delta)} pp',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  color: deltaColor,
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
            final layout = _computeSlopeLayout(size, visible);
            String? best;
            var bestDist = 26.0;
            for (var i = 0; i < visible.length; i++) {
              final d = visible[i];
              final p0 = Offset(layout.x0, layout.rawLeft[i]);
              final p1 = Offset(layout.x1, layout.rawRight[i]);
              var dist = _distToSegment(local, p0, p1);
              // Also allow hovering directly over left or right labels.
              if (local.dx < layout.x0 &&
                  (local.dy - layout.leftY[i]).abs() < 11) {
                dist = math.min<double>(
                  dist,
                  (local.dy - layout.leftY[i]).abs(),
                );
              }
              if (local.dx > layout.x1 &&
                  (local.dy - layout.rightY[i]).abs() < 11) {
                dist = math.min<double>(
                  dist,
                  (local.dy - layout.rightY[i]).abs(),
                );
              }
              if (dist < bestDist) {
                bestDist = dist;
                best = d.country;
              }
            }
            _hoveredCountry.value = best;
          }

          return MouseRegion(
            onHover: (e) => updateHover(e.localPosition),
            onExit: (_) => _hoveredCountry.value = null,
            child: GestureDetector(
              onPanUpdate: (d) => updateHover(d.localPosition),
              onTapDown: (d) => updateHover(d.localPosition),
              child: CustomPaint(
                size: size,
                painter: _SlopeChartPainter(
                  data: visible,
                  colorByChange: _colorByChange,
                  hoveredCountry: _hoveredCountry,
                  colorScheme: scheme,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Modeled after Edward Tufte & Observable @d3/slope-chart/3. Uses '
          'scalePoint for the two year columns, scaleLinear for GDP %, and '
          'iterative label dodging to eliminate left/right text collisions.',
    );
  }
}

final class const _SlopeLayout({
  required final double x0,
  required final double x1,
  required final double topY,
  required final double bottomY,
  required final List<double> rawLeft,
  required final List<double> rawRight,
  required final List<double> leftY,
  required final List<double> rightY,
});

_SlopeLayout _computeSlopeLayout(Size size, List<_CountryReceipts> data) {
  final sidePad = math.max<double>(135, size.width * 0.28);
  final x = scalePoint<int>(
    domain: [1970, 1979],
    range: [sidePad, math.max<double>(sidePad + 60, size.width - sidePad)],
  );
  const topY = 48.0;
  final bottomY = math.max<double>(topY + 80, size.height - 28.0);

  final allVals = [
    for (final d in data) ...[d.y1970, d.y1979],
  ];
  final ext = d3arr.extent<double>(allVals) ?? (20.0, 60.0);
  final y = scaleLinear(
    domain: [ext.$1 - 2, ext.$2 + 2],
    range: [bottomY, topY],
  );

  final rawLeft = [for (final d in data) y(d.y1970)];
  final rawRight = [for (final d in data) y(d.y1979)];
  final sep = math.min<double>(18, (bottomY - topY) / math.max(1, data.length));
  final leftY = _dodge(rawLeft, separation: sep, minY: topY, maxY: bottomY);
  final rightY = _dodge(rawRight, separation: sep, minY: topY, maxY: bottomY);

  return _SlopeLayout(
    x0: x(1970)!,
    x1: x(1979)!,
    topY: topY,
    bottomY: bottomY,
    rawLeft: rawLeft,
    rawRight: rawRight,
    leftY: leftY,
    rightY: rightY,
  );
}

class _SlopeChartPainter({
  required final List<_CountryReceipts> data,
  required final bool colorByChange,
  required final ValueNotifier<String?> hoveredCountry,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  this : super(repaint: hoveredCountry);

  static final d3fmt.NumberFormat _valFmt = d3fmt.format('.1f');

  Color _seriesColor(_CountryReceipts d) {
    if (!colorByChange) {
      return colorScheme.onSurface.withValues(alpha: 0.72);
    }
    if (d.delta < 0) return const Color(0xFFDC2626);
    if (d.delta >= 8.0) return const Color(0xFF2563EB);
    return const Color(0xFF0D9488);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final layout = _computeSlopeLayout(size, data);
    final hovered = hoveredCountry.value;

    // Column headers & subtle vertical guide rules.
    final guidePaint = Paint()
      ..color = colorScheme.outlineVariant.withValues(alpha: 0.55)
      ..strokeWidth = 1;
    canvas
      ..drawLine(
        Offset(layout.x0, layout.topY - 8),
        Offset(layout.x0, layout.bottomY + 8),
        guidePaint,
      )
      ..drawLine(
        Offset(layout.x1, layout.topY - 8),
        Offset(layout.x1, layout.bottomY + 8),
        guidePaint,
      );

    final headerStyle = TextStyle(
      color: colorScheme.onSurface,
      fontSize: 13,
      fontWeight: FontWeight.w700,
      fontFamily: 'sans-serif',
    );
    for (final (year, xPos) in [('1970', layout.x0), ('1979', layout.x1)]) {
      final tp = TextPainter(
        text: TextSpan(text: year, style: headerStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(xPos - tp.width / 2, 14));
    }

    // Draw non-hovered slopes first, hovered slope on top.
    for (final pass in [false, true]) {
      for (var i = 0; i < data.length; i++) {
        final d = data[i];
        final isHovered = hovered == d.country;
        if (isHovered != pass) continue;

        final dimmed = hovered != null && !isHovered;
        final baseColor = _seriesColor(d);
        final strokeColor = isHovered
            ? colorScheme.primary
            : (dimmed ? colorScheme.outlineVariant : baseColor);

        final p0 = Offset(layout.x0, layout.rawLeft[i]);
        final p1 = Offset(layout.x1, layout.rawRight[i]);

        canvas
          ..drawLine(
            p0,
            p1,
            Paint()
              ..color = strokeColor
              ..strokeWidth = isHovered ? 2.8 : (dimmed ? 1.0 : 1.6),
          )
          ..drawCircle(p0, isHovered ? 4.2 : 2.6, Paint()..color = strokeColor)
          ..drawCircle(p1, isHovered ? 4.2 : 2.6, Paint()..color = strokeColor);

        final textStyle = TextStyle(
          color: isHovered
              ? colorScheme.primary
              : colorScheme.onSurface.withValues(alpha: dimmed ? 0.35 : 0.85),
          fontSize: isHovered ? 12 : 11,
          fontWeight: isHovered ? FontWeight.w700 : FontWeight.w500,
          fontFamily: 'sans-serif',
        );

        // Left label (right-aligned): "Sweden  46.9"
        final leftTp = TextPainter(
          text: TextSpan(
            text: '${d.country}  ${_valFmt(d.y1970)}',
            style: textStyle,
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        final ly = layout.leftY[i];
        leftTp.paint(
          canvas,
          Offset(layout.x0 - leftTp.width - 10, ly - leftTp.height / 2),
        );

        // Right label (left-aligned): "57.4  Sweden"
        final rightTp = TextPainter(
          text: TextSpan(
            text: '${_valFmt(d.y1979)}  ${d.country}',
            style: textStyle,
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        final ry = layout.rightY[i];
        rightTp.paint(canvas, Offset(layout.x1 + 10, ry - rightTp.height / 2));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SlopeChartPainter oldDelegate) =>
      data != oldDelegate.data ||
      colorByChange != oldDelegate.colorByChange ||
      colorScheme != oldDelegate.colorScheme;
}
