// Original code, not ported from D3: Zoomable treemap (@d3/zoomable-treemap).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_ease_port/flutter_d3_ease_port.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_hierarchy_port/flutter_d3_hierarchy_port.dart';
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:material_ui/material_ui.dart';

final class const _TreeNode(
  final String name, {
  final double? value,
  final List<_TreeNode> children = const [],
});

const _TreeNode _zoomTreeData = _TreeNode(
  'd3',
  children: [
    _TreeNode(
      'geo',
      children: [
        _TreeNode(
          'projection',
          children: [
            _TreeNode('albersUsa', value: 4800),
            _TreeNode('orthographic', value: 3900),
            _TreeNode('naturalEarth1', value: 3400),
            _TreeNode('equalEarth', value: 3100),
            _TreeNode('mercator', value: 4200),
          ],
        ),
        _TreeNode(
          'clip',
          children: [
            _TreeNode('antimeridian', value: 3600),
            _TreeNode('circle', value: 3150),
            _TreeNode('rectangle', value: 2700),
            _TreeNode('rejoin', value: 3900),
          ],
        ),
        _TreeNode('path', value: 4100),
        _TreeNode('graticule', value: 2400),
      ],
    ),
    _TreeNode(
      'shape',
      children: [
        _TreeNode(
          'curves',
          children: [
            _TreeNode('catmullRom', value: 3500),
            _TreeNode('monotone', value: 3800),
            _TreeNode('basis', value: 2900),
            _TreeNode('cardinal', value: 2600),
            _TreeNode('natural', value: 2200),
          ],
        ),
        _TreeNode(
          'generators',
          children: [
            _TreeNode('arc', value: 4400),
            _TreeNode('line', value: 3700),
            _TreeNode('area', value: 3300),
            _TreeNode('stack', value: 3100),
            _TreeNode('pie', value: 2100),
          ],
        ),
      ],
    ),
    _TreeNode(
      'hierarchy',
      children: [
        _TreeNode(
          'tiling',
          children: [
            _TreeNode('squarify', value: 4100),
            _TreeNode('binary', value: 3200),
            _TreeNode('resquarify', value: 2900),
            _TreeNode('sliceDice', value: 2400),
          ],
        ),
        _TreeNode('pack', value: 4600),
        _TreeNode('tree', value: 3500),
        _TreeNode('cluster', value: 2600),
        _TreeNode('partition', value: 2800),
      ],
    ),
    _TreeNode(
      'scale',
      children: [
        _TreeNode('linear', value: 4300),
        _TreeNode('log', value: 3100),
        _TreeNode('pow', value: 2400),
        _TreeNode('band', value: 3600),
        _TreeNode('time', value: 3900),
        _TreeNode('sequential', value: 3000),
      ],
    ),
    _TreeNode(
      'color',
      children: [
        _TreeNode('interpolate', value: 4500),
        _TreeNode('chromatic', value: 4100),
        _TreeNode('lab', value: 2900),
        _TreeNode('hcl', value: 2700),
      ],
    ),
    _TreeNode(
      'force',
      children: [
        _TreeNode('manyBody', value: 4200),
        _TreeNode('link', value: 3400),
        _TreeNode('collide', value: 2900),
        _TreeNode('quadtree', value: 3800),
      ],
    ),
  ],
);

final List<Color> _groupPalette = schemeTableau10.toUiColors();

HierarchyNode<_TreeNode> _buildTreeRoot() =>
    hierarchy<_TreeNode>(
        _zoomTreeData,
        (d) => d.children.isEmpty ? null : d.children,
      )
      ..sum((d) => d.value ?? 0)
      ..sort((a, b) => (b.value ?? 0).compareTo(a.value ?? 0));

int _topBranchIndex(HierarchyNode<_TreeNode> node) {
  var curr = node;
  while (curr.depth > 1 && curr.parent != null) {
    curr = curr.parent!;
  }
  final siblings = curr.parent?.children;
  if (siblings == null) return 0;
  final idx = siblings.indexOf(curr);
  return idx < 0 ? 0 : idx;
}

final class const _TiledChild({
  required final HierarchyNode<_TreeNode> node,
  required final Rect rect,
  required final Color color,
});

