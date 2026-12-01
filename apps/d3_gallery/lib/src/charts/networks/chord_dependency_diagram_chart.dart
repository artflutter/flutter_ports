// Original code, not ported from D3: Chord dependency diagram (@d3/chord-dependency-diagram/2).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_chord_port/flutter_d3_chord_port.dart' as d3c;
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:flutter_d3_shape_port/flutter_d3_shape_port.dart' as d3s;
import 'package:material_ui/material_ui.dart';

const List<String> _packages = [
  'd3-axis',
  'd3-brush',
  'd3-chord',
  'd3-color',
  'd3-drag',
  'd3-ease',
  'd3-force',
  'd3-format',
  'd3-geo',
  'd3-hierarchy',
  'd3-interpolate',
  'd3-path',
  'd3-quadtree',
  'd3-scale',
  'd3-selection',
  'd3-shape',
  'd3-time',
  'd3-transition',
  'd3-zoom',
];

const Map<String, List<String>> _packageDeps = {
  'd3-axis': ['d3-scale', 'd3-selection'],
  'd3-brush': ['d3-drag', 'd3-interpolate', 'd3-selection', 'd3-transition'],
  'd3-chord': ['d3-path'],
  'd3-color': [],
  'd3-drag': ['d3-selection'],
  'd3-ease': [],
  'd3-force': ['d3-quadtree'],
  'd3-format': [],
  'd3-geo': ['d3-path'],
  'd3-hierarchy': [],
  'd3-interpolate': ['d3-color'],
  'd3-path': [],
  'd3-quadtree': [],
  'd3-scale': ['d3-format', 'd3-interpolate', 'd3-time'],
  'd3-selection': [],
  'd3-shape': ['d3-path'],
  'd3-time': [],
  'd3-transition': ['d3-color', 'd3-ease', 'd3-interpolate', 'd3-selection'],
  'd3-zoom': ['d3-drag', 'd3-interpolate', 'd3-selection', 'd3-transition'],
};

enum _DepFilter(final String label) {
  both('All links'),
  outgoing('Depends on'),
  incoming('Used by'),
}

final List<List<double>> _depMatrix = () {
  final n = _packages.length;
  final idx = {for (var i = 0; i < n; i++) _packages[i]: i};
  final m = List<List<double>>.generate(n, (_) => List<double>.filled(n, 0));
  for (final entry in _packageDeps.entries) {
    final s = idx[entry.key]!;
    for (final dep in entry.value) {
      final t = idx[dep];
      if (t != null) m[s][t] = 1;
    }
  }
  return m;
}();

final d3c.Chords _depChords = d3c.chordDirected(
  padAngle: 0.035,
  sortSubgroups: (a, b) => b.compareTo(a),
  sortChords: (a, b) => b.compareTo(a),
)(_depMatrix);

/// Static miniature thumbnail for the Chord dependency diagram gallery card.
class const ChordDependencyDiagramThumbnail({super.key})
    extends StatelessWidget {
  /// Creates a [ChordDependencyDiagramThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _DepChordThumbPainter(
        surfaceColor: scheme.surfaceContainerLowest,
      ),
    );
  }
}

class _DepChordThumbPainter({required final Color surfaceColor})
    extends CustomPainter {
  static final List<Color> _palette = schemeTableau10.toUiColors();

  @override
  void paint(Canvas canvas, Size size) {
    final outerR = math.min(size.width, size.height) * 0.42;
    final innerR = math.max<double>(12, outerR - 6);
    final ribGen = d3c.ribbon(radius: innerR - 1, padAngle: 0.005);
    final arcGen =
        d3s.arc<d3c.ChordGroup>(innerRadius: innerR, outerRadius: outerR)
          ..startAngle = ((g) => g.startAngle)
          ..endAngle = ((g) => g.endAngle)
          ..padAngleConst(0);

    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2);

    for (final c in _depChords) {
      final color = _palette[c.target.index % _palette.length];
      canvas.drawPath(
        ribGen.toUiPath(c),
        Paint()..color = color.withValues(alpha: 0.55),
      );
    }

    final border = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..color = surfaceColor;
    for (final g in _depChords.groups) {
      if (g.endAngle - g.startAngle <= 0) continue;
      final path = arcGen.toUiPath(g);
      canvas
        ..drawPath(path, Paint()..color = _palette[g.index % _palette.length])
        ..drawPath(path, border);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _DepChordThumbPainter oldDelegate) =>
      surfaceColor != oldDelegate.surfaceColor;
}

