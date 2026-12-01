// Original code, not ported from D3: Tangled tree visualization (@nitaku/tangled-tree-visualization-ii).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:material_ui/material_ui.dart';

final class const _DagSpec(
  final String id, {
  final List<String> parents = const [],
});

/// Layered multi-parent genealogy modeled after
/// `@nitaku/tangled-tree-visualization-ii`.
const List<List<_DagSpec>> _tangledLevels = [
  [_DagSpec('Chaos'), _DagSpec('Gaea'), _DagSpec('Tartarus')],
  [
    _DagSpec('Erebus', parents: ['Chaos']),
    _DagSpec('Nyx', parents: ['Chaos']),
    _DagSpec('Uranus', parents: ['Gaea']),
    _DagSpec('Pontus', parents: ['Gaea']),
    _DagSpec('Typhon', parents: ['Gaea', 'Tartarus']),
  ],
  [
    _DagSpec('Aether', parents: ['Erebus', 'Nyx']),
    _DagSpec('Hemera', parents: ['Erebus', 'Nyx']),
    _DagSpec('Cronus', parents: ['Gaea', 'Uranus']),
    _DagSpec('Rhea', parents: ['Gaea', 'Uranus']),
    _DagSpec('Oceanus', parents: ['Gaea', 'Uranus']),
    _DagSpec('Tethys', parents: ['Gaea', 'Uranus']),
    _DagSpec('Nereus', parents: ['Gaea', 'Pontus']),
  ],
  [
    _DagSpec('Zeus', parents: ['Cronus', 'Rhea']),
    _DagSpec('Hera', parents: ['Cronus', 'Rhea']),
    _DagSpec('Poseidon', parents: ['Cronus', 'Rhea']),
    _DagSpec('Hades', parents: ['Cronus', 'Rhea']),
    _DagSpec('Doris', parents: ['Oceanus', 'Tethys']),
    _DagSpec('Metis', parents: ['Oceanus', 'Tethys']),
    _DagSpec('Thetis', parents: ['Nereus', 'Doris']),
  ],
  [
    _DagSpec('Athena', parents: ['Zeus', 'Metis']),
    _DagSpec('Ares', parents: ['Zeus', 'Hera']),
    _DagSpec('Hephaestus', parents: ['Zeus', 'Hera']),
    _DagSpec('Triton', parents: ['Poseidon', 'Doris']),
    _DagSpec('Achilles', parents: ['Thetis']),
    _DagSpec('Persephone', parents: ['Zeus', 'Hades']),
  ],
  [
    _DagSpec('Eros', parents: ['Ares', 'Athena']),
    _DagSpec('Harmonia', parents: ['Ares', 'Hephaestus']),
    _DagSpec('Neoptolemus', parents: ['Achilles']),
    _DagSpec('Melinoe', parents: ['Zeus', 'Persephone']),
  ],
];

final class _LayoutNode(
  final String id,
  final int level,
  final List<String> parentIds,
) {
  double x = 0;
  double y = 0;
  final List<_LayoutNode> parents = [];
  final List<_LayoutNode> children = [];
  final List<_Bundle> outBundles = [];
  _Bundle? inBundle;
}

final class _Bundle(
  final String key,
  final int level,
  final int colorIndex,
  final List<_LayoutNode> parents,
) {
  final List<_LayoutNode> children = [];
  double laneX = 0;
}

final class _TangledLayout(
  final List<List<_LayoutNode>> levels,
  final List<_LayoutNode> nodes,
  final Map<String, _LayoutNode> byId,
  final List<_Bundle> bundles,
);

