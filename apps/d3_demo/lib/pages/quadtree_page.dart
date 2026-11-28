// Original code, not ported from D3: flutter_d3_quadtree_port interactive demo.

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_d3_quadtree_port/flutter_d3_quadtree_port.dart' as d3;
import 'package:material_ui/material_ui.dart';

enum _PointDistribution(final String label) {
  clustered('Clustered'),
  uniform('Uniform'),
  spiral('Spiral'),
  ring('Ring'),
}

/// Interactive showcase of `flutter_d3_quadtree_port`: live 2D quadtree
/// subdivision grid over 500–5,000 points, hover/tap nearest-neighbor `find`
/// with configurable search radius, and drag-to-select rectangular range query
/// using `visit` with pruned-quadrant highlighting.
class const QuadtreeDemoPage({super.key}) extends StatefulWidget {
  /// Creates the `d3-quadtree` demo page.
  this;

  @override
  State<QuadtreeDemoPage> createState() => _QuadtreeDemoPageState();
}

class _QuadtreeDemoPageState() extends State<QuadtreeDemoPage> {
  static const double _worldSize = 1000;

  _PointDistribution _distribution = _PointDistribution.clustered;
  int _pointCount = 1200;
  int _seed = 11;
  double _searchRadius = 110;
  bool _unboundedRadius = false;
  bool _showGrid = true;

  Offset? _dragStart;

  late List<(double, double)> _points = _generatePoints(
    _distribution,
    _pointCount,
    _seed,
  );
  late d3.Quadtree<(double, double)> _tree = _buildTree(_points);
  late _TreeSummary _summary = _summarizeTree(_tree);

  // Query state in world coordinates [0..1000]. A hover or a drag changes
  // these notifiers only: the page does not rebuild, and only the painters
  // and the stat pills that read them repaint.
  late final ValueNotifier<_CursorQuery> _cursorQuery = ValueNotifier(
    _queryNearest((510, 480)),
  );
  late final ValueNotifier<_RangeQuery> _rangeQuery = ValueNotifier(
    _queryRange(const Rect.fromLTRB(260, 260, 620, 580)),
  );

  @override
  void dispose() {
    _cursorQuery.dispose();
    _rangeQuery.dispose();
    super.dispose();
  }

  /// Nearest-neighbor query via quadtree.find.
  _CursorQuery _queryNearest((double, double) cursor) {
    final radius = _unboundedRadius ? null : _searchRadius;
    final nearest = _tree.find(cursor.$1, cursor.$2, radius);
    final distance = nearest == null
        ? null
        : math.sqrt(
            math.pow(nearest.$1 - cursor.$1, 2) +
                math.pow(nearest.$2 - cursor.$2, 2),
          );
    return (cursor: cursor, nearest: nearest, distance: distance);
  }

  /// Rectangular range query via quadtree.visit with pruning telemetry.
  _RangeQuery _queryRange(Rect selection) {
    final rx0 = selection.left;
    final ry0 = selection.top;
    final rx1 = selection.right;
    final ry1 = selection.bottom;
    final selectedPoints = <(double, double)>[];
    final visitedQuads = <Rect>[];
    final prunedQuads = <Rect>[];

    _tree.visit((node, x0, y0, x1, y1) {
      final outside = x0 >= rx1 || y0 >= ry1 || x1 < rx0 || y1 < ry0;
      if (outside) {
        prunedQuads.add(Rect.fromLTRB(x0, y0, x1, y1));
        return true;
      }
      visitedQuads.add(Rect.fromLTRB(x0, y0, x1, y1));
      if (node is d3.QuadtreeLeafNode<(double, double)>) {
        d3.QuadtreeLeafNode<(double, double)>? leaf = node;
        while (leaf != null) {
          final (px, py) = leaf.data;
          if (px >= rx0 && px < rx1 && py >= ry0 && py < ry1) {
            selectedPoints.add(leaf.data);
          }
          leaf = leaf.next;
        }
      }
      return false;
    });
    return (
      selection: selection,
      selectedPoints: selectedPoints,
      visitedQuads: visitedQuads,
      prunedQuads: prunedQuads,
    );
  }

  void _moveCursor((double, double) cursor) {
    if (cursor == _cursorQuery.value.cursor) return;
    _cursorQuery.value = _queryNearest(cursor);
  }

