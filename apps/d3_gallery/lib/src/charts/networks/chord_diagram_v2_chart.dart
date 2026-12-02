// Original code, not ported from D3: Chord diagram with ticks (@d3/chord-diagram/2).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_chord_port/flutter_d3_chord_port.dart' as d3c;
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:flutter_d3_shape_port/flutter_d3_shape_port.dart' as d3s;
import 'package:material_ui/material_ui.dart';

const List<String> _regions = [
  'East Asia',
  'Europe',
  'N. America',
  'South Asia',
  'LatAm',
  'Middle East',
  'Africa',
];

/// Regional merchandise trade flows (billions of USD).
const List<List<double>> _tradeMatrix = [
  [1420, 680, 740, 290, 210, 260, 140],
  [540, 1680, 520, 165, 145, 220, 195],
  [410, 480, 1180, 110, 390, 115, 75],
  [215, 145, 130, 240, 60, 155, 85],
  [185, 130, 355, 55, 260, 45, 40],
  [295, 190, 110, 175, 40, 180, 90],
  [135, 180, 68, 78, 35, 72, 130],
];

final d3fmt.NumberFormat _tickFormat = d3fmt.format('~s');

d3c.Chords _buildTradeChords(double padAngle) {
  final layout = d3c.chord(
    padAngle: padAngle,
    sortSubgroups: (a, b) => b.compareTo(a),
    sortChords: (a, b) => b.compareTo(a),
  );
  return layout(_tradeMatrix);
}

List<(double, double)> _groupTicks(d3c.ChordGroup group, double step) {
  final span = group.endAngle - group.startAngle;
  if (group.value <= 0 || span <= 0) return const [];
  final k = span / group.value;
  final ticks = <(double, double)>[];
  for (var v = 0.0; v <= group.value + 1e-6; v += step) {
    ticks.add((v, group.startAngle + v * k));
  }
  return ticks;
}

/// Static miniature thumbnail for the Radial-tick chord diagram card.
class const ChordDiagramV2Thumbnail({super.key}) extends StatelessWidget {
  /// Creates a [ChordDiagramV2Thumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _ChordV2ThumbnailPainter(
        tickColor: scheme.onSurfaceVariant,
        surfaceColor: scheme.surfaceContainerLowest,
        devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
      ),
    );
  }
}