_TangledLayout _computeTangledLayout(Size size, {required bool compact}) {
  final levels = <List<_LayoutNode>>[];
  final allNodes = <_LayoutNode>[];
  final byId = <String, _LayoutNode>{};

  for (var l = 0; l < _tangledLevels.length; l++) {
    final row = <_LayoutNode>[];
    for (final spec in _tangledLevels[l]) {
      final node = _LayoutNode(spec.id, l, spec.parents);
      row.add(node);
      allNodes.add(node);
      byId[spec.id] = node;
    }
    levels.add(row);
  }

  for (final node in allNodes) {
    for (final pid in node.parentIds) {
      final parent = byId[pid];
      if (parent != null) {
        node.parents.add(parent);
        parent.children.add(node);
      }
    }
  }

  // Group children by exact parent-set signature into colored bundles.
  final bundles = <_Bundle>[];
  final bundlesByLevel = List<List<_Bundle>>.generate(
    levels.length,
    (_) => <_Bundle>[],
  );
  var bundleColorIdx = 0;

  for (var l = 1; l < levels.length; l++) {
    final map = <String, _Bundle>{};
    for (final node in levels[l]) {
      if (node.parents.isEmpty) continue;
      final sortedIds = node.parents.map((p) => p.id).toList()..sort();
      final key = '$l:${sortedIds.join('+')}';
      final bundle = map.putIfAbsent(key, () {
        final b = _Bundle(key, l, bundleColorIdx++, List.of(node.parents));
        bundles.add(b);
        bundlesByLevel[l].add(b);
        for (final p in node.parents) {
          p.outBundles.add(b);
        }
        return b;
      });
      bundle.children.add(node);
      node.inBundle = bundle;
    }
  }

  final padLeft = compact ? 10.0 : 28.0;
  final padRight = compact ? 14.0 : 96.0;
  final padTop = compact ? 10.0 : 34.0;
  final padBottom = compact ? 10.0 : 26.0;

  final innerW = math.max<double>(40, size.width - padLeft - padRight);
  final innerH = math.max<double>(40, size.height - padTop - padBottom);
  final colStep = levels.length > 1 ? innerW / (levels.length - 1) : innerW;

  // Assign x per level and vertical y coordinates with bundle-aware spacing.
  for (var l = 0; l < levels.length; l++) {
    final row = levels[l];
    final x = padLeft + l * colStep;
    final weights = <double>[];
    var totalWeight = 0.0;
    for (var i = 0; i < row.length; i++) {
      if (i == 0) {
        weights.add(0);
      } else {
        final sameBundle =
            row[i].inBundle != null && row[i].inBundle == row[i - 1].inBundle;
        totalWeight += sameBundle ? 0.78 : 1.28;
        weights.add(totalWeight);
      }
    }
    final span = math.max<double>(1, totalWeight);
    final usableH = row.length <= 1 ? 0.0 : innerH * 0.86;
    final topOffset = padTop + (innerH - usableH) * 0.5;
    for (var i = 0; i < row.length; i++) {
      row[i]
        ..x = x
        ..y = row.length == 1
            ? padTop + innerH * 0.5
            : topOffset + (weights[i] / span) * usableH;
    }
  }

  // Stagger vertical trunk lanes cleanly between consecutive levels.
  for (var l = 1; l < levels.length; l++) {
    final lvlBundles = bundlesByLevel[l];
    final xPrev = padLeft + (l - 1) * colStep;
    final xCurr = padLeft + l * colStep;
    final channelStart = xPrev + colStep * 0.34;
    final channelEnd = xCurr - colStep * 0.22;
    final count = lvlBundles.length;
    for (var i = 0; i < count; i++) {
      final t = count <= 1 ? 0.5 : i / (count - 1);
      lvlBundles[i].laneX = channelStart + (channelEnd - channelStart) * t;
    }
  }

  return _TangledLayout(levels, allNodes, byId, bundles);
}

Path _buildOrthogonalRoundedPath({
  required Offset start,
  required Offset end,
  required double laneX,
  required double maxCorner,
}) {
  final path = Path()..moveTo(start.dx, start.dy);
  final dy = end.dy - start.dy;
  if (dy.abs() < 1.0) {
    path.lineTo(end.dx, end.dy);
    return path;
  }

  final dx1 = (laneX - start.dx).abs();
  final dx2 = (end.dx - laneX).abs();
  final c1 = math.min(maxCorner, math.min(dx1 * 0.48, dy.abs() * 0.48));
  final c2 = math.min(maxCorner, math.min(dx2 * 0.48, dy.abs() * 0.48));
  final signY = dy > 0 ? 1.0 : -1.0;

  path
    ..lineTo(laneX - c1, start.dy)
    ..quadraticBezierTo(laneX, start.dy, laneX, start.dy + signY * c1)
    ..lineTo(laneX, end.dy - signY * c2)
    ..quadraticBezierTo(laneX, end.dy, laneX + c2, end.dy)
    ..lineTo(end.dx, end.dy);
  return path;
}

