// Original code, not ported from D3: flutter_d3_chord_port interactive demo.

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_d3_chord_port/flutter_d3_chord_port.dart' as d3;
import 'package:flutter_d3_path_port/flutter_d3_path_port.dart' as d3p;
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart'
    as chromatic;
import 'package:flutter_d3_shape_port/flutter_d3_shape_port.dart' as d3s;
import 'package:material_ui/material_ui.dart';

enum _ChordMode(final String label) {
  undirected('Undirected (chord)'),
  directed('Directed (ribbonArrow)'),
  transpose('Transpose (chordTranspose)'),
}

enum _SortMode(final String label) {
  none('Matrix order'),
  descending('Descending'),
  ascending('Ascending'),
}

enum _DatasetPreset(final String label) {
  trade('Global Trade (6)'),
  circos('Circos (4)'),
  services('Services RPC (8)'),
}

enum _ChordPalette(final String label) {
  tableau10('Tableau 10'),
  paired('Paired'),
  set2('Set 2'),
  dark2('Dark 2');

  List<Color> colors() {
    final src = switch (this) {
      _ChordPalette.tableau10 => chromatic.schemeTableau10,
      _ChordPalette.paired => chromatic.schemePaired,
      _ChordPalette.set2 => chromatic.schemeSet2,
      _ChordPalette.dark2 => chromatic.schemeDark2,
    };
    return [
      for (final c in src)
        Color.fromARGB(
          255,
          c.r.round().clamp(0, 255),
          c.g.round().clamp(0, 255),
          c.b.round().clamp(0, 255),
        ),
    ];
  }
}

final class const _ChordDataset({
  required final List<String> labels,
  required final List<List<double>> matrix,
  required final String unit,
});

const _ChordDataset _tradeData = _ChordDataset(
  labels: [
    'N. America',
    'Europe',
    'East Asia',
    'South Asia',
    'LatAm',
    'Africa',
  ],
  matrix: [
    [140, 265, 310, 82, 175, 44],
    [290, 210, 240, 96, 118, 132],
    [345, 270, 195, 168, 124, 98],
    [68, 88, 142, 40, 36, 54],
    [152, 94, 110, 28, 65, 32],
    [38, 116, 86, 48, 26, 30],
  ],
  unit: 'B USD',
);

const _ChordDataset _circosData = _ChordDataset(
  labels: ['Black', 'Blond', 'Brown', 'Red'],
  matrix: [
    [11975, 5871, 8916, 2868],
    [1951, 10048, 2060, 6171],
    [8010, 16145, 8090, 8045],
    [1013, 990, 940, 6907],
  ],
  unit: 'flows',
);

const _ChordDataset _servicesData = _ChordDataset(
  labels: [
    'Gateway',
    'Auth',
    'Catalog',
    'Orders',
    'Billing',
    'Search',
    'Cache',
    'Events',
  ],
  matrix: [
    [0, 180, 220, 160, 45, 195, 30, 0],
    [12, 0, 15, 28, 35, 10, 140, 42],
    [0, 10, 25, 48, 0, 130, 165, 55],
    [0, 42, 95, 18, 145, 22, 75, 120],
    [0, 30, 0, 64, 10, 0, 40, 110],
    [0, 8, 88, 14, 0, 12, 155, 34],
    [0, 20, 40, 16, 12, 30, 0, 0],
    [0, 25, 32, 85, 78, 46, 0, 15],
  ],
  unit: 'k req/s',
);

/// Interactive showcase of `flutter_d3_chord_port`: live chord diagrams with
/// mode switching (`chord`, `chordDirected` + `ribbonArrow`, `chordTranspose`),
/// pad-angle and arrowhead-radius sliders, group/subgroup sort toggles, and
/// hover/tap group highlighting rendered directly on Flutter `Canvas` via
/// `UiPathContext`, `flutter_d3_shape_port`'s `arc`, and
/// `flutter_d3_scale_chromatic_port`.
class const ChordDemoPage({super.key}) extends StatefulWidget {
  /// Creates the `d3-chord` demo page.
  this;

  @override
  State<ChordDemoPage> createState() => _ChordDemoPageState();
}

