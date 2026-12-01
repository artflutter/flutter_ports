// Original code, not ported from D3: Treemap example (@d3/treemap/2).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_hierarchy_port/flutter_d3_hierarchy_port.dart';
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:material_ui/material_ui.dart';

final class const _FlareNode(
  final String name, {
  final double? value,
  final List<_FlareNode> children = const [],
});

/// Flare-style software package hierarchy (modeled after `@d3/treemap/2`).
const _FlareNode _flareTree = _FlareNode(
  'd3',
  children: [
    _FlareNode(
      'scales',
      children: [
        _FlareNode('linear', value: 4200),
        _FlareNode('log', value: 2800),
        _FlareNode('pow', value: 1950),
        _FlareNode('band', value: 3100),
        _FlareNode('time', value: 3650),
        _FlareNode('sequential', value: 2400),
        _FlareNode('diverging', value: 1850),
      ],
    ),
    _FlareNode(
      'shapes',
      children: [
        _FlareNode('arc', value: 3900),
        _FlareNode('line', value: 2700),
        _FlareNode('area', value: 2450),
        _FlareNode('stack', value: 3100),
        _FlareNode('pie', value: 1600),
        _FlareNode('curves', value: 5200),
        _FlareNode('symbols', value: 2100),
      ],
    ),
    _FlareNode(
      'geo',
      children: [
        _FlareNode('projections', value: 6400),
        _FlareNode('stream', value: 3400),
        _FlareNode('clip', value: 4100),
        _FlareNode('path', value: 2950),
        _FlareNode('graticule', value: 1750),
      ],
    ),
    _FlareNode(
      'hierarchy',
      children: [
        _FlareNode('treemap', value: 3500),
        _FlareNode('pack', value: 3100),
        _FlareNode('tree', value: 2600),
        _FlareNode('cluster', value: 1700),
        _FlareNode('partition', value: 1900),
      ],
    ),
    _FlareNode(
      'physics',
      children: [
        _FlareNode('forceManyBody', value: 3300),
        _FlareNode('forceLink', value: 2500),
        _FlareNode('forceCollide', value: 2200),
        _FlareNode('quadtree', value: 3600),
      ],
    ),
    _FlareNode(
      'interaction',
      children: [
        _FlareNode('zoom', value: 3900),
        _FlareNode('brush', value: 3200),
        _FlareNode('drag', value: 2100),
        _FlareNode('dispatch', value: 1200),
      ],
    ),
    _FlareNode(
      'color',
      children: [
        _FlareNode('lab', value: 2400),
        _FlareNode('hcl', value: 1850),
        _FlareNode('interpolate', value: 3500),
        _FlareNode('chromatic', value: 4100),
      ],
    ),
  ],
);

enum _TreemapTileMode(final String label) {
  squarify('Squarify'),
  binary('Binary'),
  sliceDice('Slice & Dice'),
  resquarify('Resquarify'),
}

TreemapTile<_FlareNode> _tileFor(_TreemapTileMode mode) => switch (mode) {
  _TreemapTileMode.squarify => treemapSquarify.call<_FlareNode>,
  _TreemapTileMode.binary => treemapBinary<_FlareNode>,
  _TreemapTileMode.sliceDice => treemapSliceDice<_FlareNode>,
  _TreemapTileMode.resquarify => treemapResquarify.call<_FlareNode>,
};

HierarchyRectangularNode<_FlareNode> _computeTreemap(
  Size size,
  _TreemapTileMode mode, {
  required double paddingInner,
  required double paddingOuter,
  required double paddingTop,
}) {
  final root =
      hierarchy<_FlareNode>(
          _flareTree,
          (d) => d.children.isEmpty ? null : d.children,
        )
        ..sum((d) => d.value ?? 0)
        ..sort((a, b) => (b.value ?? 0).compareTo(a.value ?? 0));

  final layout = treemap<_FlareNode>(
    tile: _tileFor(mode),
    size: (math.max(1, size.width), math.max(1, size.height)),
    round: true,
    paddingInnerConst: paddingInner,
    paddingOuterConst: paddingOuter,
    paddingTopConst: paddingTop,
  );
  return layout(root);
}