/// Adds the orthogonal connector of [_buildOrthogonalRoundedPath] to [path]
/// with straight 45° corners in place of the curved ones, for a small
/// thumbnail.
void _addOrthogonalChamferedPath(
  Path path, {
  required Offset start,
  required Offset end,
  required double laneX,
  required double maxCorner,
}) {
  path.moveTo(start.dx, start.dy);
  final dy = end.dy - start.dy;
  if (dy.abs() < 1.0) {
    path.lineTo(end.dx, end.dy);
    return;
  }

  final dx1 = (laneX - start.dx).abs();
  final dx2 = (end.dx - laneX).abs();
  final c1 = math.min(maxCorner, math.min(dx1 * 0.48, dy.abs() * 0.48));
  final c2 = math.min(maxCorner, math.min(dx2 * 0.48, dy.abs() * 0.48));
  final signY = dy > 0 ? 1.0 : -1.0;

  path
    ..lineTo(laneX - c1, start.dy)
    ..lineTo(laneX, start.dy + signY * c1)
    ..lineTo(laneX, end.dy - signY * c2)
    ..lineTo(laneX + c2, end.dy)
    ..lineTo(end.dx, end.dy);
}

double _distanceToOrthogonalLink({
  required Offset p,
  required Offset start,
  required Offset end,
  required double laneX,
}) {
  final d1 = _distPointToSegment(p, start, Offset(laneX, start.dy));
  final d2 = _distPointToSegment(
    p,
    Offset(laneX, start.dy),
    Offset(laneX, end.dy),
  );
  final d3 = _distPointToSegment(p, Offset(laneX, end.dy), end);
  return math.min(d1, math.min(d2, d3));
}

double _distPointToSegment(Offset p, Offset a, Offset b) {
  final ab = b - a;
  final len2 = ab.dx * ab.dx + ab.dy * ab.dy;
  if (len2 <= 1e-6) return (p - a).distance;
  final t = (((p.dx - a.dx) * ab.dx + (p.dy - a.dy) * ab.dy) / len2).clamp(
    0.0,
    1.0,
  );
  final proj = Offset(a.dx + ab.dx * t, a.dy + ab.dy * t);
  return (p - proj).distance;
}

enum _TangledPalette(final String label) {
  tableau10('Tableau 10'),
  dark2('Dark 2'),
}

enum _TangledHighlightMode(final String label) {
  lineage('Full lineage'),
  bundle('Direct bundle'),
}

/// Live miniature thumbnail for the Tangled tree gallery card.
class const TangledTreeThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [TangledTreeThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _TangledTreeThumbnailPainter(
        casingColor: scheme.surfaceContainerLowest,
        nodeColor: scheme.onSurface,
      ),
    );
  }
}

class _TangledTreeThumbnailPainter({
  required final Color casingColor,
  required final Color nodeColor,
}) extends CustomPainter {
  static final List<Color> _palette = schemeTableau10.toUiColors();
  static Size? _cachedSize;
  static (List<(int, Path)>, Path) _paths = (const [], Path());

  /// One connector path per bundle (with its color index) and one path of
  /// all node bars, for [size].
  static (List<(int, Path)>, Path) _pathsFor(Size size) {
    if (size == _cachedSize) return _paths;
    final layout = _computeTangledLayout(size, compact: true);
    final bundles = <(int, Path)>[];
    for (final bundle in layout.bundles) {
      final path = Path();
      for (final parent in bundle.parents) {
        for (final child in bundle.children) {
          _addOrthogonalChamferedPath(
            path,
            start: Offset(parent.x + 2, parent.y),
            end: Offset(child.x - 2, child.y),
            laneX: bundle.laneX,
            maxCorner: 6,
          );
        }
      }
      bundles.add((bundle.colorIndex, path));
    }
    final bars = Path();
    for (final node in layout.nodes) {
      bars
        ..moveTo(node.x - 2.5, node.y)
        ..lineTo(node.x + 2.5, node.y);
    }
    _cachedSize = size;
    return _paths = (bundles, bars);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final (bundles, bars) = _pathsFor(size);
    final casingPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 3.2
      ..color = casingColor;
    final linkPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.6;

    // One casing and one colored stroke per bundle, in bundle order.
    for (final (colorIndex, path) in bundles) {
      linkPaint.color = _palette[colorIndex % _palette.length].withValues(
        alpha: 0.88,
      );
      canvas
        ..drawPath(path, casingPaint)
        ..drawPath(path, linkPaint);
    }

    canvas.drawPath(
      bars,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = nodeColor
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _TangledTreeThumbnailPainter oldDelegate) =>
      casingColor != oldDelegate.casingColor ||
      nodeColor != oldDelegate.nodeColor;
}

final class const _TangledHover({
  final String? nodeId,
  final String? bundleKey,
});

/// Interactive Tangled tree visualization
/// (`@nitaku/tangled-tree-visualization-ii`).
class const TangledTreePage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [TangledTreePage].
  this;

  @override
  State<TangledTreePage> createState() => _TangledTreePageState();
}

