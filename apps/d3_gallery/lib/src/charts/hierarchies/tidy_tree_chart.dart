// Original code, not ported from D3: Tidy Tree (@d3/tree/2).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_hierarchy_port/flutter_d3_hierarchy_port.dart';
import 'package:flutter_d3_path_port/flutter_d3_path_port.dart' as d3p;
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:flutter_d3_shape_port/flutter_d3_shape_port.dart' as d3s;
import 'package:material_ui/material_ui.dart';

final class const _TreeNodeData(
  final String name, {
  final List<_TreeNodeData> children = const [],
});

const _TreeNodeData _tidyTreeData = _TreeNodeData(
  'd3',
  children: [
    _TreeNodeData(
      'hierarchy',
      children: [
        _TreeNodeData('treemap'),
        _TreeNodeData('pack'),
        _TreeNodeData('partition'),
        _TreeNodeData('tree'),
        _TreeNodeData('cluster'),
      ],
    ),
    _TreeNodeData(
      'shape',
      children: [
        _TreeNodeData(
          'curves',
          children: [
            _TreeNodeData('basis'),
            _TreeNodeData('cardinal'),
            _TreeNodeData('catmullRom'),
            _TreeNodeData('monotone'),
          ],
        ),
        _TreeNodeData(
          'marks',
          children: [
            _TreeNodeData('arc'),
            _TreeNodeData('area'),
            _TreeNodeData('line'),
            _TreeNodeData('link'),
          ],
        ),
      ],
    ),
    _TreeNodeData(
      'scale',
      children: [
        _TreeNodeData('linear'),
        _TreeNodeData('log'),
        _TreeNodeData('band'),
        _TreeNodeData('time'),
      ],
    ),
    _TreeNodeData(
      'color',
      children: [
        _TreeNodeData('rgb'),
        _TreeNodeData('lab'),
        _TreeNodeData('hcl'),
        _TreeNodeData('chromatic'),
      ],
    ),
  ],
);

enum _TreeSortMode(final String label) {
  source('Source order'),
  alpha('Alphabetical'),
  leafCount('By leaf count'),
}

String _treePath(HierarchyNode<_TreeNodeData> node) =>
    node.ancestors().reversed.map((n) => n.data.name).join(' / ');

final Color Function(double) _viridisUi = interpolateViridis
    .toUiColorInterpolator();

Color _tidyDepthColor(int depth, int maxDepth) {
  final t = maxDepth <= 0 ? 0.5 : (depth / maxDepth).clamp(0.0, 1.0);
  return _viridisUi(0.15 + t * 0.68);
}

HierarchyPointNode<_TreeNodeData> _computeTidyTree(
  Size layoutSize,
  _TreeSortMode sortMode,
) {
  final root = hierarchy<_TreeNodeData>(
    _tidyTreeData,
    (d) => d.children.isEmpty ? null : d.children,
  )..count();

  switch (sortMode) {
    case _TreeSortMode.source:
      break;
    case _TreeSortMode.alpha:
      root.sort((a, b) => a.data.name.compareTo(b.data.name));
    case _TreeSortMode.leafCount:
      root.sort(
        (a, b) => (b.value ?? 0).compareTo(a.value ?? 0) != 0
            ? (b.value ?? 0).compareTo(a.value ?? 0)
            : a.data.name.compareTo(b.data.name),
      );
  }

  return tree<_TreeNodeData>(
    size: (math.max(20, layoutSize.height), math.max(20, layoutSize.width)),
  )(root);
}

/// Live miniature thumbnail for the Tidy Tree gallery card.
class const TidyTreeThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [TidyTreeThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _TidyTreeThumbnailPainter(
        colorScheme: Theme.of(context).colorScheme,
      ),
    );
  }
}

class _TidyTreeThumbnailPainter({required final ColorScheme colorScheme})
    extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const padX = 12.0;
    const padY = 8.0;
    final inner = Size(
      math.max(20, size.width - padX * 2),
      math.max(20, size.height - padY * 2),
    );
    final root = _computeTidyTree(inner, _TreeSortMode.source);
    final maxDepth = root.height;

    final linkGen =
        d3s
            .linkHorizontal<
              HierarchyPointLink<_TreeNodeData>,
              HierarchyPointNode<_TreeNodeData>
            >()
          ..source = ((l) => l.source)
          ..target = ((l) => l.target)
          ..x = ((n) => padX + n.y)
          ..y = ((n) => padY + n.x);

    final linkPaint = Paint()
      ..color = colorScheme.outlineVariant
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;

    for (final link in root.links()) {
      final ctx = d3p.uiPathContext();
      linkGen
        ..context = ctx
        ..call(link);
      canvas.drawPath(ctx.path, linkPaint);
    }

    final dotPaint = Paint()..style = PaintingStyle.fill;
    for (final node in root.descendants()) {
      dotPaint.color = _tidyDepthColor(node.depth, maxDepth);
      canvas.drawCircle(
        Offset(padX + node.y, padY + node.x),
        node.children == null ? 2.2 : 3.0,
        dotPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TidyTreeThumbnailPainter oldDelegate) =>
      colorScheme != oldDelegate.colorScheme;
}