class _ChordV2ThumbnailPainter({
  required final Color tickColor,
  required final Color surfaceColor,

  /// The device pixel ratio of the view: the ticks and the arc outlines are
  /// hairlines whose alpha keeps the ink of their logical width.
  required final double devicePixelRatio,
}) extends CustomPainter {
  static final List<Color> _palette = schemeTableau10.toUiColors();
  static final d3c.Chords _chords = _buildTradeChords(0.05);

  @override
  void paint(Canvas canvas, Size size) {
    final outerR = math.min(size.width, size.height) * 0.4;
    final innerR = math.max<double>(10, outerR - 7);
    final ribGen = d3c.ribbon(radius: innerR - 1, padAngle: 0.004);
    final arcGen =
        d3s.arc<d3c.ChordGroup>(innerRadius: innerR, outerRadius: outerR)
          ..startAngle = ((g) => g.startAngle)
          ..endAngle = ((g) => g.endAngle)
          ..padAngleConst(0);

    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2);

    for (final c in _chords) {
      final color = _palette[c.source.index % _palette.length];
      canvas.drawPath(
        ribGen.toUiPath(c),
        Paint()..color = color.withValues(alpha: 0.5),
      );
    }

    // The ticks and the arc outlines are hairlines (width 0, one device
    // pixel), the cheapest stroke on the web renderer; the alpha scaled by
    // width * devicePixelRatio keeps the ink of the old logical width.
    final tickPaint = Paint()
      ..color = tickColor.withValues(
        alpha: (0.7 * 0.8 * devicePixelRatio).clamp(0.0, 1.0),
      )
      ..strokeWidth = 0;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0
      ..color = surfaceColor.withValues(
        alpha: (surfaceColor.a * 0.9 * devicePixelRatio).clamp(0.0, 1.0),
      );

    for (final g in _chords.groups) {
      final path = arcGen.toUiPath(g);
      canvas
        ..drawPath(path, Paint()..color = _palette[g.index % _palette.length])
        ..drawPath(path, stroke);
      for (final (_, angle) in _groupTicks(g, 500)) {
        final a = angle - math.pi / 2;
        canvas.drawLine(
          Offset(math.cos(a) * outerR, math.sin(a) * outerR),
          Offset(math.cos(a) * (outerR + 4), math.sin(a) * (outerR + 4)),
          tickPaint,
        );
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ChordV2ThumbnailPainter oldDelegate) =>
      tickColor != oldDelegate.tickColor ||
      surfaceColor != oldDelegate.surfaceColor ||
      devicePixelRatio != oldDelegate.devicePixelRatio;
}

/// Interactive Radial-tick chord diagram (`@d3/chord-diagram/2`).
class const ChordDiagramV2Page({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [ChordDiagramV2Page].
  this;

  @override
  State<ChordDiagramV2Page> createState() => _ChordDiagramV2PageState();
}

class _ChordDiagramV2PageState() extends State<ChordDiagramV2Page> {
  double _padAngle = 0.05;
  int? _hoveredGroup;
  int? _hoveredChordIndex;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final chords = _buildTradeChords(_padAngle);

    String readoutText;
    if (_hoveredChordIndex case final ci? when ci < chords.length) {
      final c = chords[ci];
      final src = _regions[c.source.index];
      final dst = _regions[c.target.index];
      readoutText = c.source.index == c.target.index
          ? '$src intra-regional trade: '
                '\$${c.source.value.toStringAsFixed(0)}B'
          : '$src -> $dst: \$${c.source.value.toStringAsFixed(0)}B  ·  '
                '$dst -> $src: \$${c.target.value.toStringAsFixed(0)}B';
    } else if (_hoveredGroup case final gi?) {
      final g = chords.groups.firstWhere((e) => e.index == gi);
      readoutText =
          '${_regions[gi]} total merchandise exports: '
          '\$${g.value.toStringAsFixed(0)}B USD';
    } else {
      readoutText =
          'Hover any trade arc or ribbon to inspect regional trade flows '
          r'(perimeter ticks every $250B, labeled every $1T).';
    }

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 540,
      controls: Wrap(
        spacing: 14,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Pad angle',
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              SizedBox(
                width: 160,
                child: Slider(
                  value: _padAngle,
                  max: 0.14,
                  divisions: 28,
                  onChanged: (v) => setState(() => _padAngle = v),
                ),
              ),
              Text(
                '${_padAngle.toStringAsFixed(3)} rad',
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(fontFamily: 'monospace'),
              ),
            ],
          ),
        ],
      ),
      readout: Text(
        readoutText,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: scheme.onSurfaceVariant),
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          final outerR = math.max<double>(
            68,
            math.min(size.width, size.height) * 0.5 - 82,
          );
          final innerR = math.max<double>(48, outerR - 18);
          final ribGen = d3c.ribbon(radius: innerR - 2, padAngle: 0.004);
          final arcGen =
              d3s.arc<d3c.ChordGroup>(innerRadius: innerR, outerRadius: outerR)
                ..startAngle = ((g) => g.startAngle)
                ..endAngle = ((g) => g.endAngle)
                ..padAngleConst(0);
          final ribbonPaths = [for (final c in chords) ribGen.toUiPath(c)];
          final arcPaths = [for (final g in chords.groups) arcGen.toUiPath(g)];

          return MouseRegion(
            onHover: (event) => _hitTest(
              event.localPosition,
              size,
              chords,
              arcPaths,
              ribbonPaths,
            ),
            onExit: (_) {
              if (_hoveredGroup != null || _hoveredChordIndex != null) {
                setState(() {
                  _hoveredGroup = null;
                  _hoveredChordIndex = null;
                });
              }
            },
            child: GestureDetector(
              onTapDown: (details) => _hitTest(
                details.localPosition,
                size,
                chords,
                arcPaths,
                ribbonPaths,
              ),
              child: CustomPaint(
                size: size,
                painter: _TradeChordPainter(
                  chords: chords,
                  arcPaths: arcPaths,
                  ribbonPaths: ribbonPaths,
                  outerRadius: outerR,
                  hoveredGroup: _hoveredGroup,
                  hoveredChordIndex: _hoveredChordIndex,
                  colorScheme: scheme,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Combines flutter_d3_chord_port (chord, ribbon, toUiPath), '
          'flutter_d3_shape_port (arc), and flutter_d3_format_port (~s) '
          'for scaled radial perimeter ticks around each trade bloc.',
    );
  }

  void _hitTest(
    Offset local,
    Size size,
    d3c.Chords chords,
    List<Path> arcPaths,
    List<Path> ribbonPaths,
  ) {
    final p = Offset(local.dx - size.width / 2, local.dy - size.height / 2);
    int? groupHit;
    int? chordHit;
    for (var i = 0; i < arcPaths.length; i++) {
      if (arcPaths[i].contains(p)) {
        groupHit = chords.groups[i].index;
        break;
      }
    }
    if (groupHit == null) {
      for (var i = ribbonPaths.length - 1; i >= 0; i--) {
        if (ribbonPaths[i].contains(p)) {
          chordHit = i;
          break;
        }
      }
    }
    if (groupHit != _hoveredGroup || chordHit != _hoveredChordIndex) {
      setState(() {
        _hoveredGroup = groupHit;
        _hoveredChordIndex = chordHit;
      });
    }
  }
}

class _TradeChordPainter({
  required final d3c.Chords chords,
  required final List<Path> arcPaths,
  required final List<Path> ribbonPaths,
  required final double outerRadius,
  required final int? hoveredGroup,
  required final int? hoveredChordIndex,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  static final List<Color> _palette = schemeTableau10.toUiColors();

  @override
  void paint(Canvas canvas, Size size) {
    final hasFocus = hoveredGroup != null || hoveredChordIndex != null;

    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2);

    // Ribbons.
    for (final pass in [false, true]) {
      for (var i = 0; i < chords.length; i++) {
        final c = chords[i];
        final isActive =
            hoveredChordIndex == i ||
            (hoveredGroup != null &&
                (c.source.index == hoveredGroup ||
                    c.target.index == hoveredGroup));
        if (isActive != pass) continue;
        final color = _palette[c.source.index % _palette.length];
        final alpha = !hasFocus ? 0.54 : (isActive ? 0.86 : 0.08);
        canvas.drawPath(
          ribbonPaths[i],
          Paint()..color = color.withValues(alpha: alpha),
        );
      }
    }

    // Outer group arcs, radial ticks, and region names.
    final tickPaint = Paint()
      ..color = colorScheme.onSurfaceVariant.withValues(alpha: 0.65)
      ..strokeWidth = 1;
    final arcBorder = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = colorScheme.surfaceContainerLowest;

    for (var i = 0; i < chords.groups.length; i++) {
      final g = chords.groups[i];
      final color = _palette[g.index % _palette.length];
      final isFocus =
          !hasFocus ||
          hoveredGroup == g.index ||
          (hoveredChordIndex != null &&
              (chords[hoveredChordIndex!].source.index == g.index ||
                  chords[hoveredChordIndex!].target.index == g.index));

      canvas
        ..drawPath(
          arcPaths[i],
          Paint()..color = color.withValues(alpha: isFocus ? 1 : 0.28),
        )
        ..drawPath(arcPaths[i], arcBorder);

      // Perimeter tick marks every 250B, labels every 1000B.
      final ticks = _groupTicks(g, 250);
      for (var t = 0; t < ticks.length; t++) {
        final (val, angle) = ticks[t];
        final major = t % 4 == 0;
        final tickLen = major ? 7.0 : 4.0;
        final a = angle - math.pi / 2;
        canvas
          ..save()
          ..rotate(a)
          ..translate(outerRadius, 0)
          ..drawLine(Offset.zero, Offset(tickLen, 0), tickPaint);

        if (major && val > 0) {
          final label = _tickFormat(val * 1e9).replaceAll('G', 'B');
          final flipped = angle > math.pi;
          final tp = TextPainter(
            text: TextSpan(
              text: label,
              style: TextStyle(
                color: colorScheme.onSurfaceVariant.withValues(
                  alpha: isFocus ? 0.85 : 0.3,
                ),
                fontSize: 9,
                fontFamily: 'monospace',
              ),
            ),
            textDirection: TextDirection.ltr,
          )..layout();
          if (flipped) {
            canvas
              ..rotate(math.pi)
              ..translate(-tickLen - 3 - tp.width, -tp.height / 2);
          } else {
            canvas.translate(tickLen + 3, -tp.height / 2);
          }
          tp.paint(canvas, Offset.zero);
        }
        canvas.restore();
      }

      // Region title placed neatly beyond the ticks.
      final midAngle = (g.startAngle + g.endAngle) * 0.5 - math.pi / 2;
      final labelR = outerRadius + 38;
      final lx = math.cos(midAngle) * labelR;
      final ly = math.sin(midAngle) * labelR;
      final isLeft = math.cos(midAngle) < 0;

      final tp = TextPainter(
        text: TextSpan(
          text: _regions[g.index],
          style: TextStyle(
            color: colorScheme.onSurface.withValues(
              alpha: isFocus ? 0.94 : 0.35,
            ),
            fontSize: hoveredGroup == g.index ? 12 : 11,
            fontWeight: hoveredGroup == g.index
                ? FontWeight.w700
                : FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(isLeft ? lx - tp.width : lx, ly - tp.height / 2));
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _TradeChordPainter oldDelegate) =>
      chords != oldDelegate.chords ||
      hoveredGroup != oldDelegate.hoveredGroup ||
      hoveredChordIndex != oldDelegate.hoveredChordIndex ||
      colorScheme != oldDelegate.colorScheme;
}
