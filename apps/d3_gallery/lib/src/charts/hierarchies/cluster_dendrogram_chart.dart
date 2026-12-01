// Original code, not ported from D3: Cluster Dendrogram (@d3/cluster/2).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_hierarchy_port/flutter_d3_hierarchy_port.dart';
import 'package:flutter_d3_path_port/flutter_d3_path_port.dart' as d3p;
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:flutter_d3_shape_port/flutter_d3_shape_port.dart' as d3s;
import 'package:material_ui/material_ui.dart';

final class const _ClusterDatum(
  final String name, {
  final List<_ClusterDatum> children = const [],
});

const _ClusterDatum _clusterData = _ClusterDatum(
  'd3',
  children: [
    _ClusterDatum(
      'hierarchy',
      children: [
        _ClusterDatum('treemap'),
        _ClusterDatum('pack'),
        _ClusterDatum('partition'),
        _ClusterDatum('tree'),
        _ClusterDatum('cluster'),
      ],
    ),
    _ClusterDatum(
      'shape',
      children: [
        _ClusterDatum(
          'curves',
          children: [
            _ClusterDatum('basis'),
            _ClusterDatum('cardinal'),
            _ClusterDatum('catmullRom'),
            _ClusterDatum('monotone'),
          ],
        ),
        _ClusterDatum(
          'marks',
          children: [
            _ClusterDatum('arc'),
            _ClusterDatum('area'),
            _ClusterDatum('line'),
            _ClusterDatum('link'),
          ],
        ),
      ],
    ),
    _ClusterDatum(
      'scale',
      children: [
        _ClusterDatum(
          'continuous',
          children: [
            _ClusterDatum('linear'),
            _ClusterDatum('log'),
            _ClusterDatum('pow'),
          ],
        ),
        _ClusterDatum('band'),
        _ClusterDatum('time'),
      ],
    ),
    _ClusterDatum(
      'color',
      children: [
        _ClusterDatum('rgb'),
        _ClusterDatum('lab'),
        _ClusterDatum('hcl'),
        _ClusterDatum('chromatic'),
      ],
    ),
  ],
);

enum _DendrogramLinkStyle(final String label) {
  curved('Curved Bézier'),
  stepped('Stepped orthogonal'),
}

String _clusterPath(HierarchyNode<_ClusterDatum> node) =>
    node.ancestors().reversed.map((n) => n.data.name).join(' / ');

int _clusterGroup(HierarchyNode<_ClusterDatum> node) {
  var current = node;
  while (current.depth > 1 && current.parent != null) {
    current = current.parent!;
  }
  final siblings = current.parent?.children;
  if (siblings == null) return 0;
  final idx = siblings.indexOf(current);
  return idx < 0 ? 0 : idx;
}

HierarchyPointNode<_ClusterDatum> _computeCluster(Size layoutSize) {
  final root =
      hierarchy<_ClusterDatum>(
          _clusterData,
          (d) => d.children.isEmpty ? null : d.children,
        )
        ..count()
        ..sort(
          (a, b) => a.height != b.height
              ? b.height.compareTo(a.height)
              : a.data.name.compareTo(b.data.name),
        );

  return cluster<_ClusterDatum>(
    size: (math.max(20, layoutSize.height), math.max(20, layoutSize.width)),
  )(root);
}

Path _buildLinkPath(
  HierarchyPointLink<_ClusterDatum> link,
  _DendrogramLinkStyle style,
  d3s.Link<HierarchyPointLink<_ClusterDatum>, HierarchyPointNode<_ClusterDatum>>
  linkGen,
  double padLeft,
  double padY,
) {
  if (style == _DendrogramLinkStyle.curved) {
    final ctx = d3p.uiPathContext();
    linkGen
      ..context = ctx
      ..call(link);
    return ctx.path;
  }
  final sx = padLeft + link.source.y;
  final sy = padY + link.source.x;
  final tx = padLeft + link.target.y;
  final ty = padY + link.target.x;
  return Path()
    ..moveTo(sx, sy)
    ..lineTo(sx, ty)
    ..lineTo(tx, ty);
}

/// Live miniature thumbnail for the Cluster Dendrogram gallery card.
class const ClusterDendrogramThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [ClusterDendrogramThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _ClusterDendrogramThumbnailPainter(
        colorScheme: Theme.of(context).colorScheme,
      ),
    );
  }
}

class _ClusterDendrogramThumbnailPainter({
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  static final List<Color> _palette = schemeTableau10.toUiColors();

  @override
  void paint(Canvas canvas, Size size) {
    const padX = 12.0;
    const padY = 8.0;
    final inner = Size(
      math.max(20, size.width - padX * 2),
      math.max(20, size.height - padY * 2),
    );
    final root = _computeCluster(inner);

    final linkGen =
        d3s
            .linkHorizontal<
              HierarchyPointLink<_ClusterDatum>,
              HierarchyPointNode<_ClusterDatum>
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
      final path = _buildLinkPath(
        link,
        _DendrogramLinkStyle.curved,
        linkGen,
        padX,
        padY,
      );
      canvas.drawPath(path, linkPaint);
    }

    final dotPaint = Paint()..style = PaintingStyle.fill;
    for (final node in root.descendants()) {
      dotPaint.color = node.depth == 0
          ? colorScheme.primary
          : _palette[_clusterGroup(node) % _palette.length];
      canvas.drawCircle(
        Offset(padX + node.y, padY + node.x),
        node.children == null ? 2.2 : 2.8,
        dotPaint,
      );
    }
  }

  @override
  bool shouldRepaint(
    covariant _ClusterDendrogramThumbnailPainter oldDelegate,
  ) => colorScheme != oldDelegate.colorScheme;
}

