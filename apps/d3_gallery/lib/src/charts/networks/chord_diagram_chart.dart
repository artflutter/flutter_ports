// Original code, not ported from D3: Chord diagram (@d3/chord-diagram).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_chord_port/flutter_d3_chord_port.dart' as d3c;
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:flutter_d3_shape_port/flutter_d3_shape_port.dart' as d3s;
import 'package:material_ui/material_ui.dart';

const List<String> _brandNames = [
  'Apple',
  'Samsung',
  'Google',
  'Xiaomi',
  'OnePlus',
  'Sony',
  'Motorola',
  'Nokia',
];

/// Symmetric brand-switching survey counts (in thousands of consumers).
const List<List<double>> _brandMatrix = [
  [310, 96, 48, 22, 18, 14, 12, 6],
  [96, 260, 54, 46, 32, 19, 28, 11],
  [48, 54, 120, 24, 28, 16, 15, 8],
  [22, 46, 24, 150, 34, 12, 20, 14],
  [18, 32, 28, 34, 88, 10, 14, 7],
  [14, 19, 16, 12, 10, 62, 11, 9],
  [12, 28, 15, 20, 14, 11, 74, 16],
  [6, 11, 8, 14, 7, 9, 16, 44],
];

enum _BrandSort(final String label) {
  descending('By volume'),
  original('Original'),
}

d3c.Chords _buildBrandChords(_BrandSort sort) {
  final layout = d3c.chord(
    padAngle: 0.045,
    sortGroups: sort == _BrandSort.descending ? (a, b) => b.compareTo(a) : null,
    sortSubgroups: (a, b) => b.compareTo(a),
    sortChords: (a, b) => b.compareTo(a),
  );
  return layout(_brandMatrix);
}

/// Static miniature thumbnail for the Chord diagram gallery card.
class const ChordDiagramThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [ChordDiagramThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _ChordThumbnailPainter(
        surfaceColor: scheme.surfaceContainerLowest,
      ),
    );
  }
}

class _ChordThumbnailPainter({required final Color surfaceColor})
    extends CustomPainter {
  static final List<Color> _palette = schemeTableau10.toUiColors();
  static final d3c.Chords _chords = _buildBrandChords(_BrandSort.descending);

  @override
  void paint(Canvas canvas, Size size) {
    final outerR = math.min(size.width, size.height) * 0.43;
    final innerR = math.max<double>(10, outerR - 8);
    final ribGen = d3c.ribbon(radius: innerR - 1, padAngle: 0.005);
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
        Paint()..color = color.withValues(alpha: 0.56),
      );
    }

    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = surfaceColor;
    for (final g in _chords.groups) {
      final path = arcGen.toUiPath(g);
      final color = _palette[g.index % _palette.length];
      canvas
        ..drawPath(path, Paint()..color = color)
        ..drawPath(path, stroke);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ChordThumbnailPainter oldDelegate) =>
      surfaceColor != oldDelegate.surfaceColor;
}

/// Interactive symmetric Chord diagram (`@d3/chord-diagram`).
class const ChordDiagramPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [ChordDiagramPage].
  this;

  @override
  State<ChordDiagramPage> createState() => _ChordDiagramPageState();
}

class _ChordDiagramPageState() extends State<ChordDiagramPage> {
  _BrandSort _sort = _BrandSort.descending;
  int? _hoveredGroup;
  int? _pinnedGroup;
  int? _hoveredChordIndex;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final palette = schemeTableau10.toUiColors();
    final chords = _buildBrandChords(_sort);
    final activeGroup = _hoveredGroup ?? _pinnedGroup;