/// Interactive Tidy Tree visualization (`@d3/tree/2`).
class const TidyTreePage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [TidyTreePage].
  this;

  @override
  State<TidyTreePage> createState() => _TidyTreePageState();
}

class _TidyTreePageState() extends State<TidyTreePage> {
  _TreeSortMode _sortMode = _TreeSortMode.source;
  final ValueNotifier<_TreeHover?> _hovered = ValueNotifier<_TreeHover?>(null);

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
      chartHeight: 520,
      controls: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'Ordering',
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          for (final mode in _TreeSortMode.values)
            ChoiceChip(
              label: Text(mode.label),
              selected: _sortMode == mode,
              onSelected: (_) => setState(() => _sortMode = mode),
            ),
        ],
      ),
      readout: ValueListenableBuilder<_TreeHover?>(
        valueListenable: _hovered,
        builder: (context, info, _) {
          if (info == null) {
            return Text(
              'Hover or tap any node to highlight its ancestor chain back '
              'to the root.',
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
          const padLeft = 48.0;
          const padRight = 98.0;
          const padY = 20.0;
          final innerSize = Size(
            math.max(40, size.width - padLeft - padRight),
            math.max(40, size.height - padY * 2),
          );
          final root = _computeTidyTree(innerSize, _sortMode);
          final nodes = root.descendants();

          void hitTest(Offset local) {
            HierarchyPointNode<_TreeNodeData>? nearest;
            var bestDist2 = 24.0 * 24.0;
            for (final n in nodes) {
              final dx = local.dx - (padLeft + n.y);
              final dy = local.dy - (padY + n.x);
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
              for (final a in nearest.ancestors()) _treePath(a),
            };
            _hovered.value = _TreeHover(
              path: _treePath(nearest),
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
                painter: _TidyTreePainter(
                  root: root,
                  padLeft: padLeft,
                  padY: padY,
                  hovered: _hovered,
                  colorScheme: scheme,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_hierarchy_port (hierarchy, tree), '
          'flutter_d3_shape_port (linkHorizontal), flutter_d3_path_port '
          '(uiPathContext), and flutter_d3_scale_chromatic_port '
          '(interpolateViridis).',
    );
  }
}

final class const _TreeHover({
  required final String path,
  required final int depth,
  required final int leaves,
  required final Set<String> ancestorPaths,
});

class _TidyTreePainter({
  required final HierarchyPointNode<_TreeNodeData> root,
  required final double padLeft,
  required final double padY,
  required final ValueNotifier<_TreeHover?> hovered,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  this : super(repaint: hovered);

  @override
  void paint(Canvas canvas, Size size) {
    final maxDepth = root.height;
    final info = hovered.value;
    final ancestors = info?.ancestorPaths;

    final linkGen =
        d3s
            .linkHorizontal<
              HierarchyPointLink<_TreeNodeData>,
              HierarchyPointNode<_TreeNodeData>
            >()
          ..source = ((l) => l.source)
          ..target = ((l) => l.target)
          ..x = ((n) => padLeft + n.y)
          ..y = ((n) => padY + n.x);

    final baseLinkPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..color = colorScheme.outlineVariant.withValues(
        alpha: ancestors == null ? 0.85 : 0.3,
      );

    final activeLinkPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..color = colorScheme.primary;

    final activePaths = <Path>[];
    for (final link in root.links()) {
      final ctx = d3p.uiPathContext();
      linkGen
        ..context = ctx
        ..call(link);
      final targetPath = _treePath(link.target);
      final isHighlighted = ancestors != null && ancestors.contains(targetPath);
      if (isHighlighted) {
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
      ..strokeWidth = 2
      ..color = colorScheme.surfaceContainerLowest;

    for (final node in root.descendants()) {
      final px = padLeft + node.y;
      final py = padY + node.x;
      final path = _treePath(node);
      final isExact = info?.path == path;
      final isAncestor = ancestors?.contains(path) ?? false;
      final dimmed = ancestors != null && !isAncestor;

      final baseColor = _tidyDepthColor(node.depth, maxDepth);
      dotPaint.color = isAncestor
          ? colorScheme.primary
          : baseColor.withValues(alpha: dimmed ? 0.35 : 0.95);
      final radius = isExact ? 5.8 : (node.children == null ? 3.8 : 4.8);
      final center = Offset(px, py);
      canvas
        ..drawCircle(center, radius + 1.2, haloPaint)
        ..drawCircle(center, radius, dotPaint);

      final isLeaf = node.children == null;
      final labelColor = isAncestor
          ? colorScheme.primary
          : colorScheme.onSurface.withValues(alpha: dimmed ? 0.35 : 0.92);
      final painter = TextPainter(
        text: TextSpan(
          text: node.data.name,
          style: TextStyle(
            color: labelColor,
            fontSize: isLeaf ? 10.5 : 11,
            fontWeight: isExact || !isLeaf ? FontWeight.w700 : FontWeight.w400,
          ),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout();

      final labelX = isLeaf ? px + 8 : px - painter.width - 8;
      painter.paint(canvas, Offset(labelX, py - painter.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant _TidyTreePainter oldDelegate) =>
      root != oldDelegate.root || colorScheme != oldDelegate.colorScheme;
}
