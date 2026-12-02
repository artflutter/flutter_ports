// Original code, not ported from D3: Radial cluster dendrogram (@d3/radial-cluster/2).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_hierarchy_port/flutter_d3_hierarchy_port.dart';
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:flutter_d3_shape_port/flutter_d3_shape_port.dart';
import 'package:material_ui/material_ui.dart';

final class const _DendroNode(
  final String name, {
  final List<_DendroNode> children = const [],
});

const _DendroNode _dendroTree = _DendroNode(
  'd3',
  children: [
    _DendroNode(
      'scales',
      children: [
        _DendroNode(
          'continuous',
          children: [
            _DendroNode('linear'),
            _DendroNode('log'),
            _DendroNode('pow'),
            _DendroNode('sqrt'),
            _DendroNode('symlog'),
            _DendroNode('time'),
          ],
        ),
        _DendroNode(
          'discrete',
          children: [
            _DendroNode('ordinal'),
            _DendroNode('band'),
            _DendroNode('point'),
            _DendroNode('quantize'),
            _DendroNode('quantile'),
            _DendroNode('threshold'),
          ],
        ),
      ],
    ),
    _DendroNode(
      'shapes',
      children: [
        _DendroNode(
          'generators',
          children: [
            _DendroNode('arc'),
            _DendroNode('pie'),
            _DendroNode('line'),
            _DendroNode('area'),
            _DendroNode('stack'),
            _DendroNode('linkRadial'),
          ],
        ),
        _DendroNode(
          'curves',
          children: [
            _DendroNode('basis'),
            _DendroNode('bumpX'),
            _DendroNode('cardinal'),
            _DendroNode('catmullRom'),
            _DendroNode('monotoneX'),
            _DendroNode('natural'),
            _DendroNode('step'),
          ],
        ),
      ],
    ),
    _DendroNode(
      'hierarchy',
      children: [
        _DendroNode('cluster'),
        _DendroNode('tree'),
        _DendroNode('treemap'),
        _DendroNode('partition'),
        _DendroNode('pack'),
        _DendroNode('stratify'),
      ],
    ),
    _DendroNode(
      'geo',
      children: [
        _DendroNode(
          'projections',
          children: [
            _DendroNode('mercator'),
            _DendroNode('orthographic'),
            _DendroNode('equalEarth'),
            _DendroNode('naturalEarth1'),
            _DendroNode('albersUsa'),
            _DendroNode('stereographic'),
          ],
        ),
        _DendroNode(
          'geometry',
          children: [
            _DendroNode('geoPath'),
            _DendroNode('graticule'),
            _DendroNode('stream'),
            _DendroNode('clipExtent'),
          ],
        ),
      ],
    ),
    _DendroNode(
      'force',
      children: [
        _DendroNode('simulation'),
        _DendroNode('forceLink'),
        _DendroNode('forceManyBody'),
        _DendroNode('forceCollide'),
        _DendroNode('forceCenter'),
        _DendroNode('forceRadial'),
      ],
    ),
    _DendroNode(
      'color',
      children: [
        _DendroNode('rgb'),
        _DendroNode('hsl'),
        _DendroNode('lab'),
        _DendroNode('hcl'),
        _DendroNode('cubehelix'),
        _DendroNode('interpolate'),
      ],
    ),
    _DendroNode(
      'interaction',
      children: [
        _DendroNode('zoom'),
        _DendroNode('brush'),
        _DendroNode('drag'),
        _DendroNode('dispatch'),
        _DendroNode('transition'),
      ],
    ),
  ],
);

enum _RadialSeparationMode(final String label) {
  weighted('Radial (1 / depth)'),
  uniform('Uniform'),
}

enum _RadialSortMode(final String label) {
  alphabetical('A–Z'),
  branchSize('Branch size'),
}

HierarchyPointNode<_DendroNode> _computeRadialCluster({
  required double radius,
  required _RadialSeparationMode separationMode,
  required _RadialSortMode sortMode,
}) {
  final root = hierarchy<_DendroNode>(
    _dendroTree,
    (d) => d.children.isEmpty ? null : d.children,
  );
  if (sortMode == _RadialSortMode.alphabetical) {
    root.sort((a, b) => a.data.name.compareTo(b.data.name));
  } else {
    root
      ..count()
      ..sort((a, b) {
        final cmp = (b.value ?? 0).compareTo(a.value ?? 0);
        return cmp != 0 ? cmp : a.data.name.compareTo(b.data.name);
      });
  }

  final layout = cluster<_DendroNode>(
    size: (2 * math.pi, math.max<double>(1, radius)),
    separation: switch (separationMode) {
      _RadialSeparationMode.weighted =>
        (a, b) =>
            (identical(a.parent, b.parent) ? 1.0 : 2.0) /
            math.max<int>(1, a.depth),
      _RadialSeparationMode.uniform => (
        a,
        b,
      ) => identical(a.parent, b.parent) ? 1.0 : 1.6,
    },
  );
  return layout(root);
}