  void _moveSelection(Rect selection) {
    if (selection == _rangeQuery.value.selection) return;
    _rangeQuery.value = _queryRange(selection);
  }

  void _setRadius({double? radius, bool? unbounded}) {
    setState(() {
      if (radius != null) _searchRadius = radius;
      if (unbounded != null) _unboundedRadius = unbounded;
    });
    _cursorQuery.value = _queryNearest(_cursorQuery.value.cursor);
  }

  static List<(double, double)> _generatePoints(
    _PointDistribution dist,
    int count,
    int seed,
  ) {
    final rng = math.Random(seed * 7919 + dist.index * 131 + count);
    double gaussian() {
      final u1 = math.max(1e-9, rng.nextDouble());
      final u2 = rng.nextDouble();
      return math.sqrt(-2.0 * math.log(u1)) * math.cos(2.0 * math.pi * u2);
    }

    double clampWorld(double v) => v.clamp(12.0, _worldSize - 12.0);

    const centers = <(double, double)>[
      (230, 250),
      (740, 240),
      (500, 510),
      (280, 760),
      (750, 740),
    ];

    return List<(double, double)>.generate(count, (i) {
      return switch (dist) {
        _PointDistribution.clustered => () {
          final (cx, cy) = centers[i % centers.length];
          return (
            clampWorld(cx + gaussian() * 78.0),
            clampWorld(cy + gaussian() * 78.0),
          );
        }(),
        _PointDistribution.uniform => (
          12.0 + rng.nextDouble() * (_worldSize - 24.0),
          12.0 + rng.nextDouble() * (_worldSize - 24.0),
        ),
        _PointDistribution.spiral => () {
          final t = i / count;
          final angle = t * math.pi * 10.0 + (i.isEven ? 0.0 : math.pi);
          final radius = 30.0 + t * 430.0 + gaussian() * 22.0;
          return (
            clampWorld(500.0 + math.cos(angle) * radius),
            clampWorld(500.0 + math.sin(angle) * radius),
          );
        }(),
        _PointDistribution.ring => () {
          final angle = rng.nextDouble() * math.pi * 2.0;
          final r = (i % 5 == 0 ? 150.0 : 340.0) + gaussian() * 34.0;
          return (
            clampWorld(500.0 + math.cos(angle) * r),
            clampWorld(500.0 + math.sin(angle) * r),
          );
        }(),
      };
    }, growable: false);
  }

  static d3.Quadtree<(double, double)> _buildTree(List<(double, double)> pts) =>
      d3.quadtree()
        ..setExtent(((0, 0), (_worldSize, _worldSize)))
        ..addAll(pts);

  static _TreeSummary _summarizeTree(d3.Quadtree<(double, double)> tree) {
    var internal = 0;
    var leaves = 0;
    final rects = <Rect>[];
    tree.visit((node, x0, y0, x1, y1) {
      rects.add(Rect.fromLTRB(x0, y0, x1, y1));
      switch (node) {
        case d3.QuadtreeInternalNode<(double, double)>():
          ++internal;
        case d3.QuadtreeLeafNode<(double, double)>():
          ++leaves;
      }
      return false;
    });
    return _TreeSummary(
      totalNodes: internal + leaves,
      internalNodes: internal,
      leafNodes: leaves,
      allRects: rects,
    );
  }

  void _rebuild({_PointDistribution? distribution, int? count, int? seed}) {
    setState(() {
      if (distribution != null) _distribution = distribution;
      if (count != null) _pointCount = count;
      if (seed != null) _seed = seed;
      _points = _generatePoints(_distribution, _pointCount, _seed);
      _tree = _buildTree(_points);
      _summary = _summarizeTree(_tree);
    });
    _cursorQuery.value = _queryNearest(_cursorQuery.value.cursor);
    _rangeQuery.value = _queryRange(_rangeQuery.value.selection);
  }