int _topGroupIndex(HierarchyNode<_FlareNode> node) {
  var current = node;
  while (current.depth > 1 && current.parent != null) {
    current = current.parent!;
  }
  final siblings = current.parent?.children;
  if (siblings == null) return 0;
  final idx = siblings.indexOf(current);
  return idx < 0 ? 0 : idx;
}

/// Live miniature thumbnail for the Treemap gallery card.
class const TreemapThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [TreemapThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _TreemapThumbnailPainter());
  }
}

class _TreemapThumbnailPainter() extends CustomPainter {
  static final List<Color> _palette = schemeTableau10.toUiColors();

  @override
  void paint(Canvas canvas, Size size) {
    final root = _computeTreemap(
      size,
      _TreemapTileMode.squarify,
      paddingInner: 1.5,
      paddingOuter: 2,
      paddingTop: 2,
    );
    final paint = Paint()..style = PaintingStyle.fill;
    for (final leaf in root.leaves()) {
      final w = leaf.x1 - leaf.x0;
      final h = leaf.y1 - leaf.y0;
      if (w <= 0.5 || h <= 0.5) continue;
      final groupIdx = _topGroupIndex(leaf);
      paint.color = _palette[groupIdx % _palette.length].withValues(
        alpha: 0.85,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(leaf.x0, leaf.y0, w, h),
          const Radius.circular(2),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TreemapThumbnailPainter oldDelegate) => false;
}

/// Interactive Treemap visualization (`@d3/treemap/2`).
class const TreemapPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [TreemapPage].
  this;

  @override
  State<TreemapPage> createState() => _TreemapPageState();
}

class _TreemapPageState() extends State<TreemapPage> {
  _TreemapTileMode _tileMode = _TreemapTileMode.squarify;
  final ValueNotifier<String?> _hoveredPath = ValueNotifier<String?>(null);
  final ValueNotifier<double?> _hoveredValue = ValueNotifier<double?>(null);
  final d3fmt.NumberFormat _sizeFmt = d3fmt.format(',.0f');