int _cladeIndex(HierarchyNode<_DendroNode> node) {
  var cur = node;
  while (cur.depth > 1 && cur.parent != null) {
    cur = cur.parent!;
  }
  final siblings = cur.parent?.children;
  if (siblings == null) return 0;
  final idx = siblings.indexOf(cur);
  return idx < 0 ? 0 : idx;
}

Offset _polarToCartesian(double angle, double radius) {
  final a = angle - math.pi / 2;
  return Offset(radius * math.cos(a), radius * math.sin(a));
}

/// Adds the `linkRadial` curve from `(a0, r0)` to `(a1, r1)` (angle, radius)
/// to [path] as [segments] straight pieces, for a small thumbnail.
void _addRadialLinkPolyline(
  Path path,
  double a0,
  double r0,
  double a1,
  double r1, {
  int segments = 6,
}) {
  final c0 = math.cos(a0 - math.pi / 2);
  final s0 = math.sin(a0 - math.pi / 2);
  final c1 = math.cos(a1 - math.pi / 2);
  final s1 = math.sin(a1 - math.pi / 2);
  final m = (r0 + r1) / 2;
  path.moveTo(r0 * c0, r0 * s0);
  for (var k = 1; k <= segments; k++) {
    final t = k / segments;
    final u = 1 - t;
    final b0 = u * u * u;
    final b1 = 3 * u * u * t;
    final b2 = 3 * u * t * t;
    final b3 = t * t * t;
    path.lineTo(
      b0 * r0 * c0 + b1 * m * c0 + b2 * m * c1 + b3 * r1 * c1,
      b0 * r0 * s0 + b1 * m * s0 + b2 * m * s1 + b3 * r1 * s1,
    );
  }
}

String _nodeKey(HierarchyNode<_DendroNode> node) =>
    node.ancestors().reversed.map((n) => n.data.name).join(' / ');

/// Live miniature thumbnail for the Radial cluster dendrogram gallery card.
class const RadialDendrogramThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [RadialDendrogramThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _RadialDendrogramThumbnailPainter(
        linkColor: scheme.outlineVariant,
        devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
      ),
    );
  }
}

class _RadialDendrogramThumbnailPainter({
  required final Color linkColor,
  required final double devicePixelRatio,
}) extends CustomPainter {
  static final List<Color> _palette = schemeTableau10.toUiColors();
  static Size? _cachedSize;
  static (Map<Color, Path>, Map<Color, Path>) _paths = (const {}, const {});

  /// The links (one path per clade color, straight pieces in place of the
  /// curves) and the leaf dots (one path per color) for [size].
  static (Map<Color, Path>, Map<Color, Path>) _pathsFor(Size size) {
    if (size == _cachedSize) return _paths;
    final radius = math.min(size.width, size.height) * 0.41;
    final root = _computeRadialCluster(
      radius: radius,
      separationMode: _RadialSeparationMode.weighted,
      sortMode: _RadialSortMode.alphabetical,
    );
    final links = <Color, Path>{};
    for (final link in root.links()) {
      final color = _palette[_cladeIndex(link.target) % _palette.length]
          .withValues(alpha: 0.55);
      _addRadialLinkPolyline(
        links[color] ??= Path(),
        link.source.x,
        link.source.y,
        link.target.x,
        link.target.y,
      );
    }
    final dots = <Color, Path>{};
    for (final leaf in root.leaves()) {
      final color = _palette[_cladeIndex(leaf) % _palette.length];
      (dots[color] ??= Path()).addOval(
        Rect.fromCircle(center: _polarToCartesian(leaf.x, leaf.y), radius: 2.1),
      );
    }
    _cachedSize = size;
    return _paths = (links, dots);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final (links, dots) = _pathsFor(size);
    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2);

    // A hairline is the cheapest stroke on the web renderer; the alpha keeps
    // the ink of the old 0.9 logical px links.
    final linkPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0;
    final inkScale = 0.9 * devicePixelRatio;
    for (final MapEntry(key: color, value: path) in links.entries) {
      linkPaint.color = color.withValues(
        alpha: (color.a * inkScale).clamp(0.0, 1.0),
      );
      canvas.drawPath(path, linkPaint);
    }

    final dotPaint = Paint()..style = PaintingStyle.fill;
    for (final MapEntry(key: color, value: path) in dots.entries) {
      dotPaint.color = color;
      canvas.drawPath(path, dotPaint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _RadialDendrogramThumbnailPainter oldDelegate) =>
      devicePixelRatio != oldDelegate.devicePixelRatio;
}

/// Interactive Radial cluster dendrogram (`@d3/radial-cluster/2`).
class const RadialDendrogramPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [RadialDendrogramPage].
  this;

  @override
  State<RadialDendrogramPage> createState() => _RadialDendrogramPageState();
}

