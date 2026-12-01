// Original code, not ported from D3: Radial Tidy Tree (@d3/radial-tree/2).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_hierarchy_port/flutter_d3_hierarchy_port.dart';
import 'package:flutter_d3_path_port/flutter_d3_path_port.dart' as d3p;
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:flutter_d3_shape_port/flutter_d3_shape_port.dart' as d3s;
import 'package:material_ui/material_ui.dart';

final class const _RadialNodeData(
  final String name, {
  final List<_RadialNodeData> children = const [],
});

const _RadialNodeData _radialTreeData = _RadialNodeData(
  'd3',
  children: [
    _RadialNodeData(
      'hierarchy',
      children: [
        _RadialNodeData('treemap'),
        _RadialNodeData('pack'),
        _RadialNodeData('partition'),
        _RadialNodeData('tree'),
        _RadialNodeData('cluster'),
        _RadialNodeData('stratify'),
      ],
    ),
    _RadialNodeData(
      'shape',
      children: [
        _RadialNodeData(
          'curves',
          children: [
            _RadialNodeData('basis'),
            _RadialNodeData('cardinal'),
            _RadialNodeData('catmullRom'),
            _RadialNodeData('monotone'),
            _RadialNodeData('natural'),
          ],
        ),
        _RadialNodeData(
          'marks',
          children: [
            _RadialNodeData('arc'),
            _RadialNodeData('area'),
            _RadialNodeData('line'),
            _RadialNodeData('link'),
            _RadialNodeData('stack'),
          ],
        ),
      ],
    ),
    _RadialNodeData(
      'geo',
      children: [
        _RadialNodeData('albers'),
        _RadialNodeData('mercator'),
        _RadialNodeData('orthographic'),
        _RadialNodeData('equalEarth'),
        _RadialNodeData('stream'),
        _RadialNodeData('clip'),
      ],
    ),
    _RadialNodeData(
      'scales',
      children: [
        _RadialNodeData('linear'),
        _RadialNodeData('log'),
        _RadialNodeData('pow'),
        _RadialNodeData('band'),
        _RadialNodeData('time'),
        _RadialNodeData('sequential'),
      ],
    ),
    _RadialNodeData(
      'color',
      children: [
        _RadialNodeData('rgb'),
        _RadialNodeData('hsl'),
        _RadialNodeData('lab'),
        _RadialNodeData('hcl'),
        _RadialNodeData('viridis'),
        _RadialNodeData('magma'),
      ],
    ),
    _RadialNodeData(
      'array',
      children: [
        _RadialNodeData('bin'),
        _RadialNodeData('group'),
        _RadialNodeData('rollup'),
        _RadialNodeData('quantile'),
        _RadialNodeData('ticks'),
      ],
    ),
  ],
);

enum _RadialSeparation(final String label) {
  radial('Radial (1 / depth)'),
  uniform('Uniform'),
}

String _radialPath(HierarchyNode<_RadialNodeData> node) =>
    node.ancestors().reversed.map((n) => n.data.name).join(' / ');

int _branchIndex(HierarchyNode<_RadialNodeData> node) {
  var current = node;
  while (current.depth > 1 && current.parent != null) {
    current = current.parent!;
  }
  final siblings = current.parent?.children;
  if (siblings == null) return 0;
  final idx = siblings.indexOf(current);
  return idx < 0 ? 0 : idx;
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

HierarchyPointNode<_RadialNodeData> _computeRadialTree(
  double radius,
  _RadialSeparation mode,
) {
  final root =
      hierarchy<_RadialNodeData>(
          _radialTreeData,
          (d) => d.children.isEmpty ? null : d.children,
        )
        ..count()
        ..sort((a, b) => a.data.name.compareTo(b.data.name));

  return tree<_RadialNodeData>(
    size: (2 * math.pi, math.max(12, radius)),
    separation: (a, b) {
      final base = identical(a.parent, b.parent) ? 1.0 : 2.0;
      return mode == _RadialSeparation.radial
          ? base / math.max(1, a.depth)
          : base;
    },
  )(root);
}

/// Live miniature thumbnail for the Radial Tidy Tree gallery card.
class const RadialTidyTreeThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [RadialTidyTreeThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _RadialTidyTreeThumbnailPainter(
        colorScheme: Theme.of(context).colorScheme,
      ),
    );
  }
}

