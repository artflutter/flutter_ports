// Original code, not ported from D3: Directed chord diagram (@d3/directed-chord-diagram/2).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_chord_port/flutter_d3_chord_port.dart' as d3c;
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:flutter_d3_shape_port/flutter_d3_shape_port.dart' as d3s;
import 'package:material_ui/material_ui.dart';

const List<String> _countries = [
  'United States',
  'France',
  'Germany',
  'United Kingdom',
  'Japan',
  'Italy',
  'Spain',
  'Ireland',
  'Greece',
  'Portugal',
];

/// Directed bilateral bank claims (`matrix[creditor][debtor]` in $B USD),
/// inspired by the BIS international sovereign debt dataset.
const List<List<double>> _debtMatrix = [
  [0, 188, 224, 340, 146, 82, 74, 62, 16, 12],
  [210, 0, 196, 205, 118, 286, 144, 48, 56, 36],
  [265, 178, 0, 294, 68, 164, 152, 92, 34, 32],
  [312, 164, 142, 0, 96, 68, 98, 134, 14, 24],
  [248, 102, 86, 148, 0, 42, 26, 22, 6, 4],
  [44, 52, 94, 48, 14, 0, 32, 18, 12, 8],
  [52, 38, 46, 118, 8, 28, 0, 16, 4, 78],
  [24, 18, 36, 94, 4, 12, 14, 0, 4, 6],
  [6, 4, 8, 10, 2, 4, 2, 2, 0, 2],
  [8, 12, 14, 18, 2, 8, 26, 6, 4, 0],
];

d3c.Chords _buildDebtChords({bool sortDesc = true}) {
  final layout = d3c.chordDirected(
    padAngle: 0.04,
    sortGroups: sortDesc ? (a, b) => b.compareTo(a) : null,
    sortSubgroups: (a, b) => b.compareTo(a),
    sortChords: (a, b) => a.compareTo(b),
  );
  return layout(_debtMatrix);
}

/// Static miniature thumbnail for the Directed chord diagram gallery card.
class const DirectedChordDiagramThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [DirectedChordDiagramThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _DirectedChordThumbPainter(
        surfaceColor: scheme.surfaceContainerLowest,
      ),
    );
  }
}

class _DirectedChordThumbPainter({required final Color surfaceColor})
    extends CustomPainter {
  static final List<Color> _palette = schemeTableau10.toUiColors();
  static final d3c.Chords _chords = _buildDebtChords();

  @override
  void paint(Canvas canvas, Size size) {
    final outerR = math.min(size.width, size.height) * 0.43;
    final innerR = math.max<double>(12, outerR - 7);
    final ribGen = d3c.ribbonArrow(
      sourceRadius: innerR - 1,
      targetRadius: innerR - 2,
      headRadius: 5,
      padAngle: 0.008,
    );
    final arcGen =
        d3s.arc<d3c.ChordGroup>(innerRadius: innerR, outerRadius: outerR)
          ..startAngle = ((g) => g.startAngle)
          ..endAngle = ((g) => g.endAngle)
          ..padAngleConst(0);

    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2);

    // One ribbon path per source color.
    final ribbons = <int, Path>{};
    for (final c in _chords) {
      final colorIndex = c.source.index % _palette.length;
      (ribbons[colorIndex] ??= Path()).addPath(ribGen.toUiPath(c), Offset.zero);
    }
    final ribbonPaint = Paint();
    for (final MapEntry(key: colorIndex, value: path) in ribbons.entries) {
      ribbonPaint.color = _palette[colorIndex].withValues(alpha: 0.56);
      canvas.drawPath(path, ribbonPaint);
    }

    // The thin separator border of the group arcs vanishes at this size.
    for (final g in _chords.groups) {
      canvas.drawPath(
        arcGen.toUiPath(g),
        Paint()..color = _palette[g.index % _palette.length],
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _DirectedChordThumbPainter oldDelegate) =>
      surfaceColor != oldDelegate.surfaceColor;
}

/// Interactive Directed chord diagram (`@d3/directed-chord-diagram/2`).
class const DirectedChordDiagramPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [DirectedChordDiagramPage].
  this;

  @override
  State<DirectedChordDiagramPage> createState() =>
      _DirectedChordDiagramPageState();
}