/// Interactive Chord dependency diagram (`@d3/chord-dependency-diagram/2`).
class const ChordDependencyDiagramPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [ChordDependencyDiagramPage].
  this;

  @override
  State<ChordDependencyDiagramPage> createState() =>
      _ChordDependencyDiagramPageState();
}

class _ChordDependencyDiagramPageState()
    extends State<ChordDependencyDiagramPage> {
  _DepFilter _filter = _DepFilter.both;
  int? _hoveredGroup;
  int? _hoveredChordIndex;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    String readoutText;
    if (_hoveredChordIndex case final ci? when ci < _depChords.length) {
      final c = _depChords[ci];
      readoutText =
          '${_packages[c.source.index]} depends on '
          '${_packages[c.target.index]}';
    } else if (_hoveredGroup case final gi?) {
      final name = _packages[gi];
      final outDeps = _packageDeps[name] ?? const <String>[];
      final inDeps = [
        for (final entry in _packageDeps.entries)
          if (entry.value.contains(name)) entry.key,
      ];
      readoutText =
          '$name · depends on (${outDeps.length}): '
          '${outDeps.isEmpty ? "none" : outDeps.join(", ")} · '
          'used by (${inDeps.length}): '
          '${inDeps.isEmpty ? "none" : inDeps.join(", ")}';
    } else {
      readoutText =
          'Hover any D3 module around the perimeter to inspect outgoing '
          'dependencies and incoming dependents (${_depChords.length} edges).';
    }

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 560,
      controls: Wrap(
        spacing: 12,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          SegmentedButton<_DepFilter>(
            segments: [
              for (final f in _DepFilter.values)
                ButtonSegment<_DepFilter>(value: f, label: Text(f.label)),
            ],
            selected: {_filter},
            onSelectionChanged: (v) => setState(() => _filter = v.first),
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
            math.min(size.width, size.height) * 0.5 - 102,
          );
          final innerR = math.max<double>(48, outerR - 14);
          final ribGen = d3c.ribbon(radius: innerR - 2, padAngle: 0.005);
          final arcGen =
              d3s.arc<d3c.ChordGroup>(innerRadius: innerR, outerRadius: outerR)
                ..startAngle = ((g) => g.startAngle)
                ..endAngle = ((g) => g.endAngle)
                ..padAngleConst(0);
          final ribbonPaths = [for (final c in _depChords) ribGen.toUiPath(c)];
          final arcPaths = [
            for (final g in _depChords.groups) arcGen.toUiPath(g),
          ];

          return MouseRegion(
            onHover: (event) => _hitTest(
              event.localPosition,
              size,
              outerR,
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
                outerR,
                arcPaths,
                ribbonPaths,
              ),
              child: CustomPaint(
                size: size,
                painter: _DepChordPainter(
                  arcPaths: arcPaths,
                  ribbonPaths: ribbonPaths,
                  outerRadius: outerR,
                  filter: _filter,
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
          'Maps inter-package imports among D3 modules using '
          'flutter_d3_chord_port (chordDirected + ribbon) with rotated '
          'radial perimeter labels that auto-flip on the left hemisphere.',
    );
  }

  void _hitTest(
    Offset local,
    Size size,
    double outerR,
    List<Path> arcPaths,
    List<Path> ribbonPaths,
  ) {
    final p = Offset(local.dx - size.width / 2, local.dy - size.height / 2);
    int? groupHit;
    int? chordHit;

    for (var i = 0; i < arcPaths.length; i++) {
      if (arcPaths[i].contains(p)) {
        groupHit = _depChords.groups[i].index;
        break;
      }
    }

    // Also allow hovering over rotated perimeter labels outside outerR.
    if (groupHit == null) {
      final dist = math.sqrt(p.dx * p.dx + p.dy * p.dy);
      if (dist >= outerR && dist <= outerR + 96) {
        var angle = math.atan2(p.dy, p.dx) + math.pi / 2;
        if (angle < 0) angle += 2 * math.pi;
        var bestDiff = 0.18;
        for (final g in _depChords.groups) {
          if (g.endAngle - g.startAngle <= 0) continue;
          final mid = (g.startAngle + g.endAngle) * 0.5;
          var diff = (mid - angle).abs();
          if (diff > math.pi) diff = 2 * math.pi - diff;
          if (diff < bestDiff) {
            bestDiff = diff;
            groupHit = g.index;
          }
        }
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

class _DepChordPainter({
  required final List<Path> arcPaths,
  required final List<Path> ribbonPaths,
  required final double outerRadius,
  required final _DepFilter filter,
  required final int? hoveredGroup,
  required final int? hoveredChordIndex,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  static final List<Color> _palette = schemeTableau10.toUiColors();

  bool _matchesFilter(d3c.Chord c, int focusGroup) => switch (filter) {
    _DepFilter.both =>
      c.source.index == focusGroup || c.target.index == focusGroup,
    _DepFilter.outgoing => c.source.index == focusGroup,
    _DepFilter.incoming => c.target.index == focusGroup,
  };

  @override
  void paint(Canvas canvas, Size size) {
    final hasFocus = hoveredGroup != null || hoveredChordIndex != null;

    final connectedGroups = <int>{};
    if (hoveredGroup != null) {
      connectedGroups.add(hoveredGroup!);
      for (final c in _depChords) {
        if (_matchesFilter(c, hoveredGroup!)) {
          connectedGroups
            ..add(c.source.index)
            ..add(c.target.index);
        }
      }
    } else if (hoveredChordIndex != null) {
      final c = _depChords[hoveredChordIndex!];
      connectedGroups
        ..add(c.source.index)
        ..add(c.target.index);
    }

    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2);

    // Draw dependency ribbons (dimmed first, active on top).
    for (final pass in [false, true]) {
      for (var i = 0; i < _depChords.length; i++) {
        final c = _depChords[i];
        final isActive =
            hoveredChordIndex == i ||
            (hoveredGroup != null && _matchesFilter(c, hoveredGroup!));
        if (isActive != pass) continue;

        final color = _palette[c.target.index % _palette.length];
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
              ..strokeWidth = 0.9
              ..color = color.withValues(alpha: 0.95),
          );
        }
      }
    }

    // Outer arcs and rotated perimeter labels.
    final arcBorder = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..color = colorScheme.surfaceContainerLowest;

    for (var i = 0; i < _depChords.groups.length; i++) {
      final g = _depChords.groups[i];
      if (g.endAngle - g.startAngle <= 0) continue;
      final color = _palette[g.index % _palette.length];
      final isFocus = !hasFocus || connectedGroups.contains(g.index);

      canvas
        ..drawPath(
          arcPaths[i],
          Paint()..color = color.withValues(alpha: isFocus ? 1 : 0.24),
        )
        ..drawPath(arcPaths[i], arcBorder);

      final midAngle = (g.startAngle + g.endAngle) * 0.5;
      final angleRad = midAngle - math.pi / 2;
      final flipped = midAngle > math.pi;

      canvas
        ..save()
        ..rotate(angleRad)
        ..translate(outerRadius + 6, 0);

      final tp = TextPainter(
        text: TextSpan(
          text: _packages[g.index],
          style: TextStyle(
            color: hoveredGroup == g.index
                ? color
                : colorScheme.onSurface.withValues(alpha: isFocus ? 0.9 : 0.28),
            fontSize: hoveredGroup == g.index ? 11.5 : 10.5,
            fontFamily: 'monospace',
            fontWeight: hoveredGroup == g.index
                ? FontWeight.w700
                : FontWeight.w500,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      if (flipped) {
        canvas
          ..rotate(math.pi)
          ..translate(-tp.width, -tp.height / 2);
      } else {
        canvas.translate(0, -tp.height / 2);
      }
      tp.paint(canvas, Offset.zero);
      canvas.restore();
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _DepChordPainter oldDelegate) =>
      filter != oldDelegate.filter ||
      hoveredGroup != oldDelegate.hoveredGroup ||
      hoveredChordIndex != oldDelegate.hoveredChordIndex ||
      colorScheme != oldDelegate.colorScheme;
}