class _TangledTreePageState() extends State<TangledTreePage> {
  _TangledPalette _paletteMode = _TangledPalette.tableau10;
  _TangledHighlightMode _highlightMode = _TangledHighlightMode.lineage;
  final ValueNotifier<_TangledHover?> _hover = ValueNotifier<_TangledHover?>(
    null,
  );
  final ValueNotifier<String?> _readoutText = ValueNotifier<String?>(null);
  final ValueNotifier<String?> _readoutSub = ValueNotifier<String?>(null);

  @override
  void dispose() {
    _hover.dispose();
    _readoutText.dispose();
    _readoutSub.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final palette = switch (_paletteMode) {
      _TangledPalette.tableau10 => schemeTableau10.toUiColors(),
      _TangledPalette.dark2 => schemeDark2.toUiColors(),
    };

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 500,
      controls: Wrap(
        spacing: 10,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'Highlight',
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          for (final mode in _TangledHighlightMode.values)
            ChoiceChip(
              label: Text(mode.label),
              selected: _highlightMode == mode,
              onSelected: (_) => setState(() => _highlightMode = mode),
            ),
          const SizedBox(width: 4),
          Text(
            'Bundle colors',
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          for (final mode in _TangledPalette.values)
            ChoiceChip(
              label: Text(mode.label),
              selected: _paletteMode == mode,
              onSelected: (_) => setState(() => _paletteMode = mode),
            ),
        ],
      ),
      readout: ValueListenableBuilder<_TangledHover?>(
        valueListenable: _hover,
        builder: (context, hovered, _) {
          final main = _readoutText.value;
          if (hovered == null || main == null) {
            return Text(
              'Hover or tap any node or colored bundle connector to inspect '
              'multi-parent ancestry and descendants.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            );
          }
          final sub = _readoutSub.value ?? '';
          return Wrap(
            spacing: 12,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                main,
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              Text(
                sub,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          );
        },
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          final layout = _computeTangledLayout(size, compact: false);

          void hitTest(Offset local) {
            // 1. Check node pills and labels first.
            _LayoutNode? bestNode;
            var bestNodeDist = 26.0;
            for (final node in layout.nodes) {
              final pillRect = Rect.fromLTWH(node.x - 10, node.y - 12, 84, 24);
              if (pillRect.contains(local)) {
                final d = (Offset(node.x, node.y) - local).distance;
                if (d < bestNodeDist + 40) {
                  bestNodeDist = d;
                  bestNode = node;
                }
              }
            }

            if (bestNode != null) {
              final parents = bestNode.parents.isEmpty
                  ? 'Root'
                  : bestNode.parents.map((p) => p.id).join(' + ');
              final children = bestNode.children.isEmpty
                  ? 'Leaf'
                  : bestNode.children.map((c) => c.id).join(', ');
              _readoutText.value = '${bestNode.id} (Gen ${bestNode.level + 1})';
              _readoutSub.value = 'Parents: $parents · Children: $children';
              _hover.value = _TangledHover(nodeId: bestNode.id);
              return;
            }

            // 2. Otherwise hit-test orthogonal bundle connectors.
            _Bundle? bestBundle;
            var bestLinkDist = 11.0;
            for (final bundle in layout.bundles) {
              for (final p in bundle.parents) {
                for (final c in bundle.children) {
                  final d = _distanceToOrthogonalLink(
                    p: local,
                    start: Offset(p.x + 8, p.y),
                    end: Offset(c.x - 8, c.y),
                    laneX: bundle.laneX,
                  );
                  if (d < bestLinkDist) {
                    bestLinkDist = d;
                    bestBundle = bundle;
                  }
                }
              }
            }

            if (bestBundle != null) {
              final pNames = bestBundle.parents.map((p) => p.id).join(' + ');
              final cNames = bestBundle.children.map((c) => c.id).join(', ');
              _readoutText.value =
                  'Bundle (Gen ${bestBundle.level} → '
                  '${bestBundle.level + 1})';
              _readoutSub.value = '$pNames  →  $cNames';
              _hover.value = _TangledHover(bundleKey: bestBundle.key);
              return;
            }

            _hover.value = null;
            _readoutText.value = null;
            _readoutSub.value = null;
          }

          return MouseRegion(
            onHover: (e) => hitTest(e.localPosition),
            onExit: (_) {
              _hover.value = null;
              _readoutText.value = null;
              _readoutSub.value = null;
            },
            child: GestureDetector(
              onTapDown: (d) => hitTest(d.localPosition),
              child: CustomPaint(
                size: size,
                painter: _TangledTreePainter(
                  layout: layout,
                  palette: palette,
                  highlightMode: _highlightMode,
                  hover: _hover,
                  colorScheme: scheme,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Multi-parent layered DAG layout inspired by '
          '@nitaku/tangled-tree-visualization-ii with rounded orthogonal '
          'bundle routing and flutter_d3_scale_chromatic_port palettes.',
    );
  }
}

class _TangledTreePainter({
  required final _TangledLayout layout,
  required final List<Color> palette,
  required final _TangledHighlightMode highlightMode,
  required final ValueNotifier<_TangledHover?> hover,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  this : super(repaint: hover);

  @override
  void paint(Canvas canvas, Size size) {
    final hovered = hover.value;
    final activeNodes = <String>{};
    final activeBundles = <String>{};

    if (hovered != null) {
      if (hovered.bundleKey case final bKey?) {
        activeBundles.add(bKey);
        for (final b in layout.bundles) {
          if (b.key == bKey) {
            for (final p in b.parents) {
              activeNodes.add(p.id);
            }
            for (final c in b.children) {
              activeNodes.add(c.id);
            }
          }
        }
      } else if (hovered.nodeId case final nId?) {
        final focus = layout.byId[nId];
        if (focus != null) {
          activeNodes.add(focus.id);
          if (highlightMode == _TangledHighlightMode.bundle) {
            if (focus.inBundle case final inB?) {
              activeBundles.add(inB.key);
              for (final p in inB.parents) {
                activeNodes.add(p.id);
              }
              for (final c in inB.children) {
                activeNodes.add(c.id);
              }
            }
            for (final outB in focus.outBundles) {
              activeBundles.add(outB.key);
              for (final p in outB.parents) {
                activeNodes.add(p.id);
              }
              for (final c in outB.children) {
                activeNodes.add(c.id);
              }
            }
          } else {
            // Walk all ancestors and descendants.
            final ancQueue = <_LayoutNode>[focus];
            while (ancQueue.isNotEmpty) {
              final cur = ancQueue.removeLast();
              if (cur.inBundle case final inB?) {
                activeBundles.add(inB.key);
              }
              for (final p in cur.parents) {
                if (activeNodes.add(p.id)) {
                  ancQueue.add(p);
                }
              }
            }
            final descQueue = <_LayoutNode>[focus];
            while (descQueue.isNotEmpty) {
              final cur = descQueue.removeLast();
              for (final c in cur.children) {
                if (c.inBundle case final inB?) {
                  activeBundles.add(inB.key);
                }
                if (activeNodes.add(c.id)) {
                  descQueue.add(c);
                }
              }
            }
          }
        }
      }
    }

    // Draw subtle generation column headers.
    for (var l = 0; l < layout.levels.length; l++) {
      final colX = layout.levels[l].first.x;
      TextPainter(
          text: TextSpan(
            text: 'GEN ${l + 1}',
            style: TextStyle(
              color: colorScheme.onSurfaceVariant.withValues(alpha: 0.65),
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
            ),
          ),
          textDirection: TextDirection.ltr,
        )
        ..layout()
        ..paint(canvas, Offset(colX - 8, 8));
    }

    final casingPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..color = colorScheme.surfaceContainerLowest;
    final linkPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // Draw dimmed bundles first, then highlighted bundles on top.
    void drawBundle(_Bundle bundle, {required bool emphasized}) {
      final baseColor = palette[bundle.colorIndex % palette.length];
      final strokeW = emphasized && hovered != null ? 3.2 : 2.1;
      casingPaint.strokeWidth = strokeW + 3.4;
      linkPaint
        ..strokeWidth = strokeW
        ..color = hovered == null
            ? baseColor.withValues(alpha: 0.85)
            : emphasized
            ? baseColor
            : baseColor.withValues(alpha: 0.16);

      for (final parent in bundle.parents) {
        for (final child in bundle.children) {
          final isLinkActive =
              hovered == null ||
              (activeNodes.contains(parent.id) &&
                  activeNodes.contains(child.id));
          if (emphasized != isLinkActive && hovered != null) continue;
          final path = _buildOrthogonalRoundedPath(
            start: Offset(parent.x + 8, parent.y),
            end: Offset(child.x - 8, child.y),
            laneX: bundle.laneX,
            maxCorner: 14,
          );
          if (hovered == null || emphasized) {
            canvas.drawPath(path, casingPaint);
          }
          canvas.drawPath(path, linkPaint);
        }
      }
    }

    if (hovered != null) {
      for (final b in layout.bundles) {
        drawBundle(b, emphasized: false);
      }
      for (final b in layout.bundles) {
        if (activeBundles.contains(b.key)) {
          drawBundle(b, emphasized: true);
        }
      }
    } else {
      for (final b in layout.bundles) {
        drawBundle(b, emphasized: true);
      }
    }

    // Draw node bars and labels.
    final barCasing = Paint()
      ..color = colorScheme.surfaceContainerLowest
      ..strokeWidth = 8.5
      ..strokeCap = StrokeCap.round;
    final barPaint = Paint()
      ..strokeWidth = 4.6
      ..strokeCap = StrokeCap.round;

    for (final node in layout.nodes) {
      final isFocused = hovered?.nodeId == node.id;
      final isActive = hovered == null || activeNodes.contains(node.id);
      final accent = node.inBundle != null
          ? palette[node.inBundle!.colorIndex % palette.length]
          : colorScheme.onSurface;

      barPaint.color = isFocused
          ? colorScheme.primary
          : isActive
          ? (hovered != null ? accent : colorScheme.onSurface)
          : colorScheme.onSurfaceVariant.withValues(alpha: 0.25);

      final a = Offset(node.x - 6, node.y);
      final b = Offset(node.x + 6, node.y);
      canvas
        ..drawLine(a, b, barCasing)
        ..drawLine(a, b, barPaint);

      final labelTp = TextPainter(
        text: TextSpan(
          text: node.id,
          style: TextStyle(
            color: isFocused
                ? colorScheme.primary
                : isActive
                ? colorScheme.onSurface
                : colorScheme.onSurfaceVariant.withValues(alpha: 0.30),
            fontSize: isFocused ? 11.5 : 10.5,
            fontWeight: isFocused || (hovered != null && isActive)
                ? FontWeight.w700
                : FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout();

      final labelOffset = Offset(node.x + 11, node.y - labelTp.height / 2);
      // Soft label halo so text stays legible over passing connectors.
      if (isActive) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(
              labelOffset.dx - 2,
              labelOffset.dy - 1,
              labelTp.width + 4,
              labelTp.height + 2,
            ),
            const Radius.circular(3),
          ),
          Paint()
            ..color = colorScheme.surfaceContainerLowest.withValues(
              alpha: 0.88,
            ),
        );
      }
      labelTp.paint(canvas, labelOffset);
    }
  }

  @override
  bool shouldRepaint(covariant _TangledTreePainter oldDelegate) =>
      layout != oldDelegate.layout ||
      highlightMode != oldDelegate.highlightMode ||
      colorScheme != oldDelegate.colorScheme;
}