class _RadialTidyTreeThumbnailPainter({required final ColorScheme colorScheme})
    extends CustomPainter {
  static final List<Color> _palette = schemeTableau10.toUiColors();
  static Size? _cachedSize;
  static (Path, Map<int, Path>) _paths = (Path(), const {});

  /// All links in one path (straight pieces in place of the curves) and the
  /// dots in one path per color, keyed by branch index (`-1` for the root).
  static (Path, Map<int, Path>) _pathsFor(Size size) {
    if (size == _cachedSize) return _paths;
    final radius = math.max<double>(
      16,
      math.min(size.width, size.height) * 0.42,
    );
    final root = _computeRadialTree(radius, _RadialSeparation.radial);
    final links = Path();
    for (final link in root.links()) {
      _addRadialLinkPolyline(
        links,
        link.source.x,
        link.source.y,
        link.target.x,
        link.target.y,
      );
    }
    final dots = <int, Path>{};
    for (final node in root.descendants()) {
      final (px, py) = d3s.pointRadial(node.x, node.y);
      final key = node.depth == 0 ? -1 : _branchIndex(node) % _palette.length;
      (dots[key] ??= Path()).addOval(
        Rect.fromCircle(
          center: Offset(px, py),
          radius: node.children == null ? 2.0 : 2.8,
        ),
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
      ..translate(size.width / 2, size.height / 2)
      ..drawPath(
        links,
        Paint()
          ..color = colorScheme.outlineVariant
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );

    final dotPaint = Paint()..style = PaintingStyle.fill;
    for (final MapEntry(:key, value: path) in dots.entries) {
      dotPaint.color = key < 0 ? colorScheme.primary : _palette[key];
      canvas.drawPath(path, dotPaint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _RadialTidyTreeThumbnailPainter oldDelegate) =>
      colorScheme != oldDelegate.colorScheme;
}

/// Interactive Radial Tidy Tree visualization (`@d3/radial-tree/2`).
class const RadialTidyTreePage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [RadialTidyTreePage].
  this;

  @override
  State<RadialTidyTreePage> createState() => _RadialTidyTreePageState();
}

class _RadialTidyTreePageState() extends State<RadialTidyTreePage> {
  _RadialSeparation _separation = _RadialSeparation.radial;
  final ValueNotifier<_RadialHover?> _hovered = ValueNotifier<_RadialHover?>(
    null,
  );

  @override
  void dispose() {
    _hovered.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 540,
      controls: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'Separation',
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          for (final mode in _RadialSeparation.values)
            ChoiceChip(
              label: Text(mode.label),
              selected: _separation == mode,
              onSelected: (_) => setState(() => _separation = mode),
            ),
        ],
      ),
      readout: ValueListenableBuilder<_RadialHover?>(
        valueListenable: _hovered,
        builder: (context, info, _) {
          if (info == null) {
            return Text(
              'Hover or tap any radial node or leaf to highlight its '
              'ancestor path to the center.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            );
          }
          return Wrap(
            spacing: 12,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                info.path,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'depth ${info.depth}',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontFamily: 'monospace',
                ),
              ),
              Text(
                '${info.leaves} ${info.leaves == 1 ? 'leaf' : 'leaves'}',
                style: theme.textTheme.labelLarge?.copyWith(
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
          final radius = math.max<double>(
            48,
            math.min(size.width, size.height) * 0.5 - 76,
          );
          final center = Offset(size.width / 2, size.height / 2);
          final root = _computeRadialTree(radius, _separation);
          final nodes = root.descendants();

          void hitTest(Offset local) {
            final rx = local.dx - center.dx;
            final ry = local.dy - center.dy;
            HierarchyPointNode<_RadialNodeData>? nearest;
            var bestDist2 = 22.0 * 22.0;
            for (final n in nodes) {
              final (px, py) = d3s.pointRadial(n.x, n.y);
              final dx = rx - px;
              final dy = ry - py;
              final d2 = dx * dx + dy * dy;
              if (d2 < bestDist2) {
                bestDist2 = d2;
                nearest = n;
              }
            }
            if (nearest == null) {
              _hovered.value = null;
              return;
            }
            final ancestors = {
              for (final a in nearest.ancestors()) _radialPath(a),
            };
            _hovered.value = _RadialHover(
              path: _radialPath(nearest),
              depth: nearest.depth,
              leaves: (nearest.value ?? 0).round(),
              ancestorPaths: ancestors,
            );
          }

          return MouseRegion(
            onHover: (e) => hitTest(e.localPosition),
            onExit: (_) => _hovered.value = null,
            child: GestureDetector(
              onTapDown: (d) => hitTest(d.localPosition),
              child: CustomPaint(
                size: size,
                painter: _RadialTidyTreePainter(
                  root: root,
                  center: center,
                  hovered: _hovered,
                  colorScheme: scheme,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_hierarchy_port (hierarchy, tree with '
          'size: (2 * pi, radius)), flutter_d3_shape_port (linkRadial, '
          'pointRadial), flutter_d3_path_port (uiPathContext), and '
          'flutter_d3_scale_chromatic_port.',
    );
  }
}

final class const _RadialHover({
  required final String path,
  required final int depth,
  required final int leaves,
  required final Set<String> ancestorPaths,
});

class _RadialTidyTreePainter({
  required final HierarchyPointNode<_RadialNodeData> root,
  required final Offset center,
  required final ValueNotifier<_RadialHover?> hovered,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  this : super(repaint: hovered);

  static final List<Color> _palette = schemeTableau10.toUiColors();

  @override
  void paint(Canvas canvas, Size size) {
    final info = hovered.value;
    final ancestors = info?.ancestorPaths;

    final linkGen =
        d3s
            .linkRadial<
              HierarchyPointLink<_RadialNodeData>,
              HierarchyPointNode<_RadialNodeData>
            >()
          ..source = ((l) => l.source)
          ..target = ((l) => l.target)
          ..angle = ((n) => n.x)
          ..radius = ((n) => n.y);

    canvas
      ..save()
      ..translate(center.dx, center.dy);

    final baseLinkPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round
      ..color = colorScheme.outlineVariant.withValues(
        alpha: ancestors == null ? 0.85 : 0.26,
      );

    final activeLinkPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..color = colorScheme.primary;

    final activePaths = <Path>[];
    for (final link in root.links()) {
      final ctx = d3p.uiPathContext();
      linkGen
        ..context = ctx
        ..call(link);
      final targetPath = _radialPath(link.target);
      if (ancestors != null && ancestors.contains(targetPath)) {
        activePaths.add(ctx.path);
      } else {
        canvas.drawPath(ctx.path, baseLinkPaint);
      }
    }
    for (final path in activePaths) {
      canvas.drawPath(path, activeLinkPaint);
    }

    final dotPaint = Paint()..style = PaintingStyle.fill;
    final haloPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..color = colorScheme.surfaceContainerLowest;

    for (final node in root.descendants()) {
      final (px, py) = d3s.pointRadial(node.x, node.y);
      final path = _radialPath(node);
      final isExact = info?.path == path;
      final isAncestor = ancestors?.contains(path) ?? false;
      final dimmed = ancestors != null && !isAncestor;

      final branchColor = node.depth == 0
          ? colorScheme.onSurface
          : _palette[_branchIndex(node) % _palette.length];
      dotPaint.color = isAncestor
          ? colorScheme.primary
          : branchColor.withValues(alpha: dimmed ? 0.32 : 0.95);

      final r = isExact ? 5.5 : (node.children == null ? 3.2 : 4.4);
      final pt = Offset(px, py);
      canvas
        ..drawCircle(pt, r + 1, haloPaint)
        ..drawCircle(pt, r, dotPaint);

      final isLeaf = node.children == null;
      if (!isLeaf && node.depth > 0) {
        final (lx, ly) = d3s.pointRadial(node.x, node.y - 8);
        final painter = TextPainter(
          text: TextSpan(
            text: node.data.name,
            style: TextStyle(
              color: isAncestor
                  ? colorScheme.primary
                  : colorScheme.onSurfaceVariant.withValues(
                      alpha: dimmed ? 0.35 : 0.9,
                    ),
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          textDirection: TextDirection.ltr,
          maxLines: 1,
        )..layout();
        painter.paint(
          canvas,
          Offset(lx - painter.width / 2, ly - painter.height / 2),
        );
      } else if (isLeaf) {
        final (lx, ly) = d3s.pointRadial(node.x, node.y + 8);
        final leftSide = node.x >= math.pi;
        final rotation = node.x - math.pi / 2 + (leftSide ? math.pi : 0);
        final painter = TextPainter(
          text: TextSpan(
            text: node.data.name,
            style: TextStyle(
              color: isAncestor
                  ? colorScheme.primary
                  : colorScheme.onSurface.withValues(
                      alpha: dimmed ? 0.35 : 0.92,
                    ),
              fontSize: 10,
              fontWeight: isExact ? FontWeight.w700 : FontWeight.w400,
            ),
          ),
          textDirection: TextDirection.ltr,
          maxLines: 1,
        )..layout();

        canvas
          ..save()
          ..translate(lx, ly)
          ..rotate(rotation);
        painter.paint(
          canvas,
          Offset(leftSide ? -painter.width : 0, -painter.height / 2),
        );
        canvas.restore();
      }
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _RadialTidyTreePainter oldDelegate) =>
      root != oldDelegate.root ||
      center != oldDelegate.center ||
      colorScheme != oldDelegate.colorScheme;
}
