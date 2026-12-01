// Original code, not ported from D3: Cancer survival rates (@d3/cancer-survival-rates/2).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:flutter_d3_shape_port/flutter_d3_shape_port.dart';
import 'package:material_ui/material_ui.dart';

final class const _CancerSite({
  required final String name,
  required final double y5,
  required final double y10,
  required final double y15,
  required final double y20,
}) {
  List<double> get rates => [y5, y10, y15, y20];
  double get drop => y20 - y5;
}

const List<String> _survivalCols = ['5 year', '10 year', '15 year', '20 year'];

// Classic 5-, 10-, 15-, and 20-year relative survival rates (%) modeled after
// Edward Tufte & Observable @d3/cancer-survival-rates/2.
const List<_CancerSite> _cancerData = [
  _CancerSite(name: 'Prostate', y5: 98.8, y10: 95.2, y15: 87.1, y20: 81.4),
  _CancerSite(name: 'Thyroid', y5: 96, y10: 95.8, y15: 94, y20: 95.4),
  _CancerSite(name: 'Testis', y5: 94.7, y10: 94, y15: 91.1, y20: 88.2),
  _CancerSite(name: 'Melanomas', y5: 89, y10: 87.4, y15: 83.9, y20: 83.8),
  _CancerSite(name: 'Breast', y5: 86.4, y10: 78.3, y15: 71.3, y20: 65),
  _CancerSite(name: "Hodgkin's", y5: 85.1, y10: 79.8, y15: 73.8, y20: 67.1),
  _CancerSite(name: 'Corpus uteri', y5: 84.3, y10: 83.2, y15: 80.8, y20: 79.2),
  _CancerSite(
    name: 'Urinary bladder',
    y5: 82.1,
    y10: 76.2,
    y15: 70.3,
    y20: 67.9,
  ),
  _CancerSite(name: 'Cervix uteri', y5: 70.5, y10: 64.1, y15: 62.8, y20: 60),
  _CancerSite(name: 'Larynx', y5: 68.8, y10: 56.7, y15: 45.8, y20: 37.8),
  _CancerSite(name: 'Rectum', y5: 62.6, y10: 55.2, y15: 51.8, y20: 49.2),
  _CancerSite(name: 'Kidney', y5: 61.8, y10: 54.4, y15: 49.8, y20: 46.5),
  _CancerSite(name: 'Colon', y5: 61.7, y10: 55.4, y15: 53.9, y20: 52.3),
  _CancerSite(name: 'Oral cavity', y5: 56.7, y10: 44.2, y15: 37.5, y20: 33),
  _CancerSite(name: 'Ovary', y5: 55, y10: 49.3, y15: 49.9, y20: 49.6),
  _CancerSite(name: 'Leukemia', y5: 42.5, y10: 32.4, y15: 29.7, y20: 26.2),
  _CancerSite(name: 'Brain', y5: 32, y10: 29.2, y15: 27.6, y20: 26.1),
  _CancerSite(name: 'Stomach', y5: 23.8, y10: 19.4, y15: 19, y20: 14.9),
  _CancerSite(name: 'Lung', y5: 15, y10: 10.6, y15: 8.1, y20: 6.5),
  _CancerSite(name: 'Esophagus', y5: 14.2, y10: 7.9, y15: 7.7, y20: 5.4),
  _CancerSite(name: 'Pancreas', y5: 4, y10: 3, y15: 2.7, y20: 2.7),
];

enum _SurvivalTier(final String label) {
  all('All sites'),
  high('High (>60%)'),
  mid('Mid (25–60%)'),
  low('Low (<25%)'),
}

List<double> _dodgeLabels(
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

  for (var iter = 0; iter < 50; iter++) {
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
  return (p - Offset(a.dx + t * abx, a.dy + t * aby)).distance;
}

/// Live miniature thumbnail for the Cancer survival rates gallery card.
class const CancerSurvivalRatesThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [CancerSurvivalRatesThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _CancerThumbnailPainter(
        lineColor: scheme.onSurface.withValues(alpha: 0.4),
        accentColor: const Color(0xFF4682B4),
        guideColor: scheme.outlineVariant.withValues(alpha: 0.5),
      ),
    );
  }
}