class _DirectedChordDiagramPageState() extends State<DirectedChordDiagramPage> {
  double _headRadius = 11;
  bool _sortDesc = true;
  int? _hoveredGroup;
  int? _hoveredChordIndex;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final chords = _buildDebtChords(sortDesc: _sortDesc);

    String readoutText;
    if (_hoveredChordIndex case final ci? when ci < chords.length) {
      final c = chords[ci];
      final creditor = _countries[c.source.index];
      final debtor = _countries[c.target.index];
      readoutText =
          '$creditor -> $debtor: \$${c.source.value.toStringAsFixed(0)}B '
          'owed to $creditor (arrow points creditor -> debtor)';
    } else if (_hoveredGroup case final gi?) {
      final name = _countries[gi];
      var lent = 0.0;
      var borrowed = 0.0;
      for (var k = 0; k < _countries.length; k++) {
        lent += _debtMatrix[gi][k];
        borrowed += _debtMatrix[k][gi];
      }
      readoutText =
          '$name · lent \$${lent.toStringAsFixed(0)}B · '
          'owes \$${borrowed.toStringAsFixed(0)}B';
    } else {
      readoutText =
          'Hover any country arc or directional ribbon arrow to inspect '
          r'bilateral international debt claims ($B USD).';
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
                'Arrowhead',
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              SizedBox(
                width: 140,
                child: Slider(
                  value: _headRadius,
                  min: 5,
                  max: 20,
                  divisions: 15,
                  onChanged: (v) => setState(() => _headRadius = v),
                ),
              ),
              Text(
                '${_headRadius.round()} px',
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(fontFamily: 'monospace'),
              ),
            ],
          ),
          FilterChip(
            label: const Text('Sort by total claims'),
            selected: _sortDesc,
            onSelected: (v) => setState(() => _sortDesc = v),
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
          final ribGen = d3c.ribbonArrow(
            sourceRadius: innerR - 2,
            targetRadius: innerR - 3,
            headRadius: _headRadius,
            padAngle: 0.008,
          );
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
                painter: _DirectedDebtPainter(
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
          'Built with flutter_d3_chord_port (chordDirected, ribbonArrow, '
          'toUiPath) so each directed debt claim renders as an asymmetric '
          'tapered ribbon terminating in a crisp arrowhead at the debtor arc.',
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

class _DirectedDebtPainter({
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

    // Draw ribbons (background first, focused on top).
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
        final alpha = !hasFocus ? 0.56 : (isActive ? 0.88 : 0.06);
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

    // Outer country arcs and labels.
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

      final midAngle = (g.startAngle + g.endAngle) * 0.5 - math.pi / 2;
      final labelR = outerRadius + 12;
      final lx = math.cos(midAngle) * labelR;
      final ly = math.sin(midAngle) * labelR;
      final isLeft = math.cos(midAngle) < 0;

      final tp = TextPainter(
        text: TextSpan(
          text: _countries[g.index],
          style: TextStyle(
            color: colorScheme.onSurface.withValues(
              alpha: isFocus ? 0.94 : 0.34,
            ),
            fontSize: hoveredGroup == g.index ? 12 : 11,
            fontWeight: hoveredGroup == g.index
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
  bool shouldRepaint(covariant _DirectedDebtPainter oldDelegate) =>
      chords != oldDelegate.chords ||
      hoveredGroup != oldDelegate.hoveredGroup ||
      hoveredChordIndex != oldDelegate.hoveredChordIndex ||
      colorScheme != oldDelegate.colorScheme;
}