  (double, double) _toWorld(Offset local, Size size) => (
    (local.dx / size.width * _worldSize).clamp(0.0, _worldSize),
    (local.dy / size.height * _worldSize).clamp(0.0, _worldSize),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final radius = _unboundedRadius ? null : _searchRadius;
    final totalNodes = _summary.totalNodes;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          '2D Spatial Subdivision, Nearest-Neighbor & Pruned Range Queries',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Pure Dart, fully statically typed port of d3-quadtree '
          'v${d3.d3QuadtreeVersion}: sealed QuadtreeNode<T> hierarchy, '
          'nearest-neighbor find(x, y, radius), and pruned pre-order visit. '
          'Hover or tap to query nearest point; drag to sweep a range box.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: cs.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),

        // Controls card
        RepaintBoundary(
          child: Card.outlined(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final dist in _PointDistribution.values)
                              ChoiceChip(
                                label: Text(dist.label),
                                selected: _distribution == dist,
                                onSelected: (_) => _rebuild(distribution: dist),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton.tonalIcon(
                        onPressed: () => _rebuild(seed: _seed + 1),
                        icon: const Icon(Icons.refresh, size: 18),
                        label: const Text('Resample'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 20,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      SizedBox(
                        width: 280,
                        child: Row(
                          children: [
                            Text('Points: $_pointCount'),
                            Expanded(
                              child: Slider(
                                value: _pointCount.toDouble(),
                                min: 500,
                                max: 5000,
                                divisions: 18,
                                label: '$_pointCount',
                                onChanged: (v) =>
                                    _rebuild(count: (v / 250).round() * 250),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        width: 290,
                        child: Row(
                          children: [
                            Text(
                              _unboundedRadius
                                  ? 'Radius: ∞'
                                  : 'Radius: ${_searchRadius.round()}',
                            ),
                            Expanded(
                              child: Slider(
                                value: _searchRadius,
                                min: 20,
                                max: 250,
                                divisions: 46,
                                label: '${_searchRadius.round()}',
                                onChanged: _unboundedRadius
                                    ? null
                                    : (v) => _setRadius(radius: v),
                              ),
                            ),
                          ],
                        ),
                      ),
                      FilterChip(
                        label: const Text('Unbounded radius'),
                        selected: _unboundedRadius,
                        onSelected: (v) => _setRadius(unbounded: v),
                      ),
                      FilterChip(
                        label: const Text('Subdivision grid'),
                        selected: _showGrid,
                        onSelected: (v) => setState(() => _showGrid = v),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Interactive Canvas Card
        RepaintBoundary(
          child: Card.outlined(
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LayoutBuilder(
                  builder: (context, constraints) {
                    final canvasWidth = constraints.maxWidth;
                    final canvasHeight = math.min<double>(
                      520,
                      canvasWidth * 0.68,
                    );
                    final canvasSize = Size(canvasWidth, canvasHeight);
                    return MouseRegion(
                      cursor: SystemMouseCursors.precise,
                      onHover: (event) => _moveCursor(
                        _toWorld(event.localPosition, canvasSize),
                      ),
                      child: GestureDetector(
                        onTapDown: (details) => _moveCursor(
                          _toWorld(details.localPosition, canvasSize),
                        ),
                        onPanStart: (details) {
                          final (wx, wy) = _toWorld(
                            details.localPosition,
                            canvasSize,
                          );
                          final start = _dragStart = Offset(wx, wy);
                          _moveCursor((wx, wy));
                          _moveSelection(Rect.fromPoints(start, start));
                        },
                        onPanUpdate: (details) {
                          final (wx, wy) = _toWorld(
                            details.localPosition,
                            canvasSize,
                          );
                          final start = _dragStart ?? Offset(wx, wy);
                          _moveCursor((wx, wy));
                          _moveSelection(
                            Rect.fromPoints(start, Offset(wx, wy)),
                          );
                        },
                        onPanEnd: (_) => _dragStart = null,
                        // Three layers, each with its own picture: the range
                        // query shading under the grid, the static grid and
                        // points, and the cursor overlay. A hover records
                        // only the overlay; a scroll records none.
                        child: SizedBox(
                          width: canvasWidth,
                          height: canvasHeight,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              RepaintBoundary(
                                child: CustomPaint(
                                  painter: _QuadRangePainter(
                                    worldSize: _worldSize,
                                    range: _rangeQuery,
                                    colorScheme: cs,
                                  ),
                                ),
                              ),
                              RepaintBoundary(
                                child: CustomPaint(
                                  painter: _QuadtreePainter(
                                    worldSize: _worldSize,
                                    points: _points,
                                    allQuads: _summary.allRects,
                                    showGrid: _showGrid,
                                    colorScheme: cs,
                                  ),
                                ),
                              ),
                              RepaintBoundary(
                                child: CustomPaint(
                                  painter: _QuadQueryPainter(
                                    worldSize: _worldSize,
                                    dotRadius: _dotRadius(_points.length),
                                    cursor: _cursorQuery,
                                    range: _rangeQuery,
                                    radius: radius,
                                    colorScheme: cs,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Wrap(
                    spacing: 20,
                    runSpacing: 8,
                    children: [
                      _StatPill(
                        label: 'Tree nodes',
                        value:
                            '$totalNodes (${_summary.internalNodes} branch, '
                            '${_summary.leafNodes} leaf)',
                      ),
                      ValueListenableBuilder(
                        valueListenable: _cursorQuery,
                        builder: (context, query, _) {
                          final nearest = query.nearest;
                          final distance = query.distance;
                          return _StatPill(
                            label: 'Nearest find',
                            value: nearest == null
                                ? 'none within radius ${_searchRadius.round()}'
                                : '(${nearest.$1.toStringAsFixed(1)}, '
                                      '${nearest.$2.toStringAsFixed(1)}) · '
                                      'd = ${distance!.toStringAsFixed(1)}',
                          );
                        },
                      ),
                      ValueListenableBuilder(
                        valueListenable: _rangeQuery,
                        builder: (context, query, _) {
                          final visited = query.visitedQuads.length;
                          final pruned = query.prunedQuads.length;
                          final skippedNodes = math.max(
                            0,
                            totalNodes - (visited + pruned),
                          );
                          final skippedPct = totalNodes > 0
                              ? skippedNodes * 100.0 / totalNodes
                              : 0.0;
                          return _StatPill(
                            label: 'Range visit',
                            value:
                                '${query.selectedPoints.length} pts · '
                                '$visited visited · '
                                '$pruned pruned '
                                '(${skippedPct.toStringAsFixed(1)}% tree '
                                'skipped)',
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

final class _TreeSummary({
  required final int totalNodes,
  required final int internalNodes,
  required final int leafNodes,
  required final List<Rect> allRects,
});

class const _StatPill({
  required final String label,
  required final String value,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$label: ',
          style: theme.textTheme.labelMedium?.copyWith(
            color: cs.onSurfaceVariant,
          ),
        ),
        Text(
          value,
          style: theme.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

/// The result of the nearest-neighbor query at the cursor.
typedef _CursorQuery = ({
  (double, double) cursor,
  (double, double)? nearest,
  double? distance,
});

/// The result of the range query of the selection box.
typedef _RangeQuery = ({
  Rect selection,
  List<(double, double)> selectedPoints,
  List<Rect> visitedQuads,
  List<Rect> prunedQuads,
});

double _dotRadius(int pointCount) => pointCount > 2500 ? 1.8 : 2.4;

/// Puts the quadrants into a few paths, in canvas coordinates, so that one
/// draw of a path paints the same pixels as one draw of each of its
/// quadrants. A quadrant goes into the first path where its footprint keeps
/// one clear pixel from the footprint of each other quadrant: then no pixel
/// gets the coverage of two quadrants of one path, and each quadrant blends
/// on its own, as with one `drawRect` each. The footprint of a stroke
/// ([rings]) is the four edges, else the whole box; [reach] is the half
/// stroke width.
List<Path> _quadPaths(
  List<Rect> quads,
  double sx,
  double sy, {
  required double reach,
  required bool rings,
}) {
  const cell = 16.0;
  final margin = reach + 1;
  final paths = <Path>[];
  final groups = <Map<int, List<Rect>>>[];
  Iterable<int> keysOf(Rect part) sync* {
    final x1 = (part.right / cell).floor();
    final y1 = (part.bottom / cell).floor();
    for (var x = (part.left / cell).floor(); x <= x1; x++) {
      for (var y = (part.top / cell).floor(); y <= y1; y++) {
        yield x * 65536 + y;
      }
    }
  }

  for (final q in quads) {
    final r = Rect.fromLTRB(
      q.left * sx,
      q.top * sy,
      q.right * sx,
      q.bottom * sy,
    );
    final parts = rings
        ? [
            Rect.fromLTRB(r.left, r.top, r.right, r.top).inflate(margin),
            Rect.fromLTRB(r.left, r.bottom, r.right, r.bottom).inflate(margin),
            Rect.fromLTRB(r.left, r.top, r.left, r.bottom).inflate(margin),
            Rect.fromLTRB(r.right, r.top, r.right, r.bottom).inflate(margin),
          ]
        : [r.inflate(margin)];
    var g = 0;
    search:
    for (; g < groups.length; g++) {
      final buckets = groups[g];
      for (final part in parts) {
        for (final key in keysOf(part)) {
          for (final other in buckets[key] ?? const <Rect>[]) {
            if (part.overlaps(other)) continue search;
          }
        }
      }
      break;
    }
    if (g == groups.length) {
      paths.add(Path());
      groups.add({});
    }
    paths[g].addRect(r);
    final buckets = groups[g];
    for (final part in parts) {
      for (final key in keysOf(part)) {
        (buckets[key] ??= []).add(part);
      }
    }
  }
  return paths;
}

/// The points in canvas coordinates, for one `drawRawPoints` call.
Float32List _pointList(List<(double, double)> points, double sx, double sy) {
  final list = Float32List(points.length * 2);
  var i = 0;
  for (final (px, py) in points) {
    list[i++] = px * sx;
    list[i++] = py * sy;
  }
  return list;
}

/// A paint that draws each point of `PointMode.points` as a disc of [radius],
/// the same disc as a `drawCircle` with that radius.
Paint _dotPaint(Color color, double radius) => Paint()
  ..color = color
  ..strokeWidth = radius * 2
  ..strokeCap = StrokeCap.round;

/// Paints the background and the quadrants of the range query (layer 1).
class _QuadRangePainter({
  required final double worldSize,
  required final ValueNotifier<_RangeQuery> range,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  this : super(repaint: range);

  late final Paint _background = Paint()
    ..color = colorScheme.surfaceContainerLowest;
  late final Paint _prunedFill = Paint()
    ..color = colorScheme.error.withValues(alpha: 0.06)
    ..style = PaintingStyle.fill;
  late final Paint _prunedStroke = Paint()
    ..color = colorScheme.error.withValues(alpha: 0.24)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 0.8;
  late final Paint _visitedFill = Paint()
    ..color = colorScheme.primary.withValues(alpha: 0.05)
    ..style = PaintingStyle.fill;

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / worldSize;
    final sy = size.height / worldSize;
    final query = range.value;
    final selection = query.selection;

    // 1. Background
    canvas.drawRect(Offset.zero & size, _background);

    // 2. Pruned quadrants shaded softly (subtrees skipped by visit). The fill
    // and the stroke have one color with two alphas, so the order of their
    // draws does not change a pixel.
    if (selection.width > 1 && selection.height > 1) {
      for (final path in _quadPaths(
        query.prunedQuads,
        sx,
        sy,
        reach: 0.4,
        rings: false,
      )) {
        canvas
          ..drawPath(path, _prunedFill)
          ..drawPath(path, _prunedStroke);
      }

      // 3. Visited quadrants intersecting the selection box.
      for (final path in _quadPaths(
        query.visitedQuads,
        sx,
        sy,
        reach: 0,
        rings: false,
      )) {
        canvas.drawPath(path, _visitedFill);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _QuadRangePainter oldDelegate) =>
      oldDelegate.worldSize != worldSize ||
      !identical(oldDelegate.range, range) ||
      oldDelegate.colorScheme != colorScheme;
}

/// Paints the subdivision grid and all points (layer 2). Its inputs change
/// only with the tree, the grid toggle and the theme.
class _QuadtreePainter({
  required final double worldSize,
  required final List<(double, double)> points,
  required final List<Rect> allQuads,
  required final bool showGrid,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / worldSize;
    final sy = size.height / worldSize;

    // 4. Full subdivision grid overlay.
    if (showGrid) {
      final gridPaint = Paint()
        ..color = colorScheme.outlineVariant.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.7;
      for (final path in _quadPaths(
        allQuads,
        sx,
        sy,
        reach: 0.35,
        rings: true,
      )) {
        canvas.drawPath(path, gridPaint);
      }
    }

    // 5. All points (muted). Each point is its own disc, as a drawCircle.
    canvas.drawRawPoints(
      PointMode.points,
      _pointList(points, sx, sy),
      _dotPaint(
        colorScheme.onSurfaceVariant.withValues(alpha: 0.45),
        _dotRadius(points.length),
      ),
    );
  }

  @override
  bool shouldRepaint(covariant _QuadtreePainter oldDelegate) =>
      oldDelegate.worldSize != worldSize ||
      !identical(oldDelegate.points, points) ||
      !identical(oldDelegate.allQuads, allQuads) ||
      oldDelegate.showGrid != showGrid ||
      oldDelegate.colorScheme != colorScheme;
}

/// Paints the selected points, the selection box and the nearest-neighbor
/// query at the cursor (layer 3).
class _QuadQueryPainter({
  required final double worldSize,
  required final double dotRadius,
  required final ValueNotifier<_CursorQuery> cursor,
  required final ValueNotifier<_RangeQuery> range,
  required final double? radius,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  this : super(repaint: Listenable.merge([cursor, range]));

  late final Paint _selDot = _dotPaint(colorScheme.primary, dotRadius + 0.9);
  late final Paint _selFill = Paint()
    ..color = colorScheme.primary.withValues(alpha: 0.10)
    ..style = PaintingStyle.fill;
  late final Paint _selStroke = Paint()
    ..color = colorScheme.primary
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.8;
  late final Paint _radiusFill = Paint()
    ..color = colorScheme.tertiary.withValues(alpha: 0.10)
    ..style = PaintingStyle.fill;
  late final Paint _radiusStroke = Paint()
    ..color = colorScheme.tertiary.withValues(alpha: 0.75)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.5;
  late final Paint _connector = Paint()
    ..color = colorScheme.tertiary
    ..strokeWidth = 1.8;
  late final Paint _hitHalo = Paint()
    ..color = colorScheme.tertiary.withValues(alpha: 0.25)
    ..style = PaintingStyle.fill;
  late final Paint _hitDot = Paint()..color = colorScheme.tertiary;
  late final Paint _crossPaint = Paint()
    ..color = colorScheme.tertiary
    ..strokeWidth = 1.4;
  final Float32List _cross = Float32List(8);

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / worldSize;
    final sy = size.height / worldSize;
    final rangeQuery = range.value;
    final selection = rangeQuery.selection;
    final cursorQuery = cursor.value;

    // 5. Selected range points (bright). Each point is its own disc.
    canvas.drawRawPoints(
      PointMode.points,
      _pointList(rangeQuery.selectedPoints, sx, sy),
      _selDot,
    );

    // 6. Drag-selection range rectangle.
    if (selection.width > 1 && selection.height > 1) {
      final selRect = Rect.fromLTRB(
        selection.left * sx,
        selection.top * sy,
        selection.right * sx,
        selection.bottom * sy,
      );
      canvas
        ..drawRect(selRect, _selFill)
        ..drawRect(selRect, _selStroke);
    }

    // 7. Nearest-neighbor search radius circle & connector.
    final cx = cursorQuery.cursor.$1 * sx;
    final cy = cursorQuery.cursor.$2 * sy;
    final cursorOffset = Offset(cx, cy);
    final r = radius;
    if (r != null) {
      final oval = Rect.fromCenter(
        center: cursorOffset,
        width: r * 2 * sx,
        height: r * 2 * sy,
      );
      canvas
        ..drawOval(oval, _radiusFill)
        ..drawOval(oval, _radiusStroke);
    }

    final hit = cursorQuery.nearest;
    if (hit != null) {
      final hitOffset = Offset(hit.$1 * sx, hit.$2 * sy);
      canvas
        ..drawLine(cursorOffset, hitOffset, _connector)
        ..drawCircle(hitOffset, 7, _hitHalo)
        ..drawCircle(hitOffset, 4.5, _hitDot);
    }

    // Cursor crosshair: two segments of `PointMode.lines`, each drawn on its
    // own, as two drawLine calls.
    _cross
      ..[0] = cx - 6
      ..[1] = cy
      ..[2] = cx + 6
      ..[3] = cy
      ..[4] = cx
      ..[5] = cy - 6
      ..[6] = cx
      ..[7] = cy + 6;
    canvas.drawRawPoints(PointMode.lines, _cross, _crossPaint);
  }

  @override
  bool shouldRepaint(covariant _QuadQueryPainter oldDelegate) =>
      oldDelegate.worldSize != worldSize ||
      oldDelegate.dotRadius != dotRadius ||
      !identical(oldDelegate.cursor, cursor) ||
      !identical(oldDelegate.range, range) ||
      oldDelegate.radius != radius ||
      oldDelegate.colorScheme != colorScheme;
}