  @override
  void dispose() {
    _hoveredPath.dispose();
    _hoveredValue.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return GalleryChartScaffold(
      entry: widget.entry,
      controls: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'Tiling',
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          for (final mode in _TreemapTileMode.values)
            ChoiceChip(
              label: Text(mode.label),
              selected: _tileMode == mode,
              onSelected: (_) => setState(() => _tileMode = mode),
            ),
        ],
      ),
      readout: ValueListenableBuilder<String?>(
        valueListenable: _hoveredPath,
        builder: (context, path, _) {
          if (path == null) {
            return Text(
              'Hover or tap any module tile to inspect its hierarchy path and '
              'weight.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            );
          }
          final val = _hoveredValue.value ?? 0;
          return Row(
            children: [
              Text(
                path,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '${_sizeFmt(val)} B',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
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
          const pad = 12.0;
          final innerSize = Size(
            math.max(40, size.width - pad * 2),
            math.max(40, size.height - pad * 2),
          );
          final root = _computeTreemap(
            innerSize,
            _tileMode,
            paddingInner: 3,
            paddingOuter: 4,
            paddingTop: 22,
          );
          final leaves = root.leaves();

          void hitTest(Offset local) {
            final lx = local.dx - pad;
            final ly = local.dy - pad;
            for (final leaf in leaves) {
              if (lx >= leaf.x0 &&
                  lx <= leaf.x1 &&
                  ly >= leaf.y0 &&
                  ly <= leaf.y1) {
                final ancestors = leaf
                    .ancestors()
                    .reversed
                    .map((n) => n.data.name)
                    .join(' / ');
                _hoveredPath.value = ancestors;
                _hoveredValue.value = leaf.value;
                return;
              }
            }
            _hoveredPath.value = null;
            _hoveredValue.value = null;
          }

          return MouseRegion(
            onHover: (e) => hitTest(e.localPosition),
            onExit: (_) {
              _hoveredPath.value = null;
              _hoveredValue.value = null;
            },
            child: GestureDetector(
              onTapDown: (d) => hitTest(d.localPosition),
              child: CustomPaint(
                size: size,
                painter: _TreemapPainter(
                  root: root,
                  padding: pad,
                  hoveredPath: _hoveredPath,
                  colorScheme: scheme,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_hierarchy_port (hierarchy, treemap, '
          'treemapSquarify, treemapBinary, treemapSliceDice, '
          'treemapResquarify), flutter_d3_scale_chromatic_port, and '
          'flutter_d3_format_port.',
    );
  }
}

class _TreemapPainter({
  required final HierarchyRectangularNode<_FlareNode> root,
  required final double padding,
  required final ValueNotifier<String?> hoveredPath,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  this : super(repaint: hoveredPath);

  static final List<Color> _palette = schemeTableau10.toUiColors();
  static final d3fmt.NumberFormat _valFmt = d3fmt.format(',.0f');

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..translate(padding, padding);

    final hovered = hoveredPath.value;
    final groupBgPaint = Paint()..style = PaintingStyle.fill;
    final groupBorderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    // Draw level-1 group containers & titles.
    for (final group
        in root.children ?? const <HierarchyRectangularNode<_FlareNode>>[]) {
      final groupIdx = _topGroupIndex(group);
      final base = _palette[groupIdx % _palette.length];
      final rect = Rect.fromLTRB(group.x0, group.y0, group.x1, group.y1);
      groupBgPaint.color = base.withValues(alpha: 0.14);
      groupBorderPaint.color = base.withValues(alpha: 0.45);
      final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(6));
      canvas
        ..drawRRect(rrect, groupBgPaint)
        ..drawRRect(rrect, groupBorderPaint);

      if (rect.width > 42 && rect.height > 20) {
        TextPainter(
            text: TextSpan(
              text: group.data.name,
              style: TextStyle(
                color: colorScheme.onSurface,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
            textDirection: TextDirection.ltr,
            maxLines: 1,
            ellipsis: '…',
          )
          ..layout(maxWidth: rect.width - 10)
          ..paint(canvas, Offset(rect.left + 6, rect.top + 4));
      }
    }

    // Draw leaf tiles.
    final leafPaint = Paint()..style = PaintingStyle.fill;
    final hoverBorder = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = colorScheme.onSurface;

    for (final leaf in root.leaves()) {
      final w = leaf.x1 - leaf.x0;
      final h = leaf.y1 - leaf.y0;
      if (w <= 1 || h <= 1) continue;
      final groupIdx = _topGroupIndex(leaf);
      final base = _palette[groupIdx % _palette.length];
      final fullPath = leaf
          .ancestors()
          .reversed
          .map((n) => n.data.name)
          .join(' / ');
      final isHovered = hovered == fullPath;
      leafPaint.color = isHovered
          ? base
          : base.withValues(alpha: hovered == null ? 0.78 : 0.48);

      final rect = Rect.fromLTWH(leaf.x0, leaf.y0, w, h);
      final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(4));
      canvas.drawRRect(rrect, leafPaint);
      if (isHovered) {
        canvas.drawRRect(rrect, hoverBorder);
      }

      if (w > 40 && h > 22) {
        TextPainter(
            text: TextSpan(
              text: leaf.data.name,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
            textDirection: TextDirection.ltr,
            maxLines: 1,
            ellipsis: '…',
          )
          ..layout(maxWidth: w - 8)
          ..paint(canvas, Offset(leaf.x0 + 5, leaf.y0 + 4));

        if (h > 38) {
          TextPainter(
              text: TextSpan(
                text: _valFmt(leaf.value ?? 0),
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.82),
                  fontSize: 10,
                  fontFamily: 'monospace',
                ),
              ),
              textDirection: TextDirection.ltr,
              maxLines: 1,
              ellipsis: '…',
            )
            ..layout(maxWidth: w - 8)
            ..paint(canvas, Offset(leaf.x0 + 5, leaf.y0 + 18));
        }
      }
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _TreemapPainter oldDelegate) =>
      root != oldDelegate.root || colorScheme != oldDelegate.colorScheme;
}