/// Interactive Cluster Dendrogram visualization (`@d3/cluster/2`).
class const ClusterDendrogramPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [ClusterDendrogramPage].
  this;

  @override
  State<ClusterDendrogramPage> createState() => _ClusterDendrogramPageState();
}

class _ClusterDendrogramPageState() extends State<ClusterDendrogramPage> {
  _DendrogramLinkStyle _linkStyle = _DendrogramLinkStyle.curved;
  final ValueNotifier<_ClusterHover?> _hovered = ValueNotifier<_ClusterHover?>(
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
      chartHeight: 520,
      controls: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'Branch geometry',
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          for (final style in _DendrogramLinkStyle.values)
            ChoiceChip(
              label: Text(style.label),
              selected: _linkStyle == style,
              onSelected: (_) => setState(() => _linkStyle = style),
            ),
        ],
      ),
      readout: ValueListenableBuilder<_ClusterHover?>(
        valueListenable: _hovered,
        builder: (context, info, _) {
          if (info == null) {
            return Text(
              'All leaves align on the right edge. Hover or tap any node to '
              'trace its cluster lineage.',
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
          final root = _computeCluster(innerSize);
          final nodes = root.descendants();

          void hitTest(Offset local) {
            HierarchyPointNode<_ClusterDatum>? nearest;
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
              for (final a in nearest.ancestors()) _clusterPath(a),
            };
            _hovered.value = _ClusterHover(
              path: _clusterPath(nearest),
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
                painter: _ClusterDendrogramPainter(
                  root: root,
                  padLeft: padLeft,
                  padY: padY,
                  linkStyle: _linkStyle,
                  hovered: _hovered,
                  colorScheme: scheme,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_hierarchy_port (hierarchy, cluster), '
          'flutter_d3_shape_port (linkHorizontal), flutter_d3_path_port '
          '(uiPathContext), and flutter_d3_scale_chromatic_port.',
    );
  }
}

final class const _ClusterHover({
  required final String path,
  required final int depth,
  required final int leaves,
  required final Set<String> ancestorPaths,
});

class _ClusterDendrogramPainter({
  required final HierarchyPointNode<_ClusterDatum> root,
  required final double padLeft,
  required final double padY,
  required final _DendrogramLinkStyle linkStyle,
  required final ValueNotifier<_ClusterHover?> hovered,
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
            .linkHorizontal<
              HierarchyPointLink<_ClusterDatum>,
              HierarchyPointNode<_ClusterDatum>
            >()
          ..source = ((l) => l.source)
          ..target = ((l) => l.target)
          ..x = ((n) => padLeft + n.y)
          ..y = ((n) => padY + n.x);

    // Subtle right-hand alignment guide along the leaf column.
    final leafX = padLeft + root.leaves().first.y;
    final guidePaint = Paint()
      ..color = colorScheme.outlineVariant.withValues(alpha: 0.35)
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(leafX, padY - 8),
      Offset(leafX, size.height - padY + 8),
      guidePaint,
    );

    final baseLinkPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = colorScheme.outlineVariant.withValues(
        alpha: ancestors == null ? 0.85 : 0.28,
      );

    final activeLinkPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = colorScheme.primary;

    final activePaths = <Path>[];
    for (final link in root.links()) {
      final path = _buildLinkPath(link, linkStyle, linkGen, padLeft, padY);
      final targetPath = _clusterPath(link.target);
      if (ancestors != null && ancestors.contains(targetPath)) {
        activePaths.add(path);
      } else {
        canvas.drawPath(path, baseLinkPaint);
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
      final path = _clusterPath(node);
      final isExact = info?.path == path;
      final isAncestor = ancestors?.contains(path) ?? false;
      final dimmed = ancestors != null && !isAncestor;

      final groupColor = node.depth == 0
          ? colorScheme.onSurface
          : _palette[_clusterGroup(node) % _palette.length];
      dotPaint.color = isAncestor
          ? colorScheme.primary
          : groupColor.withValues(alpha: dimmed ? 0.32 : 0.95);

      final r = isExact ? 5.8 : (node.children == null ? 3.8 : 4.6);
      final pt = Offset(px, py);
      canvas
        ..drawCircle(pt, r + 1.2, haloPaint)
        ..drawCircle(pt, r, dotPaint);

      final isLeaf = node.children == null;
      final painter = TextPainter(
        text: TextSpan(
          text: node.data.name,
          style: TextStyle(
            color: isAncestor
                ? colorScheme.primary
                : colorScheme.onSurface.withValues(alpha: dimmed ? 0.35 : 0.92),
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
  bool shouldRepaint(covariant _ClusterDendrogramPainter oldDelegate) =>
      root != oldDelegate.root ||
      linkStyle != oldDelegate.linkStyle ||
      colorScheme != oldDelegate.colorScheme;
}