class _ChordDemoPageState() extends State<ChordDemoPage> {
  _ChordMode _mode = _ChordMode.undirected;
  _DatasetPreset _dataset = _DatasetPreset.trade;
  _ChordPalette _palette = _ChordPalette.tableau10;
  _SortMode _groupSort = _SortMode.none;
  _SortMode _subgroupSort = _SortMode.descending;
  bool _sortChordsDesc = true;
  double _padAngle = 0.05;
  double _headRadius = 11;
  int? _hoveredGroup;
  int? _pinnedGroup;

  late List<Color> _colors = _palette.colors();

  // The chord layout of the last build and the inputs it was made from: a
  // rebuild that changes none of them (a hover, a pin) keeps the same Chords,
  // so the painter does not repaint.
  Object? _layoutKey;
  late d3.Chords _chords;
  int _layoutUs = 0;

  // The ribbon and arc paths and the label layouts of the painter, kept
  // across paints and rebuilds.
  final _ChordPaintCache _paintCache = _ChordPaintCache();

  // Counts the font changes: a web font that loads late changes the metrics,
  // so the labels lay out again and the painter repaints.
  int _fontGeneration = 0;

  void _onSystemFontsChange() {
    _paintCache.dispose();
    setState(() => _fontGeneration++);
  }

  @override
  void initState() {
    super.initState();
    PaintingBinding.instance.systemFonts.addListener(_onSystemFontsChange);
  }

  @override
  void dispose() {
    PaintingBinding.instance.systemFonts.removeListener(_onSystemFontsChange);
    _paintCache.dispose();
    super.dispose();
  }

  _ChordDataset get _currentData => switch (_dataset) {
    _DatasetPreset.trade => _tradeData,
    _DatasetPreset.circos => _circosData,
    _DatasetPreset.services => _servicesData,
  };

  d3.ChordComparator? _comparatorOf(_SortMode mode) => switch (mode) {
    _SortMode.none => null,
    _SortMode.descending => (a, b) => b - a,
    _SortMode.ascending => (a, b) => a - b,
  };

  int? get _activeGroup => _hoveredGroup ?? _pinnedGroup;