    String readoutText;
    if (_hoveredChordIndex case final ci? when ci < chords.length) {
      final c = chords[ci];
      final a = _brandNames[c.source.index];
      final b = _brandNames[c.target.index];
      readoutText = c.source.index == c.target.index
          ? '$a brand retention: ${c.source.value.toStringAsFixed(0)}k buyers'
          : '$a <-> $b mutual switching: '
                '${c.source.value.toStringAsFixed(0)}k buyers';
    } else if (activeGroup case final gi?) {
      final g = chords.groups.firstWhere((e) => e.index == gi);
      final retained = _brandMatrix[gi][gi];
      final switched = g.value - retained;
      readoutText =
          '${_brandNames[gi]} · total ${g.value.toStringAsFixed(0)}k '
          '(${retained.toStringAsFixed(0)}k retained · '
          '${switched.toStringAsFixed(0)}k switched)';
    } else {
      readoutText =
          'Hover or click a brand arc or ribbon to isolate switching flows '
          '(in thousands of buyers).';
    }

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 520,
      controls: Wrap(
        spacing: 10,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          SegmentedButton<_BrandSort>(
            segments: [
              for (final s in _BrandSort.values)
                ButtonSegment<_BrandSort>(value: s, label: Text(s.label)),
            ],
            selected: {_sort},
            onSelectionChanged: (v) => setState(() => _sort = v.first),
          ),
          for (var i = 0; i < _brandNames.length; i++)
            FilterChip(
              showCheckmark: false,
              avatar: CircleAvatar(
                backgroundColor: palette[i % palette.length],
                radius: 5,
              ),
              label: Text(_brandNames[i]),
              selected: _pinnedGroup == i,
              onSelected: (selected) => setState(() {
                _pinnedGroup = selected ? i : null;
                _hoveredChordIndex = null;
              }),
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
            60,
            math.min(size.width, size.height) * 0.5 - 64,
          );
          final innerR = math.max<double>(40, outerR - 20);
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
              onTapDown: (details) {
                final (groupHit, _) = _locate(
                  details.localPosition,
                  size,
                  chords,
                  arcPaths,
                  ribbonPaths,
                );
                setState(() {
                  _pinnedGroup = groupHit == _pinnedGroup ? null : groupHit;
                });
              },
              child: CustomPaint(
                size: size,
                painter: _BrandChordPainter(
                  chords: chords,
                  arcPaths: arcPaths,
                  ribbonPaths: ribbonPaths,
                  outerRadius: outerR,
                  activeGroup: activeGroup,
                  hoveredChordIndex: _hoveredChordIndex,
                  colorScheme: scheme,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_chord_port (chord, ribbon, toUiPath), '
          'flutter_d3_shape_port (arc), and flutter_d3_scale_chromatic_port '
          '(schemeTableau10).',
    );
  }

  (int?, int?) _locate(
    Offset local,
    Size size,
    d3c.Chords chords,
    List<Path> arcPaths,
    List<Path> ribbonPaths,
  ) {
    final p = Offset(local.dx - size.width / 2, local.dy - size.height / 2);
    for (var i = 0; i < arcPaths.length; i++) {
      if (arcPaths[i].contains(p)) {
        return (chords.groups[i].index, null);
      }
    }
    for (var i = ribbonPaths.length - 1; i >= 0; i--) {
      if (ribbonPaths[i].contains(p)) {
        return (null, i);
      }
    }
    return (null, null);
  }

  void _hitTest(
    Offset local,
    Size size,
    d3c.Chords chords,
    List<Path> arcPaths,
    List<Path> ribbonPaths,
  ) {
    final (groupHit, chordHit) = _locate(
      local,
      size,
      chords,
      arcPaths,
      ribbonPaths,
    );
    if (groupHit != _hoveredGroup || chordHit != _hoveredChordIndex) {
      setState(() {
        _hoveredGroup = groupHit;
        _hoveredChordIndex = chordHit;
      });
    }
  }
}

class _BrandChordPainter({
  required final d3c.Chords chords,
  required final List<Path> arcPaths,
  required final List<Path> ribbonPaths,
  required final double outerRadius,
  required final int? activeGroup,
  required final int? hoveredChordIndex,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  static final List<Color> _palette = schemeTableau10.toUiColors();

  @override
  void paint(Canvas canvas, Size size) {
    final hasFocus = activeGroup != null || hoveredChordIndex != null;

    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2);

    // Draw ribbons (dimmed first, focused on top).
    for (final pass in [false, true]) {
      for (var i = 0; i < chords.length; i++) {
        final c = chords[i];
        final isActive =
            hoveredChordIndex == i ||
            (activeGroup != null &&
                (c.source.index == activeGroup ||
                    c.target.index == activeGroup));
        if (isActive != pass) continue;

        final color = _palette[c.source.index % _palette.length];
        final alpha = !hasFocus ? 0.56 : (isActive ? 0.85 : 0.08);
        canvas.drawPath(
          ribbonPaths[i],
          Paint()..color = color.withValues(alpha: alpha),
        );
        if (isActive) {
          canvas.drawPath(
            ribbonPaths[i],
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1
              ..color = color.withValues(alpha: 0.95),
          );
        }
      }
    }

    // Draw outer group arcs and perimeter labels.
    final arcStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = colorScheme.surfaceContainerLowest;

    for (var i = 0; i < chords.groups.length; i++) {
      final g = chords.groups[i];
      final color = _palette[g.index % _palette.length];
      final isFocus =
          !hasFocus ||
          activeGroup == g.index ||
          (hoveredChordIndex != null &&
              (chords[hoveredChordIndex!].source.index == g.index ||
                  chords[hoveredChordIndex!].target.index == g.index));

      canvas
        ..drawPath(
          arcPaths[i],
          Paint()..color = color.withValues(alpha: isFocus ? 1 : 0.3),
        )
        ..drawPath(arcPaths[i], arcStroke);

      final midAngle = (g.startAngle + g.endAngle) * 0.5 - math.pi / 2;
      final labelR = outerRadius + 14;
      final lx = math.cos(midAngle) * labelR;
      final ly = math.sin(midAngle) * labelR;
      final isLeft = math.cos(midAngle) < 0;

      final tp = TextPainter(
        text: TextSpan(
          text: _brandNames[g.index],
          style: TextStyle(
            color: colorScheme.onSurface.withValues(
              alpha: isFocus ? 0.92 : 0.35,
            ),
            fontSize: activeGroup == g.index ? 12.5 : 11.5,
            fontWeight: activeGroup == g.index
                ? FontWeight.w700
                : FontWeight.w500,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      tp.paint(canvas, Offset(isLeft ? lx - tp.width : lx, ly - tp.height / 2));
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _BrandChordPainter oldDelegate) =>
      chords != oldDelegate.chords ||
      activeGroup != oldDelegate.activeGroup ||
      hoveredChordIndex != oldDelegate.hoveredChordIndex ||
      colorScheme != oldDelegate.colorScheme;
}