class _RadialDendrogramPageState() extends State<RadialDendrogramPage> {
  _RadialSeparationMode _separationMode = _RadialSeparationMode.weighted;
  _RadialSortMode _sortMode = _RadialSortMode.alphabetical;
  final ValueNotifier<String?> _hoveredKey = ValueNotifier<String?>(null);
  final ValueNotifier<String?> _hoveredClade = ValueNotifier<String?>(null);
  final ValueNotifier<int?> _hoveredDepth = ValueNotifier<int?>(null);

  @override
  void dispose() {
    _hoveredKey.dispose();
    _hoveredClade.dispose();
    _hoveredDepth.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final palette = schemeTableau10.toUiColors();

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 540,
      controls: Wrap(
        spacing: 12,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'Separation',
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          for (final mode in _RadialSeparationMode.values)
            ChoiceChip(
              label: Text(mode.label),
              selected: _separationMode == mode,
              onSelected: (_) => setState(() => _separationMode = mode),
            ),
          const SizedBox(width: 4),
          Text(
            'Order',
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          for (final mode in _RadialSortMode.values)
            ChoiceChip(
              label: Text(mode.label),
              selected: _sortMode == mode,
              onSelected: (_) => setState(() => _sortMode = mode),
            ),
        ],
      ),
      readout: ValueListenableBuilder<String?>(
        valueListenable: _hoveredKey,
        builder: (context, path, _) {
          if (path == null) {
            return Text(
              'Hover or tap any radial node or leaf label to trace its '
              'ancestor branch back to the root.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            );
          }
          final clade = _hoveredClade.value ?? 'd3';
          final depth = _hoveredDepth.value ?? 0;
          return Wrap(
            spacing: 12,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                path.replaceAll(' / ', ' › '),
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'clade: $clade · depth $depth',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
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
          final outerR = math.max<double>(
            60,
            math.min(size.width, size.height) * 0.5 - 92,
          );
          final root = _computeRadialCluster(
            radius: outerR,
            separationMode: _separationMode,
            sortMode: _sortMode,
          );
          final nodes = root.descendants();
          final center = Offset(size.width / 2, size.height / 2);

          void hitTest(Offset local) {
            final p = local - center;
            final dist = p.distance;
            var angle = math.atan2(p.dy, p.dx) + math.pi / 2;
            if (angle < 0) angle += 2 * math.pi;

            HierarchyPointNode<_DendroNode>? best;
            var bestScore = double.infinity;

            // Check direct node proximity first.
            for (final node in nodes) {
              final pos = _polarToCartesian(node.x, node.y);
              final d = (pos - p).distance;
              if (d < 16 && d < bestScore) {
                bestScore = d;
                best = node;
              }
            }

            // If hovering in the perimeter label ring, pick nearest leaf angle.
            if (best == null && dist >= outerR - 8 && dist <= outerR + 96) {
              var bestAngleDiff = 0.085;
              for (final leaf in root.leaves()) {
                var diff = (leaf.x - angle).abs();
                if (diff > math.pi) diff = 2 * math.pi - diff;
                if (diff < bestAngleDiff) {
                  bestAngleDiff = diff;
                  best = leaf;
                }
              }
            }

            if (best != null) {
              _hoveredKey.value = _nodeKey(best);
              _hoveredDepth.value = best.depth;
              var top = best;
              while (top.depth > 1 && top.parent != null) {
                top = top.parent!;
              }
              _hoveredClade.value = top.data.name;
            } else {
              _hoveredKey.value = null;
              _hoveredClade.value = null;
              _hoveredDepth.value = null;
            }
          }

          return MouseRegion(
            onHover: (e) => hitTest(e.localPosition),
            onExit: (_) {
              _hoveredKey.value = null;
              _hoveredClade.value = null;
              _hoveredDepth.value = null;
            },
            child: GestureDetector(
              onTapDown: (d) => hitTest(d.localPosition),
              child: CustomPaint(
                size: size,
                painter: _RadialDendrogramPainter(
                  root: root,
                  palette: palette,
                  hoveredKey: _hoveredKey,
                  colorScheme: scheme,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_hierarchy_port (hierarchy, cluster), '
          'flutter_d3_shape_port (linkRadial), and '
          'flutter_d3_scale_chromatic_port (schemeTableau10).',
    );
  }
}

class _RadialDendrogramPainter({
  required final HierarchyPointNode<_DendroNode> root,
  required final List<Color> palette,
  required final ValueNotifier<String?> hoveredKey,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  this : super(repaint: hoveredKey);

  @override
  void paint(Canvas canvas, Size size) {
    final hovered = hoveredKey.value;
    final ancestorKeys = <String>{};
    if (hovered != null) {
      for (final node in root.descendants()) {
        if (_nodeKey(node) == hovered) {
          for (final anc in node.ancestors()) {
            ancestorKeys.add(_nodeKey(anc));
          }
          break;
        }
      }
    }

    final linkGen =
        linkRadial<
            HierarchyPointLink<_DendroNode>,
            HierarchyPointNode<_DendroNode>
          >()
          ..source = ((d) => d.source)
          ..target = ((d) => d.target)
          ..angle = ((d) => d.x)
          ..radius = ((d) => d.y);

    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2);

    // Subtle concentric depth rings.
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.75
      ..color = colorScheme.outlineVariant.withValues(alpha: 0.35);
    final radii = <double>{};
    for (final node in root.descendants()) {
      if (node.y > 0) radii.add(node.y);
    }
    for (final r in radii) {
      canvas.drawCircle(Offset.zero, r, ringPaint);
    }

    // Draw radial links.
    final linkPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    for (final link in root.links()) {
      final targetKey = _nodeKey(link.target);
      final isHighlighted = hovered != null && ancestorKeys.contains(targetKey);
      final clade = _cladeIndex(link.target);
      final color = palette[clade % palette.length];
      linkPaint
        ..color = hovered == null
            ? color.withValues(alpha: 0.55)
            : isHighlighted
            ? color
            : colorScheme.outlineVariant.withValues(alpha: 0.25)
        ..strokeWidth = isHighlighted ? 2.6 : 1.25;
      canvas.drawPath(linkGen.toUiPath(link), linkPaint);
    }

    // Draw nodes and rotated radial leaf labels.
    final nodeFill = Paint()..style = PaintingStyle.fill;
    final nodeStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = colorScheme.surfaceContainerLowest;

    for (final node in root.descendants()) {
      final key = _nodeKey(node);
      final isLeaf = node.children == null;
      final isHovered = hovered == key;
      final isAncestor = ancestorKeys.contains(key);
      final clade = _cladeIndex(node);
      final baseColor = node.depth == 0
          ? colorScheme.onSurface
          : palette[clade % palette.length];
      final pos = _polarToCartesian(node.x, node.y);

      final r = isHovered
          ? 5.0
          : isAncestor
          ? 3.8
          : isLeaf
          ? 2.8
          : 3.0;
      nodeFill.color = hovered == null || isAncestor
          ? (isLeaf ? baseColor : colorScheme.surfaceContainerLowest)
          : colorScheme.outlineVariant.withValues(alpha: 0.45);
      canvas.drawCircle(pos, r, nodeFill);

      if (!isLeaf) {
        nodeStroke
          ..color = hovered == null || isAncestor
              ? baseColor
              : colorScheme.outlineVariant.withValues(alpha: 0.45)
          ..strokeWidth = isAncestor ? 2.0 : 1.5;
        canvas.drawCircle(pos, r, nodeStroke);
      } else if (isAncestor || hovered == null) {
        nodeStroke
          ..color = colorScheme.surfaceContainerLowest
          ..strokeWidth = 1.0;
        canvas.drawCircle(pos, r, nodeStroke);
      }

      if (isLeaf) {
        final angle = node.x;
        final flip = angle >= math.pi;
        final tp = TextPainter(
          text: TextSpan(
            text: node.data.name,
            style: TextStyle(
              color: hovered == null
                  ? colorScheme.onSurface.withValues(alpha: 0.88)
                  : isAncestor
                  ? baseColor
                  : colorScheme.onSurfaceVariant.withValues(alpha: 0.3),
              fontSize: isHovered ? 11.5 : 10.2,
              fontWeight: isAncestor ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
          textDirection: TextDirection.ltr,
          maxLines: 1,
        )..layout();

        canvas
          ..save()
          ..rotate(angle - math.pi / 2)
          ..translate(node.y + 7, 0);
        if (flip) {
          canvas
            ..rotate(math.pi)
            ..translate(-tp.width, -tp.height / 2);
        } else {
          canvas.translate(0, -tp.height / 2);
        }
        tp.paint(canvas, Offset.zero);
        canvas.restore();
      }
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _RadialDendrogramPainter oldDelegate) =>
      root != oldDelegate.root || colorScheme != oldDelegate.colorScheme;
}