/// Computes a squarified single-level treemap layout for [focus]'s direct
/// children inside [area].
List<_TiledChild> _layoutDirectChildren(
  HierarchyNode<_TreeNode> focus,
  Rect area,
) {
  final kids = focus.children;
  if (kids == null || kids.isEmpty || area.width <= 1 || area.height <= 1) {
    return const [];
  }
  final shallow =
      hierarchy<HierarchyNode<_TreeNode>>(
          focus,
          (n) => identical(n, focus) ? kids : null,
        )
        ..sum((n) => identical(n, focus) ? 0 : (n.value ?? 0))
        ..sort((a, b) => (b.value ?? 0).compareTo(a.value ?? 0));

  final tiled = treemap<HierarchyNode<_TreeNode>>(
    tile: treemapSquarify.call<HierarchyNode<_TreeNode>>,
    size: (area.width, area.height),
    paddingInnerConst: 2,
    paddingOuterConst: 2,
  )(shallow);

  return [
    for (final c
        in tiled.children ??
            const <HierarchyRectangularNode<HierarchyNode<_TreeNode>>>[])
      _TiledChild(
        node: c.data,
        rect: Rect.fromLTRB(
          area.left + c.x0,
          area.top + c.y0,
          area.left + c.x1,
          area.top + c.y1,
        ),
        color: _groupPalette[_topBranchIndex(c.data) % _groupPalette.length],
      ),
  ];
}

Rect _lerpRect(Rect a, Rect b, double t) => Rect.fromLTRB(
  a.left + (b.left - a.left) * t,
  a.top + (b.top - a.top) * t,
  a.right + (b.right - a.right) * t,
  a.bottom + (b.bottom - a.bottom) * t,
);

/// Projects [childRect] from [fromFrame] into [toFrame] via affine scaling.
Rect _projectRect(Rect childRect, Rect fromFrame, Rect toFrame) {
  final sx = toFrame.width / math.max(1e-3, fromFrame.width);
  final sy = toFrame.height / math.max(1e-3, fromFrame.height);
  return Rect.fromLTRB(
    toFrame.left + (childRect.left - fromFrame.left) * sx,
    toFrame.top + (childRect.top - fromFrame.top) * sy,
    toFrame.left + (childRect.right - fromFrame.left) * sx,
    toFrame.top + (childRect.bottom - fromFrame.top) * sy,
  );
}

Color _contrastOn(Color bg) =>
    bg.computeLuminance() > 0.48 ? const Color(0xFF0F172A) : Colors.white;

/// Live miniature thumbnail for the Zoomable treemap gallery card.
class const ZoomableTreemapThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [ZoomableTreemapThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _ZoomableTreemapThumbnailPainter(colorScheme: scheme),
    );
  }
}