  int? _hitTestGroup(
    Offset localPosition,
    Size size,
    List<d3.ChordGroup> groups,
  ) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = math.min(size.width, size.height) * 0.38;
    final innerRadius = outerRadius - 22;
    final dx = localPosition.dx - center.dx;
    final dy = localPosition.dy - center.dy;
    final dist = math.sqrt(dx * dx + dy * dy);
    if (dist < innerRadius - 8 || dist > outerRadius + 24) return null;
    // Convert standard atan2 (0 at +x) to D3 angle (0 at -y, clockwise).
    var angle = math.atan2(dy, dx) + math.pi / 2;
    if (angle < 0) angle += math.pi * 2;
    for (final g in groups) {
      if (angle >= g.startAngle && angle <= g.endAngle) {
        return g.index;
      }
    }
    return null;
  }

  d3.Chords _layoutChords(_ChordDataset data) {
    final key = (
      _mode,
      _dataset,
      _groupSort,
      _subgroupSort,
      _sortChordsDesc,
      _padAngle,
    );
    if (key == _layoutKey) return _chords;
    final sw = Stopwatch()..start();
    final layout = switch (_mode) {
      _ChordMode.undirected => d3.chord(
        padAngle: _padAngle,
        sortGroups: _comparatorOf(_groupSort),
        sortSubgroups: _comparatorOf(_subgroupSort),
        sortChords: _sortChordsDesc ? (a, b) => b - a : null,
      ),
      _ChordMode.directed => d3.chordDirected(
        padAngle: _padAngle,
        sortGroups: _comparatorOf(_groupSort),
        sortSubgroups: _comparatorOf(_subgroupSort),
        sortChords: _sortChordsDesc ? (a, b) => b - a : null,
      ),
      _ChordMode.transpose => d3.chordTranspose(
        padAngle: _padAngle,
        sortGroups: _comparatorOf(_groupSort),
        sortSubgroups: _comparatorOf(_subgroupSort),
        sortChords: _sortChordsDesc ? (a, b) => b - a : null,
      ),
    };
    _chords = layout(data.matrix);
    sw.stop();
    _layoutKey = key;
    _layoutUs = sw.elapsedMicroseconds;
    return _chords;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final data = _currentData;
    final colors = _colors;
    final chords = _layoutChords(data);

    final active = _activeGroup;
    final safeActive = active != null && active < data.labels.length
        ? active
        : null;

    final elapsedUs = _layoutUs;
    final elapsedLabel = elapsedUs >= 1000
        ? '${(elapsedUs / 1000).toStringAsFixed(2)} ms'
        : '$elapsedUs µs';
    final activeLabel = safeActive == null
        ? null
        : '${data.labels[safeActive]}: '
              '${chords.groups[safeActive].value.round()} ${data.unit}';

    final linkLabel = _mode == _ChordMode.directed ? 'arrows' : 'chords';

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Circular Flow Diagrams & Directed Ribbons',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Fully statically typed native Dart port of d3-chord '
          'v${d3.d3ChordVersion}: chord, chordDirected, chordTranspose, '
          'ribbon, and ribbonArrow drawn directly to Flutter Canvas via '
          'UiPathContext and flutter_d3_shape_port arc.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: cs.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),

        // Controls card.
        RepaintBoundary(
          child: Card.outlined(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 12,
                    runSpacing: 10,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      SegmentedButton<_ChordMode>(
                        segments: [
                          for (final m in _ChordMode.values)
                            ButtonSegment<_ChordMode>(
                              value: m,
                              label: Text(m.label),
                            ),
                        ],
                        selected: <_ChordMode>{_mode},
                        onSelectionChanged: (s) =>
                            setState(() => _mode = s.first),
                      ),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final preset in _DatasetPreset.values)
                            ChoiceChip(
                              label: Text(preset.label),
                              selected: _dataset == preset,
                              onSelected: (_) => setState(() {
                                _dataset = preset;
                                _hoveredGroup = null;
                                _pinnedGroup = null;
                              }),
                            ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 24,
                    runSpacing: 10,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      SizedBox(
                        width: 240,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Pad angle: ${_padAngle.toStringAsFixed(3)} rad',
                              style: theme.textTheme.labelLarge,
                            ),
                            Slider(
                              value: _padAngle,
                              max: 0.15,
                              divisions: 30,
                              onChanged: (v) => setState(() => _padAngle = v),
                            ),
                          ],
                        ),
                      ),
                      if (_mode == _ChordMode.directed)
                        SizedBox(
                          width: 240,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Arrowhead radius: ${_headRadius.round()} px',
                                style: theme.textTheme.labelLarge,
                              ),
                              Slider(
                                value: _headRadius,
                                min: 4,
                                max: 24,
                                divisions: 20,
                                onChanged: (v) =>
                                    setState(() => _headRadius = v),
                              ),
                            ],
                          ),
                        ),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            'Group sort:',
                            style: theme.textTheme.labelMedium,
                          ),
                          for (final s in _SortMode.values)
                            ChoiceChip(
                              label: Text(s.label),
                              selected: _groupSort == s,
                              onSelected: (_) => setState(() => _groupSort = s),
                            ),
                        ],
                      ),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            'Subgroup sort:',
                            style: theme.textTheme.labelMedium,
                          ),
                          for (final s in _SortMode.values)
                            ChoiceChip(
                              label: Text(s.label),
                              selected: _subgroupSort == s,
                              onSelected: (_) =>
                                  setState(() => _subgroupSort = s),
                            ),
                          FilterChip(
                            label: const Text('Sort chords'),
                            selected: _sortChordsDesc,
                            onSelected: (v) =>
                                setState(() => _sortChordsDesc = v),
                          ),
                        ],
                      ),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text('Palette:', style: theme.textTheme.labelMedium),
                          for (final p in _ChordPalette.values)
                            ChoiceChip(
                              label: Text(p.label),
                              selected: _palette == p,
                              onSelected: (_) => setState(() {
                                _palette = p;
                                _colors = p.colors();
                              }),
                            ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Interactive chord canvas card.
        RepaintBoundary(
          child: Card.outlined(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 28,
                    child: Row(
                      children: [
                        Text(
                          '${chords.groups.length} groups · ${chords.length} '
                          '$linkLabel '
                          '· layout $elapsedLabel',
                          maxLines: 1,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: cs.primary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: safeActive != null
                              ? Align(
                                  alignment: Alignment.centerLeft,
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: cs.surfaceContainerHighest
                                          .withValues(alpha: 0.6),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: cs.outlineVariant,
                                      ),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          SizedBox(
                                            width: 10,
                                            height: 10,
                                            child: DecoratedBox(
                                              decoration: BoxDecoration(
                                                color:
                                                    colors[safeActive %
                                                        colors.length],
                                                shape: BoxShape.circle,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Flexible(
                                            child: Text(
                                              activeLabel!,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style:
                                                  theme.textTheme.labelMedium,
                                            ),
                                          ),
                                          if (_pinnedGroup != null) ...[
                                            const SizedBox(width: 4),
                                            GestureDetector(
                                              onTap: () => setState(() {
                                                _pinnedGroup = null;
                                                _hoveredGroup = null;
                                              }),
                                              child: Icon(
                                                Icons.close,
                                                size: 14,
                                                color: cs.onSurfaceVariant,
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ),
                                )
                              : Text(
                                  'Hover or tap any outer arc or legend chip '
                                  'to isolate its ribbons',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final side = math.min<double>(constraints.maxWidth, 500);
                      final canvasSize = Size(constraints.maxWidth, side);
                      return SizedBox(
                        width: canvasSize.width,
                        height: canvasSize.height,
                        child: MouseRegion(
                          onHover: (e) {
                            final hit = _hitTestGroup(
                              e.localPosition,
                              canvasSize,
                              chords.groups,
                            );
                            if (hit != _hoveredGroup) {
                              setState(() => _hoveredGroup = hit);
                            }
                          },
                          onExit: (_) {
                            if (_hoveredGroup != null) {
                              setState(() => _hoveredGroup = null);
                            }
                          },
                          child: GestureDetector(
                            onTapDown: (d) {
                              final hit = _hitTestGroup(
                                d.localPosition,
                                canvasSize,
                                chords.groups,
                              );
                              setState(() {
                                _pinnedGroup = hit == _pinnedGroup ? null : hit;
                              });
                            },
                            child: RepaintBoundary(
                              child: CustomPaint(
                                size: canvasSize,
                                painter: _ChordDiagramPainter(
                                  cache: _paintCache,
                                  fontGeneration: _fontGeneration,
                                  chords: chords,
                                  labels: data.labels,
                                  colors: colors,
                                  directed: _mode == _ChordMode.directed,
                                  headRadius: _headRadius,
                                  activeGroup: safeActive,
                                  textColor: cs.onSurface,
                                  surfaceColor: cs.surface,
                                  outlineColor: cs.outlineVariant,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      for (var i = 0; i < data.labels.length; ++i)
                        FilterChip(
                          showCheckmark: false,
                          avatar: CircleAvatar(
                            backgroundColor: colors[i % colors.length],
                          ),
                          label: Text(data.labels[i]),
                          selected: safeActive == i,
                          onSelected: (selected) => setState(() {
                            _pinnedGroup = selected ? i : null;
                            _hoveredGroup = null;
                          }),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The paths and the label layouts of [_ChordDiagramPainter], made again
/// only when their inputs change.
///
/// Each stroke and each line is a fill path of its outline (one quad for each
/// segment and one join polygon for each corner), kept here, so each paint
/// draws the same path objects and the renderer keeps their triangles.
final class _ChordPaintCache() {
  Object? _geometryKey;
  List<Path> ribbons = const [];

  /// The outline of the 0.8 px stroke of each ribbon.
  List<Path> ribbonStrokes = const [];
  List<Path> arcs = const [];

  /// The outlines of the 1.5 px strokes of all group arcs.
  Path arcStrokes = Path();

  /// The 1 px tick line of each group, as quads.
  Path ticks = Path();

  Object? _labelKey;
  List<TextPainter> labels = const [];

  /// Makes the ribbon and the group arc paths for [chords] at [size].
  void updateGeometry(
    d3.Chords chords,
    Size size,
    bool directed,
    double headRadius,
  ) {
    final key = (chords, size, directed, headRadius);
    if (key == _geometryKey) return;
    _geometryKey = key;

    final outerRadius = math.min(size.width, size.height) * 0.38;
    final innerRadius = math.max<double>(24, outerRadius - 22);
    final ribbonRadius = math.max<double>(16, innerRadius - 3);

    final ribGen = directed
        ? d3.ribbonArrow(
            sourceRadius: ribbonRadius,
            targetRadius: math.max<double>(12, ribbonRadius - 6),
            headRadius: headRadius,
            padAngle: 0.008,
          )
        : d3.ribbon(radius: ribbonRadius, padAngle: 0.004);
    ribbons = [for (final c in chords) ribGen.toUiPath(c)];
    final strokes = <Path>[];
    for (final c in chords) {
      final lines = _Polylines();
      ribGen.draw(c, lines);
      strokes.add(_strokeOutline(lines, 0.8));
    }
    ribbonStrokes = strokes;

    final groupArc =
        d3s.arc<d3.ChordGroup>(
            innerRadius: innerRadius,
            outerRadius: outerRadius,
            cornerRadius: 3,
          )
          ..startAngle = ((g) => g.startAngle)
          ..endAngle = ((g) => g.endAngle)
          ..padAngleConst(0);
    arcs = [for (final g in chords.groups) groupArc.toUiPath(g)];
    final arcLines = _Polylines();
    groupArc.context = arcLines;
    chords.groups.forEach(groupArc.call);
    groupArc.context = null;
    arcStrokes = _strokeOutline(arcLines, 1.5);

    final tickPath = Path();
    for (final g in chords.groups) {
      final midAngle = (g.startAngle + g.endAngle) / 2 - math.pi / 2;
      final cosA = math.cos(midAngle);
      final sinA = math.sin(midAngle);
      // The normal of the tick, half of its 1 px width long.
      final nx = -sinA * 0.5;
      final ny = cosA * 0.5;
      final x0 = outerRadius * cosA;
      final y0 = outerRadius * sinA;
      final x1 = (outerRadius + 6) * cosA;
      final y1 = (outerRadius + 6) * sinA;
      _addPolygon(tickPath, [
        Offset(x0 + nx, y0 + ny),
        Offset(x1 + nx, y1 + ny),
        Offset(x1 - nx, y1 - ny),
        Offset(x0 - nx, y0 - ny),
      ]);
    }
    ticks = tickPath;
  }

  /// Lays out the label of each group of [chords].
  void updateLabels(
    d3.Chords chords,
    List<String> labelTexts,
    Color textColor,
    int? activeGroup,
  ) {
    final key = (chords, labelTexts, textColor, activeGroup);
    if (key == _labelKey) return;
    _labelKey = key;
    for (final tp in labels) {
      tp.dispose();
    }
    labels = [
      for (final g in chords.groups)
        TextPainter(
          text: TextSpan(
            text: g.index < labelTexts.length
                ? labelTexts[g.index]
                : 'G${g.index}',
            style: TextStyle(
              color: textColor.withValues(
                alpha: activeGroup != null && activeGroup != g.index
                    ? 0.45
                    : 0.92,
              ),
              fontSize: 12,
              fontWeight: activeGroup == g.index
                  ? FontWeight.w700
                  : FontWeight.w500,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout(),
    ];
  }

  /// Releases the label layouts.
  void dispose() {
    for (final tp in labels) {
      tp.dispose();
    }
    labels = const [];
    _labelKey = null;
  }
}

/// The commands of a D3 generator as polylines: each curve and each arc is
/// cut into segments within 0.025 px of it, as the outline of a stroke needs.
///
/// The subpath rules are those of `UiPathContext`.
final class _Polylines() implements d3p.CanvasPath {
  static const double _tolerance = 0.025;
  static const double _epsilon = 1e-6;
  static const double _tau = 2 * math.pi;

  /// The points of each subpath, as x, y pairs.
  final List<List<double>> contours = [];

  /// Whether each subpath of [contours] is closed.
  final List<bool> closed = [];

  List<double>? _current;
  bool _hasPoint = false;
  double _x0 = 0;
  double _y0 = 0;
  double _x1 = 0;
  double _y1 = 0;

  void _start(double x, double y) {
    final c = <double>[x, y];
    _current = c;
    contours.add(c);
    closed.add(false);
    _x0 = _x1 = x;
    _y0 = _y1 = y;
    _hasPoint = true;
  }

  void _add(double x, double y) {
    // After a close, the next subpath starts at the current point.
    if (_current == null) _start(_x1, _y1);
    _current!
      ..add(x)
      ..add(y);
    _x1 = x;
    _y1 = y;
  }

  @override
  void moveTo(double x, double y) {
    if (!x.isFinite || !y.isFinite) return;
    _start(x, y);
  }

  @override
  void closePath() {
    if (!_hasPoint) return;
    if (_current != null) closed[closed.length - 1] = true;
    _current = null;
    _x1 = _x0;
    _y1 = _y0;
  }

  @override
  void lineTo(double x, double y) {
    if (!x.isFinite || !y.isFinite) return;
    if (!_hasPoint) {
      _start(x, y);
      return;
    }
    _add(x, y);
  }

  @override
  void quadraticCurveTo(double x1, double y1, double x, double y) {
    if (!x1.isFinite || !y1.isFinite || !x.isFinite || !y.isFinite) return;
    if (!_hasPoint) _start(x1, y1);
    final x0 = _x1;
    final y0 = _y1;
    final ddx = x0 - 2 * x1 + x;
    final ddy = y0 - 2 * y1 + y;
    final dd = math.sqrt(ddx * ddx + ddy * ddy);
    final n = math.max(1, math.sqrt(dd / (4 * _tolerance)).ceil());
    for (var k = 1; k <= n; ++k) {
      final t = k / n;
      final mt = 1 - t;
      _add(
        mt * mt * x0 + 2 * mt * t * x1 + t * t * x,
        mt * mt * y0 + 2 * mt * t * y1 + t * t * y,
      );
    }
  }

  @override
  void bezierCurveTo(
    double x1,
    double y1,
    double x2,
    double y2,
    double x,
    double y,
  ) {
    if (!x1.isFinite ||
        !y1.isFinite ||
        !x2.isFinite ||
        !y2.isFinite ||
        !x.isFinite ||
        !y.isFinite) {
      return;
    }
    if (!_hasPoint) _start(x1, y1);
    final x0 = _x1;
    final y0 = _y1;
    final ax = x0 - 2 * x1 + x2;
    final ay = y0 - 2 * y1 + y2;
    final bx = x1 - 2 * x2 + x;
    final by = y1 - 2 * y2 + y;
    final dd = math.max(
      math.sqrt(ax * ax + ay * ay),
      math.sqrt(bx * bx + by * by),
    );
    final n = math.max(1, math.sqrt(3 * dd / (4 * _tolerance)).ceil());
    for (var k = 1; k <= n; ++k) {
      final t = k / n;
      final mt = 1 - t;
      final a = mt * mt * mt;
      final b = 3 * mt * mt * t;
      final c = 3 * mt * t * t;
      final d = t * t * t;
      _add(a * x0 + b * x1 + c * x2 + d * x, a * y0 + b * y1 + c * y2 + d * y);
    }
  }

  @override
  void arcTo(double x1, double y1, double x2, double y2, double r) =>
      throw UnsupportedError('arcTo is not used by the chord generators');

  @override
  void arc(
    double x,
    double y,
    double r,
    double a0,
    double a1, [
    bool ccw = false,
  ]) {
    if (!x.isFinite ||
        !y.isFinite ||
        !r.isFinite ||
        !a0.isFinite ||
        !a1.isFinite) {
      return;
    }
    if (r < 0) throw RangeError.value(r, 'r', 'negative radius: $r');
    final x0 = x + r * math.cos(a0);
    final y0 = y + r * math.sin(a0);
    if (!_hasPoint) {
      _start(x0, y0);
    } else if ((_x1 - x0).abs() > _epsilon || (_y1 - y0).abs() > _epsilon) {
      _add(x0, y0);
    }
    if (r == 0) return;
    var da = ccw ? a0 - a1 : a1 - a0;
    if (da < 0) da = da.remainder(_tau) + _tau;
    if (da > _tau - _epsilon) {
      da = _tau;
    } else if (!(da > _epsilon)) {
      return;
    }
    final cosStep = 1 - _tolerance / r;
    final step = cosStep <= -1 ? math.pi : 2 * math.acos(cosStep);
    final n = math.max(1, (da / step).ceil());
    final sweep = ccw ? -da : da;
    for (var k = 1; k <= n; ++k) {
      final a = a0 + sweep * k / n;
      _add(x + r * math.cos(a), y + r * math.sin(a));
    }
  }

  @override
  void rect(double x, double y, double w, double h) {
    if (!x.isFinite || !y.isFinite || !w.isFinite || !h.isFinite) return;
    _start(x, y);
    _add(x + w, y);
    _add(x + w, y + h);
    _add(x, y + h);
    closePath();
  }
}

/// Adds [points] to [path] as a closed polygon with a positive area, so the
/// polygons of one path add up under the nonzero rule.
void _addPolygon(Path path, List<Offset> points) {
  var area = 0.0;
  for (var i = 0; i < points.length; ++i) {
    final p = points[i];
    final q = points[(i + 1) % points.length];
    area += p.dx * q.dy - q.dx * p.dy;
  }
  if (area.abs() < 1e-12) return;
  path.addPolygon(area < 0 ? points.reversed.toList() : points, true);
}

/// The fill path of the outline of a stroke of [width] along [lines]: a quad
/// for each segment and a miter join (bevel beyond the miter limit 4 of the
/// canvas) at each corner, with butt caps.
Path _strokeOutline(_Polylines lines, double width) {
  final path = Path();
  final h = width / 2;
  for (var ci = 0; ci < lines.contours.length; ++ci) {
    final raw = lines.contours[ci];
    final isClosed = lines.closed[ci];
    final xs = <double>[];
    final ys = <double>[];
    for (var i = 0; i < raw.length; i += 2) {
      final x = raw[i];
      final y = raw[i + 1];
      if (xs.isNotEmpty &&
          (x - xs.last).abs() < 1e-9 &&
          (y - ys.last).abs() < 1e-9) {
        continue;
      }
      xs.add(x);
      ys.add(y);
    }
    if (isClosed &&
        xs.length > 1 &&
        (xs.last - xs.first).abs() < 1e-9 &&
        (ys.last - ys.first).abs() < 1e-9) {
      xs.removeLast();
      ys.removeLast();
    }
    final n = xs.length;
    if (n < 2) continue;
    final segments = isClosed ? n : n - 1;
    final ux = Float64List(segments);
    final uy = Float64List(segments);
    for (var s = 0; s < segments; ++s) {
      final e = (s + 1) % n;
      final dx = xs[e] - xs[s];
      final dy = ys[e] - ys[s];
      final len = math.sqrt(dx * dx + dy * dy);
      ux[s] = dx / len;
      uy[s] = dy / len;
      final nx = -uy[s] * h;
      final ny = ux[s] * h;
      _addPolygon(path, [
        Offset(xs[s] + nx, ys[s] + ny),
        Offset(xs[e] + nx, ys[e] + ny),
        Offset(xs[e] - nx, ys[e] - ny),
        Offset(xs[s] - nx, ys[s] - ny),
      ]);
    }
    final first = isClosed ? 0 : 1;
    final last = isClosed ? n - 1 : n - 2;
    for (var v = first; v <= last; ++v) {
      final a = (v - 1 + segments) % segments;
      final b = v % segments;
      final cross = ux[a] * uy[b] - uy[a] * ux[b];
      final dot = ux[a] * ux[b] + uy[a] * uy[b];
      // Below a turn of 0.1 rad, the gap of the join is under 0.04 px wide:
      // the quads alone give the pixels of the stroke.
      if (cross.abs() < 0.1 && dot > 0) continue;
      // The outer side of the corner is the side away from the turn.
      final side = cross > 0 ? -1.0 : 1.0;
      final o1x = -uy[a] * side;
      final o1y = ux[a] * side;
      final o2x = -uy[b] * side;
      final o2y = ux[b] * side;
      final vx = xs[v];
      final vy = ys[v];
      final p1 = Offset(vx + o1x * h, vy + o1y * h);
      final p2 = Offset(vx + o2x * h, vy + o2y * h);
      if (1 + dot < 0.125) {
        _addPolygon(path, [Offset(vx, vy), p1, p2]);
      } else {
        final k = h / (1 + dot);
        _addPolygon(path, [
          Offset(vx, vy),
          p1,
          Offset(vx + (o1x + o2x) * k, vy + (o1y + o2y) * k),
          p2,
        ]);
      }
    }
  }
  return path;
}

final class _ChordDiagramPainter({
  required final _ChordPaintCache cache,
  required final int fontGeneration,
  required final d3.Chords chords,
  required final List<String> labels,
  required final List<Color> colors,
  required final bool directed,
  required final double headRadius,
  required final int? activeGroup,
  required final Color textColor,
  required final Color surfaceColor,
  required final Color outlineColor,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = math.min(size.width, size.height) * 0.38;

    cache
      ..updateGeometry(chords, size, directed, headRadius)
      ..updateLabels(chords, labels, textColor, activeGroup);

    canvas
      ..save()
      ..translate(center.dx, center.dy);

    // 1. Draw the ribbons (cached UiPathContext paths). The stroke of each
    // ribbon is the cached fill path of its outline, drawn right after the
    // fill of the ribbon, in the order of the chords.
    final fillPaint = Paint()..style = PaintingStyle.fill;

    final ribbons = cache.ribbons;
    final ribbonStrokes = cache.ribbonStrokes;
    var ci = 0;
    for (final c in chords) {
      final isHighlighted =
          activeGroup == null ||
          c.source.index == activeGroup ||
          c.target.index == activeGroup;
      final baseColor = colors[c.source.index % colors.length];
      final fillColor = baseColor.withValues(
        alpha: activeGroup == null ? 0.62 : (isHighlighted ? 0.82 : 0.08),
      );
      final strokeColor = baseColor.withValues(
        alpha: activeGroup == null ? 0.85 : (isHighlighted ? 0.95 : 0.12),
      );

      canvas
        ..drawPath(ribbons[ci], fillPaint..color = fillColor)
        ..drawPath(ribbonStrokes[ci], fillPaint..color = strokeColor);
      ci++;
    }

    // 2. Draw the outer group arcs (cached flutter_d3_shape_port arc paths).
    // The arcs do not overlap each other, so all fills come first, then the
    // outlines of all arc strokes in one fill path of the opaque surface
    // color, then the tick lines of all groups in one fill path.
    final groups = chords.groups;
    for (var gi = 0; gi < groups.length; ++gi) {
      final g = groups[gi];
      final isDimmed = activeGroup != null && activeGroup != g.index;
      final baseColor = colors[g.index % colors.length];
      fillPaint.color = baseColor.withValues(alpha: isDimmed ? 0.28 : 0.95);
      canvas.drawPath(cache.arcs[gi], fillPaint);
    }
    canvas
      ..drawPath(cache.arcStrokes, fillPaint..color = surfaceColor)
      ..drawPath(cache.ticks, fillPaint..color = outlineColor);

    // 3. Draw each group label outside the outer ring.
    for (var gi = 0; gi < groups.length; ++gi) {
      final g = groups[gi];
      final midAngle = (g.startAngle + g.endAngle) / 2 - math.pi / 2;
      final cosA = math.cos(midAngle);
      final sinA = math.sin(midAngle);
      final tp = cache.labels[gi];
      final labelR = outerRadius + 10;
      final lx = labelR * cosA;
      final ly = labelR * sinA;
      final onLeft = cosA < -0.15;
      final centered = cosA.abs() <= 0.15;
      final dx = onLeft ? lx - tp.width : (centered ? lx - tp.width / 2 : lx);
      final dy = ly - tp.height / 2;
      tp.paint(canvas, Offset(dx, dy));
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ChordDiagramPainter oldDelegate) =>
      oldDelegate.fontGeneration != fontGeneration ||
      oldDelegate.chords != chords ||
      oldDelegate.labels != labels ||
      oldDelegate.directed != directed ||
      oldDelegate.headRadius != headRadius ||
      oldDelegate.activeGroup != activeGroup ||
      oldDelegate.colors != colors ||
      oldDelegate.textColor != textColor ||
      oldDelegate.surfaceColor != surfaceColor ||
      oldDelegate.outlineColor != outlineColor;
}