class _CancerThumbnailPainter({
  required final Color lineColor,
  required final Color accentColor,
  required final Color guideColor,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const padX = 14.0;
    const padY = 10.0;
    final x = scalePoint<String>(
      domain: _survivalCols,
      range: [padX, math.max<double>(padX + 10, size.width - padX)],
    );
    final y = scaleLinear(
      domain: [0, 100],
      range: [math.max<double>(padY + 10, size.height - padY), padY],
    );

    final guidePaint = Paint()
      ..color = guideColor
      ..strokeWidth = 0.8;
    for (final col in _survivalCols) {
      final cx = x(col)!;
      canvas.drawLine(
        Offset(cx, padY),
        Offset(cx, size.height - padY),
        guidePaint,
      );
    }

    final lineGen = line<(String, double)>()
      ..x = ((d, _, _) => x(d.$1)!)
      ..y = ((d, _, _) => y(d.$2));

    for (var i = 0; i < _cancerData.length; i += 2) {
      final s = _cancerData[i];
      final pts = [
        (_survivalCols[0], s.y5),
        (_survivalCols[1], s.y10),
        (_survivalCols[2], s.y15),
        (_survivalCols[3], s.y20),
      ];
      final highlight = s.name == 'Breast';
      canvas.drawPath(
        lineGen.toUiPath(pts),
        Paint()
          ..color = highlight ? accentColor : lineColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = highlight ? 2.0 : 1.0,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CancerThumbnailPainter oldDelegate) =>
      lineColor != oldDelegate.lineColor ||
      accentColor != oldDelegate.accentColor ||
      guideColor != oldDelegate.guideColor;
}

/// Interactive multi-step slope chart (`@d3/cancer-survival-rates/2`).
class const CancerSurvivalRatesPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [CancerSurvivalRatesPage].
  this;

  @override
  State<CancerSurvivalRatesPage> createState() =>
      _CancerSurvivalRatesPageState();
}

class _CancerSurvivalRatesPageState() extends State<CancerSurvivalRatesPage> {
  _SurvivalTier _tier = _SurvivalTier.all;
  bool _showVertices = true;
  final ValueNotifier<String?> _hoveredSite = ValueNotifier<String?>(null);
  final d3fmt.NumberFormat _pctFmt = d3fmt.format('.1f');
  final d3fmt.NumberFormat _dropFmt = d3fmt.format('+.1f');

  List<_CancerSite> get _visible => switch (_tier) {
    _SurvivalTier.all => _cancerData,
    _SurvivalTier.high => [
      for (final d in _cancerData)
        if (d.y5 > 60) d,
    ],
    _SurvivalTier.mid => [
      for (final d in _cancerData)
        if (d.y5 >= 25 && d.y5 <= 60) d,
    ],
    _SurvivalTier.low => [
      for (final d in _cancerData)
        if (d.y5 < 25) d,
    ],
  };

  @override
  void dispose() {
    _hoveredSite.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final visible = _visible;

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 560,
      controls: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            '5-year tier',
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          for (final t in _SurvivalTier.values)
            ChoiceChip(
              label: Text(t.label),
              selected: _tier == t,
              onSelected: (_) => setState(() {
                _tier = t;
                _hoveredSite.value = null;
              }),
            ),
          const SizedBox(width: 8),
          FilterChip(
            label: const Text('Show vertices'),
            selected: _showVertices,
            onSelected: (v) => setState(() => _showVertices = v),
          ),
        ],
      ),
      readout: ValueListenableBuilder<String?>(
        valueListenable: _hoveredSite,
        builder: (context, name, _) {
          if (name == null) {
            return Text(
              'Relative 5-, 10-, 15-, and 20-year cancer survival rates (%). '
              'Hover any trajectory or site label to inspect checkpoints.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            );
          }
          final site = visible.firstWhere(
            (d) => d.name == name,
            orElse: () => _cancerData.first,
          );
          return Wrap(
            spacing: 12,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                site.name,
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              for (final (lbl, val) in [
                ('5y', site.y5),
                ('10y', site.y10),
                ('15y', site.y15),
                ('20y', site.y20),
              ])
                Text(
                  '$lbl ${_pctFmt(val)}%',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    fontFamily: 'monospace',
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              Text(
                '5→20y: ${_dropFmt(site.drop)} pp',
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
            final layout = _computeCancerLayout(size, visible);
            String? best;
            var bestDist = 22.0;
            for (var i = 0; i < visible.length; i++) {
              final d = visible[i];
              final rates = d.rates;
              var dist = double.infinity;
              for (var k = 0; k < 3; k++) {
                final a = Offset(layout.colX[k], layout.yScale(rates[k]));
                final b = Offset(
                  layout.colX[k + 1],
                  layout.yScale(rates[k + 1]),
                );
                final seg = _distToSegment(local, a, b);
                if (seg < dist) dist = seg;
              }
              if (local.dx < layout.colX.first &&
                  (local.dy - layout.leftY[i]).abs() < 10) {
                dist = math.min<double>(
                  dist,
                  (local.dy - layout.leftY[i]).abs(),
                );
              }
              if (local.dx > layout.colX.last &&
                  (local.dy - layout.rightY[i]).abs() < 10) {
                dist = math.min<double>(
                  dist,
                  (local.dy - layout.rightY[i]).abs(),
                );
              }
              if (dist < bestDist) {
                bestDist = dist;
                best = d.name;
              }
            }
            _hoveredSite.value = best;
          }

          return MouseRegion(
            onHover: (e) => updateHover(e.localPosition),
            onExit: (_) => _hoveredSite.value = null,
            child: GestureDetector(
              onPanUpdate: (d) => updateHover(d.localPosition),
              onTapDown: (d) => updateHover(d.localPosition),
              child: CustomPaint(
                size: size,
                painter: _CancerSurvivalPainter(
                  data: visible,
                  showVertices: _showVertices,
                  hoveredSite: _hoveredSite,
                  colorScheme: scheme,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Multi-step slopegraph ("Slope chart II") using scalePoint across '
          'four survival horizons, d3-shape line, and relaxed collision '
          'avoidance on both direct end label columns.',
    );
  }
}

final class const _CancerLayout({
  required final List<double> colX,
  required final double topY,
  required final double bottomY,
  required final ScaleLinear<double> yScale,
  required final List<double> leftY,
  required final List<double> rightY,
});

_CancerLayout _computeCancerLayout(Size size, List<_CancerSite> data) {
  final sidePad = math.max<double>(130, size.width * 0.19);
  final x = scalePoint<String>(
    domain: _survivalCols,
    range: [sidePad, math.max<double>(sidePad + 120, size.width - sidePad)],
  );
  const topY = 46.0;
  final bottomY = math.max<double>(topY + 120, size.height - 24.0);
  final y = scaleLinear(domain: [0, 100], range: [bottomY, topY]);

  final rawLeft = [for (final d in data) y(d.y5)];
  final rawRight = [for (final d in data) y(d.y20)];
  final sep = math.min<double>(17, (bottomY - topY) / math.max(1, data.length));
  final leftY = _dodgeLabels(
    rawLeft,
    separation: sep,
    minY: topY,
    maxY: bottomY,
  );
  final rightY = _dodgeLabels(
    rawRight,
    separation: sep,
    minY: topY,
    maxY: bottomY,
  );

  return _CancerLayout(
    colX: [for (final col in _survivalCols) x(col)!],
    topY: topY,
    bottomY: bottomY,
    yScale: y,
    leftY: leftY,
    rightY: rightY,
  );
}

class _CancerSurvivalPainter({
  required final List<_CancerSite> data,
  required final bool showVertices,
  required final ValueNotifier<String?> hoveredSite,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  this : super(repaint: hoveredSite);

  static final d3fmt.NumberFormat _pctFmt = d3fmt.format('.1f');

  Color _tierColor(_CancerSite d) {
    if (d.y5 > 60) return const Color(0xFF2563EB);
    if (d.y5 >= 25) return const Color(0xFF0D9488);
    return const Color(0xFFD97706);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final layout = _computeCancerLayout(size, data);
    final hovered = hoveredSite.value;

    // Column guides and headers.
    final guidePaint = Paint()
      ..color = colorScheme.outlineVariant.withValues(alpha: 0.55)
      ..strokeWidth = 1;
    final headerStyle = TextStyle(
      color: colorScheme.onSurface,
      fontSize: 12.5,
      fontWeight: FontWeight.w700,
      fontFamily: 'sans-serif',
    );
    for (var k = 0; k < _survivalCols.length; k++) {
      final cx = layout.colX[k];
      canvas.drawLine(
        Offset(cx, layout.topY - 6),
        Offset(cx, layout.bottomY + 6),
        guidePaint,
      );
      final tp = TextPainter(
        text: TextSpan(text: _survivalCols[k], style: headerStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(cx - tp.width / 2, 14));
    }

    final lineGen = line<(int, double)>()
      ..x = ((d, _, _) => layout.colX[d.$1])
      ..y = ((d, _, _) => layout.yScale(d.$2));

    for (final pass in [false, true]) {
      for (var i = 0; i < data.length; i++) {
        final d = data[i];
        final isHovered = hovered == d.name;
        if (isHovered != pass) continue;

        final dimmed = hovered != null && !isHovered;
        final strokeColor = isHovered
            ? colorScheme.primary
            : (dimmed
                  ? colorScheme.outlineVariant
                  : _tierColor(d).withValues(alpha: 0.78));

        final rates = d.rates;
        final pts = [for (var k = 0; k < 4; k++) (k, rates[k])];

        canvas.drawPath(
          lineGen.toUiPath(pts),
          Paint()
            ..color = strokeColor
            ..style = PaintingStyle.stroke
            ..strokeWidth = isHovered ? 2.8 : (dimmed ? 0.95 : 1.45)
            ..strokeJoin = StrokeJoin.round,
        );

        if (showVertices || isHovered) {
          final r = isHovered ? 4.0 : 2.1;
          final dotPaint = Paint()..color = strokeColor;
          for (var k = 0; k < 4; k++) {
            canvas.drawCircle(
              Offset(layout.colX[k], layout.yScale(rates[k])),
              r,
              dotPaint,
            );
          }
        }

        // Inline checkpoint badges for the hovered site.
        if (isHovered) {
          for (var k = 0; k < 4; k++) {
            final vx = layout.colX[k];
            final vy = layout.yScale(rates[k]);
            final badge = TextPainter(
              text: TextSpan(
                text: '${_pctFmt(rates[k])}%',
                style: TextStyle(
                  color: colorScheme.primary,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'monospace',
                ),
              ),
              textDirection: TextDirection.ltr,
            )..layout();
            final bx = vx - badge.width / 2;
            final by = vy - badge.height - 7;
            canvas.drawRRect(
              RRect.fromRectAndRadius(
                Rect.fromLTWH(
                  bx - 4,
                  by - 2,
                  badge.width + 8,
                  badge.height + 4,
                ),
                const Radius.circular(4),
              ),
              Paint()
                ..color = colorScheme.surfaceContainerLowest.withValues(
                  alpha: 0.92,
                ),
            );
            badge.paint(canvas, Offset(bx, by));
          }
        }

        final labelStyle = TextStyle(
          color: isHovered
              ? colorScheme.primary
              : colorScheme.onSurface.withValues(alpha: dimmed ? 0.32 : 0.85),
          fontSize: isHovered ? 11.5 : 10.5,
          fontWeight: isHovered ? FontWeight.w700 : FontWeight.w500,
          fontFamily: 'sans-serif',
        );

        // Left end label (5-year).
        final leftTp = TextPainter(
          text: TextSpan(
            text: '${d.name}  ${_pctFmt(d.y5)}%',
            style: labelStyle,
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        leftTp.paint(
          canvas,
          Offset(
            layout.colX.first - leftTp.width - 8,
            layout.leftY[i] - leftTp.height / 2,
          ),
        );

        // Right end label (20-year).
        final rightTp = TextPainter(
          text: TextSpan(
            text: '${_pctFmt(d.y20)}%  ${d.name}',
            style: labelStyle,
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        rightTp.paint(
          canvas,
          Offset(layout.colX.last + 8, layout.rightY[i] - rightTp.height / 2),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _CancerSurvivalPainter oldDelegate) =>
      data != oldDelegate.data ||
      showVertices != oldDelegate.showVertices ||
      colorScheme != oldDelegate.colorScheme;
}