class _ZoomableTreemapThumbnailPainter({required final ColorScheme colorScheme})
    extends CustomPainter {
  /// The hierarchy and the tiles for each size are built once, not on each
  /// thumbnail mount and paint.
  static final HierarchyNode<_TreeNode> _root = _buildTreeRoot();
  static final Map<Rect, List<_TiledChild>> _tileCache =
      <Rect, List<_TiledChild>>{};

  @override
  void paint(Canvas canvas, Size size) {
    const headerH = 14.0;
    final headerRect = Rect.fromLTWH(
      2,
      2,
      math.max(10, size.width - 4),
      headerH,
    );
    final bodyRect = Rect.fromLTRB(
      2,
      headerH + 4,
      math.max(12, size.width - 2),
      math.max(headerH + 10, size.height - 2),
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(headerRect, const Radius.circular(2)),
      Paint()..color = colorScheme.primaryContainer,
    );

    if (_tileCache.length > 8 && !_tileCache.containsKey(bodyRect)) {
      _tileCache.clear();
    }
    final tiles = _tileCache[bodyRect] ??= _layoutDirectChildren(
      _root,
      bodyRect,
    );
    final paint = Paint()..style = PaintingStyle.fill;
    for (final tile in tiles) {
      paint.color = tile.color.withValues(alpha: 0.88);
      canvas.drawRRect(
        RRect.fromRectAndRadius(tile.rect, const Radius.circular(2)),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ZoomableTreemapThumbnailPainter oldDelegate) =>
      colorScheme != oldDelegate.colorScheme;
}

/// Interactive drill-down Zoomable treemap (`@d3/zoomable-treemap`).
class const ZoomableTreemapPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [ZoomableTreemapPage].
  this;

  @override
  State<ZoomableTreemapPage> createState() => _ZoomableTreemapPageState();
}

class _ZoomableTreemapPageState()
    extends State<ZoomableTreemapPage>
    with SingleTickerProviderStateMixin {
  static const double _headerHeight = 36;
  static final d3fmt.NumberFormat _valFmt = d3fmt.format(',.0f');

  final HierarchyNode<_TreeNode> _root = _buildTreeRoot();

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
  );

  late HierarchyNode<_TreeNode> _focus = _root;
  HierarchyNode<_TreeNode>? _prevFocus;
  bool _zoomingIn = true;
  HierarchyNode<_TreeNode>? _hovered;

  void _zoomIn(HierarchyNode<_TreeNode> target) {
    if (target.children == null || target.children!.isEmpty) return;
    _prevFocus = _focus;
    _focus = target;
    _zoomingIn = true;
    _hovered = null;
    _controller
      ..stop()
      ..value = 0
      ..forward();
    setState(() {});
  }

  void _zoomOut([HierarchyNode<_TreeNode>? target]) {
    final dest = target ?? _focus.parent;
    if (dest == null || identical(dest, _focus)) return;
    _prevFocus = _focus;
    _focus = dest;
    _zoomingIn = false;
    _hovered = null;
    _controller
      ..stop()
      ..value = 0
      ..forward();
    setState(() {});
  }

  String _pathOf(HierarchyNode<_TreeNode> node) =>
      node.ancestors().reversed.map((n) => n.data.name).join(' / ');

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final trail = _focus.ancestors().reversed.toList();

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 490,
      controls: Wrap(
        spacing: 6,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          FilledButton.tonalIcon(
            onPressed: _focus.parent == null ? null : _zoomOut,
            icon: const Icon(Icons.zoom_out, size: 16),
            label: const Text('Up One Level'),
          ),
          OutlinedButton.icon(
            onPressed: identical(_focus, _root) ? null : () => _zoomOut(_root),
            icon: const Icon(Icons.home_outlined, size: 16),
            label: const Text('Root'),
          ),
          for (var i = 0; i < trail.length; i++) ...[
            if (i > 0)
              Icon(
                Icons.chevron_right,
                size: 16,
                color: scheme.onSurfaceVariant,
              ),
            ActionChip(
              label: Text(trail[i].data.name),
              backgroundColor: i == trail.length - 1
                  ? scheme.primaryContainer
                  : null,
              onPressed: i == trail.length - 1
                  ? null
                  : () => _zoomOut(trail[i]),
            ),
          ],
        ],
      ),
      readout: Builder(
        builder: (context) {
          final target = _hovered ?? _focus;
          final pct = (_root.value ?? 1) > 0
              ? ((target.value ?? 0) / (_root.value ?? 1) * 100)
              : 0.0;
          final hint = target.children != null && !identical(target, _focus)
              ? 'Click tile to zoom in'
              : _focus.parent != null
              ? 'Click top bar to zoom back up'
              : 'Click any group tile to drill down';
          return Text(
            '${_pathOf(target)} · ${_valFmt(target.value ?? 0)} B '
            '(${pct.toStringAsFixed(1)}%) · $hint',
            style: theme.textTheme.bodySmall?.copyWith(
              fontFamily: 'monospace',
              color: scheme.onSurfaceVariant,
            ),
          );
        },
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          final bodyRect = Rect.fromLTWH(
            0,
            _headerHeight,
            size.width,
            math.max(10, size.height - _headerHeight),
          );
          final tiles = _layoutDirectChildren(_focus, bodyRect);

          HierarchyNode<_TreeNode>? hitAt(Offset pos) {
            if (pos.dy < _headerHeight) return null;
            for (final tile in tiles) {
              if (tile.rect.contains(pos)) return tile.node;
            }
            return null;
          }

          return MouseRegion(
            cursor: SystemMouseCursors.click,
            onHover: (e) {
              final hit = hitAt(e.localPosition);
              if (!identical(hit, _hovered)) {
                setState(() => _hovered = hit);
              }
            },
            onExit: (_) {
              if (_hovered != null) setState(() => _hovered = null);
            },
            child: GestureDetector(
              onTapDown: (d) {
                if (d.localPosition.dy < _headerHeight) {
                  _zoomOut();
                  return;
                }
                final hit = hitAt(d.localPosition);
                if (hit != null && hit.children != null) {
                  _zoomIn(hit);
                }
              },
              child: ClipRect(
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, _) => CustomPaint(
                    size: size,
                    painter: _ZoomableTreemapPainter(
                      focus: _focus,
                      prevFocus: _prevFocus,
                      zoomingIn: _zoomingIn,
                      progress: _prevFocus == null ? 1 : _controller.value,
                      headerHeight: _headerHeight,
                      hovered: _hovered,
                      colorScheme: scheme,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_hierarchy_port (hierarchy, treemap, '
          'treemapSquarify), flutter_d3_scale_chromatic_port '
          '(schemeTableau10), and flutter_d3_ease_port. Tap any group tile '
          'to zoom in, or tap the top breadcrumb bar to zoom back out.',
    );
  }
}

class _ZoomableTreemapPainter({
  required final HierarchyNode<_TreeNode> focus,
  required final HierarchyNode<_TreeNode>? prevFocus,
  required final bool zoomingIn,
  required final double progress,
  required final double headerHeight,
  required final HierarchyNode<_TreeNode>? hovered,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  static final d3fmt.NumberFormat _fmt = d3fmt.format(',.0f');

  @override
  void paint(Canvas canvas, Size size) {
    final bodyRect = Rect.fromLTWH(
      0,
      headerHeight,
      size.width,
      math.max(10, size.height - headerHeight),
    );
    final eased = easeCubicInOut(progress.clamp(0.0, 1.0));

    canvas
      ..save()
      ..clipRect(bodyRect);

    final currTiles = _layoutDirectChildren(focus, bodyRect);
    final prev = prevFocus;

    if (prev != null && progress < 1) {
      final prevTiles = _layoutDirectChildren(prev, bodyRect);
      if (zoomingIn) {
        // Find where `focus` lived inside `prev`.
        final slot = prevTiles
            .where((t) => identical(t.node, focus))
            .firstOrNull
            ?.rect;
        final startFrame = slot ?? bodyRect;
        final animFrame = _lerpRect(startFrame, bodyRect, eased);

        // Scale the old layout outward as it fades out.
        final sx = bodyRect.width / math.max(1e-3, startFrame.width);
        final sy = bodyRect.height / math.max(1e-3, startFrame.height);
        final expandedOuter = Rect.fromLTRB(
          bodyRect.left - (startFrame.left - bodyRect.left) * sx,
          bodyRect.top - (startFrame.top - bodyRect.top) * sy,
          bodyRect.left + (bodyRect.right - startFrame.left) * sx,
          bodyRect.top + (bodyRect.bottom - startFrame.top) * sy,
        );
        final prevFrame = _lerpRect(bodyRect, expandedOuter, eased);
        _paintTiles(
          canvas,
          prevTiles,
          bodyRect,
          prevFrame,
          alpha: (1 - eased).clamp(0.0, 1.0),
          hoveredNode: null,
        );
        _paintTiles(
          canvas,
          currTiles,
          bodyRect,
          animFrame,
          alpha: eased.clamp(0.0, 1.0),
          hoveredNode: null,
        );
      } else {
        // Zooming out: find where `prev` sits inside `focus` (or its ancestor).
        var anchor = prev;
        while (anchor.parent != null && !identical(anchor.parent, focus)) {
          anchor = anchor.parent!;
        }
        final slot = currTiles
            .where((t) => identical(t.node, anchor))
            .firstOrNull
            ?.rect;
        final targetSlot = slot ?? bodyRect;

        final sx = bodyRect.width / math.max(1e-3, targetSlot.width);
        final sy = bodyRect.height / math.max(1e-3, targetSlot.height);
        final expandedNew = Rect.fromLTRB(
          bodyRect.left - (targetSlot.left - bodyRect.left) * sx,
          bodyRect.top - (targetSlot.top - bodyRect.top) * sy,
          bodyRect.left + (bodyRect.right - targetSlot.left) * sx,
          bodyRect.top + (bodyRect.bottom - targetSlot.top) * sy,
        );
        final currFrame = _lerpRect(expandedNew, bodyRect, eased);
        final prevFrame = _lerpRect(bodyRect, targetSlot, eased);

        _paintTiles(
          canvas,
          currTiles,
          bodyRect,
          currFrame,
          alpha: eased.clamp(0.0, 1.0),
          hoveredNode: null,
        );
        _paintTiles(
          canvas,
          prevTiles,
          bodyRect,
          prevFrame,
          alpha: (1 - eased).clamp(0.0, 1.0),
          hoveredNode: null,
        );
      }
    } else {
      _paintTiles(
        canvas,
        currTiles,
        bodyRect,
        bodyRect,
        alpha: 1,
        hoveredNode: hovered,
      );
    }

    canvas.restore();

    // Draw clickable parent breadcrumb bar at top.
    final headerRect = Rect.fromLTWH(0, 0, size.width, headerHeight);
    final canGoUp = focus.parent != null;
    canvas
      ..drawRect(
        headerRect,
        Paint()
          ..color = canGoUp
              ? colorScheme.primaryContainer
              : colorScheme.surfaceContainerHighest,
      )
      ..drawLine(
        Offset(0, headerHeight - 0.5),
        Offset(size.width, headerHeight - 0.5),
        Paint()
          ..color = colorScheme.outlineVariant
          ..strokeWidth = 1,
      );

    final pathStr = focus
        .ancestors()
        .reversed
        .map((n) => n.data.name)
        .join(' / ');
    final headerText = canGoUp
        ? '← $pathStr  (${_fmt(focus.value ?? 0)} B · click to zoom out)'
        : '$pathStr  (${_fmt(focus.value ?? 0)} B)';
    final hp = TextPainter(
      text: TextSpan(
        text: headerText,
        style: TextStyle(
          color: canGoUp
              ? colorScheme.onPrimaryContainer
              : colorScheme.onSurface,
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: math.max(20, size.width - 24));
    hp.paint(canvas, Offset(12, (headerHeight - hp.height) * 0.5));
  }

  void _paintTiles(
    Canvas canvas,
    List<_TiledChild> tiles,
    Rect sourceFrame,
    Rect destFrame, {
    required double alpha,
    required HierarchyNode<_TreeNode>? hoveredNode,
  }) {
    if (alpha <= 0.01) return;
    final fillPaint = Paint()..style = PaintingStyle.fill;
    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..color = colorScheme.surface.withValues(alpha: 0.9 * alpha);

    for (final tile in tiles) {
      final r = _projectRect(tile.rect, sourceFrame, destFrame);
      if (r.width < 1 || r.height < 1) continue;
      final isGroup =
          tile.node.children != null && tile.node.children!.isNotEmpty;
      final isHover = identical(tile.node, hoveredNode);

      final fillColor = isGroup
          ? tile.color.withValues(alpha: (isHover ? 1.0 : 0.88) * alpha)
          : tile.color.withValues(alpha: (isHover ? 0.78 : 0.58) * alpha);
      fillPaint.color = fillColor;
      borderPaint.strokeWidth = isHover ? 2.4 : 1.2;

      canvas
        ..drawRect(r, fillPaint)
        ..drawRect(r, borderPaint);

      if (r.width >= 44 && r.height >= 26) {
        final fg = _contrastOn(tile.color).withValues(alpha: alpha);
        final title = isGroup
            ? '${tile.node.data.name} ▸'
            : tile.node.data.name;
        final tp =
            TextPainter(
                text: TextSpan(
                  text: title,
                  style: TextStyle(
                    color: fg,
                    fontSize: math.min(13.5, math.max(10, r.width * 0.085)),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                textDirection: TextDirection.ltr,
                maxLines: 1,
                ellipsis: '…',
              )
              ..layout(maxWidth: math.max(8, r.width - 14))
              ..paint(canvas, Offset(r.left + 7, r.top + 6));

        if (r.height >= 44) {
          final sub = isGroup
              ? '${_fmt(tile.node.value ?? 0)} B · '
                    '${tile.node.children!.length} items'
              : '${_fmt(tile.node.value ?? 0)} B';
          TextPainter(
              text: TextSpan(
                text: sub,
                style: TextStyle(
                  color: fg.withValues(alpha: 0.82 * alpha),
                  fontSize: 10.5,
                  fontFamily: 'monospace',
                ),
              ),
              textDirection: TextDirection.ltr,
              maxLines: 1,
              ellipsis: '…',
            )
            ..layout(maxWidth: math.max(8, r.width - 14))
            ..paint(canvas, Offset(r.left + 7, r.top + 8 + tp.height));
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ZoomableTreemapPainter oldDelegate) =>
      focus != oldDelegate.focus ||
      prevFocus != oldDelegate.prevFocus ||
      progress != oldDelegate.progress ||
      hovered != oldDelegate.hovered ||
      colorScheme != oldDelegate.colorScheme;
}
