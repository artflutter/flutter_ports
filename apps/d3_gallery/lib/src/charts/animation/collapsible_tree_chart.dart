// Original code, not ported from D3: Collapsible Tree (@d3/collapsible-tree).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_ease_port/flutter_d3_ease_port.dart';
import 'package:flutter_d3_hierarchy_port/flutter_d3_hierarchy_port.dart';
import 'package:flutter_d3_path_port/flutter_d3_path_port.dart' as d3p;
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:flutter_d3_shape_port/flutter_d3_shape_port.dart' as d3s;
import 'package:material_ui/material_ui.dart';

final class const _CollapsibleDatum(
  final String name, {
  final List<_CollapsibleDatum> children = const [],
});

const _CollapsibleDatum _flareCollapsibleData = _CollapsibleDatum(
  'flare',
  children: [
    _CollapsibleDatum(
      'analytics',
      children: [
        _CollapsibleDatum(
          'cluster',
          children: [
            _CollapsibleDatum('Agglomerative'),
            _CollapsibleDatum('Community'),
            _CollapsibleDatum('Hierarchical'),
            _CollapsibleDatum('MergeEdge'),
          ],
        ),
        _CollapsibleDatum(
          'graph',
          children: [
            _CollapsibleDatum('Betweenness'),
            _CollapsibleDatum('LinkDistance'),
            _CollapsibleDatum('MaxFlowMinCut'),
            _CollapsibleDatum('ShortestPaths'),
          ],
        ),
        _CollapsibleDatum(
          'optimization',
          children: [_CollapsibleDatum('AspectRatioBanker')],
        ),
      ],
    ),
    _CollapsibleDatum(
      'animate',
      children: [
        _CollapsibleDatum('Easing'),
        _CollapsibleDatum('Interpolator'),
        _CollapsibleDatum('Scheduler'),
        _CollapsibleDatum('Transition'),
        _CollapsibleDatum('Tween'),
      ],
    ),
    _CollapsibleDatum(
      'data',
      children: [
        _CollapsibleDatum(
          'converters',
          children: [
            _CollapsibleDatum('DelimitedText'),
            _CollapsibleDatum('GraphML'),
            _CollapsibleDatum('JSON'),
          ],
        ),
        _CollapsibleDatum('DataField'),
        _CollapsibleDatum('DataSchema'),
        _CollapsibleDatum('DataSet'),
        _CollapsibleDatum('DataUtil'),
      ],
    ),
    _CollapsibleDatum(
      'physics',
      children: [
        _CollapsibleDatum('DragForce'),
        _CollapsibleDatum('GravityForce'),
        _CollapsibleDatum('NBodyForce'),
        _CollapsibleDatum('Simulation'),
        _CollapsibleDatum('SpringForce'),
      ],
    ),
    _CollapsibleDatum(
      'vis',
      children: [
        _CollapsibleDatum(
          'operator',
          children: [
            _CollapsibleDatum(
              'layout',
              children: [
                _CollapsibleDatum('CirclePacking'),
                _CollapsibleDatum('ForceDirected'),
                _CollapsibleDatum('RadialTree'),
                _CollapsibleDatum('Treemap'),
              ],
            ),
            _CollapsibleDatum(
              'encoder',
              children: [
                _CollapsibleDatum('ColorEncoder'),
                _CollapsibleDatum('ShapeEncoder'),
                _CollapsibleDatum('SizeEncoder'),
              ],
            ),
            _CollapsibleDatum(
              'filter',
              children: [
                _CollapsibleDatum('FisheyeTree'),
                _CollapsibleDatum('GraphDistance'),
                _CollapsibleDatum('Visibility'),
              ],
            ),
          ],
        ),
        _CollapsibleDatum(
          'controls',
          children: [
            _CollapsibleDatum('DragControl'),
            _CollapsibleDatum('HoverControl'),
            _CollapsibleDatum('PanZoomControl'),
          ],
        ),
      ],
    ),
  ],
);

String _nodeKey(HierarchyNode<_CollapsibleDatum> node) =>
    node.ancestors().reversed.map((n) => n.data.name).join(' / ');

int _totalDescendants(_CollapsibleDatum datum) {
  var count = 0;
  for (final child in datum.children) {
    count += 1 + _totalDescendants(child);
  }
  return count;
}

Set<String> _collectInternalKeys(
  _CollapsibleDatum datum,
  String prefix, {
  int minDepth = 0,
  int depth = 0,
}) {
  final key = prefix.isEmpty ? datum.name : '$prefix / ${datum.name}';
  final result = <String>{};
  if (datum.children.isNotEmpty) {
    if (depth >= minDepth) {
      result.add(key);
    }
    for (final child in datum.children) {
      result.addAll(
        _collectInternalKeys(child, key, minDepth: minDepth, depth: depth + 1),
      );
    }
  }
  return result;
}

Set<String> _initialCollapsedKeys() => {
  'flare / analytics / graph',
  'flare / analytics / optimization',
  'flare / data / converters',
  'flare / physics',
  'flare / vis / operator',
  'flare / vis / controls',
};

final class const _NodeGeom({
  required final String key,
  required final String name,
  required final String? parentKey,
  required final int depth,
  required final bool hasChildren,
  required final bool isCollapsed,
  required final int hiddenCount,
  required final double x,
  required final double y,
});

final class const _LinkGeom({
  required final String sourceKey,
  required final String targetKey,
  required final double sx,
  required final double sy,
  required final double tx,
  required final double ty,
});

Map<String, _NodeGeom> _layoutCollapsibleTree(
  Size innerSize,
  Set<String> collapsed,
) {
  final keyByDatum = <_CollapsibleDatum, String>{};
  void assignKeys(_CollapsibleDatum datum, String prefix) {
    final k = prefix.isEmpty ? datum.name : '$prefix / ${datum.name}';
    keyByDatum[datum] = k;
    for (final c in datum.children) {
      assignKeys(c, k);
    }
  }

  assignKeys(_flareCollapsibleData, '');

  final root = hierarchy<_CollapsibleDatum>(_flareCollapsibleData, (d) {
    final k = keyByDatum[d]!;
    if (d.children.isEmpty || collapsed.contains(k)) return null;
    return d.children;
  });

  final laid = tree<_CollapsibleDatum>(
    size: (
      math.max<double>(24, innerSize.height),
      math.max<double>(24, innerSize.width),
    ),
  )(root);

  final result = <String, _NodeGeom>{};
  for (final n in laid.descendants()) {
    final k = _nodeKey(n);
    final hasChildren = n.data.children.isNotEmpty;
    final isCollapsed = hasChildren && collapsed.contains(k);
    result[k] = _NodeGeom(
      key: k,
      name: n.data.name,
      parentKey: n.parent == null ? null : _nodeKey(n.parent!),
      depth: n.depth,
      hasChildren: hasChildren,
      isCollapsed: isCollapsed,
      hiddenCount: isCollapsed ? _totalDescendants(n.data) : 0,
      x: n.x,
      y: n.y,
    );
  }
  return result;
}

final Color Function(double) _depthPalette = interpolateViridis
    .toUiColorInterpolator();

Color _nodeDepthColor(int depth, {required bool isDark}) {
  final t = (depth / 4).clamp(0.0, 1.0);
  return _depthPalette(isDark ? 0.35 + t * 0.55 : 0.14 + t * 0.65);
}

/// Static miniature thumbnail for the Collapsible Tree gallery card.
class const CollapsibleTreeThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [CollapsibleTreeThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _CollapsibleTreeThumbnailPainter(
        colorScheme: Theme.of(context).colorScheme,
      ),
    );
  }
}

class _CollapsibleTreeThumbnailPainter({required final ColorScheme colorScheme})
    extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const padX = 12.0;
    const padY = 8.0;
    final inner = Size(
      math.max<double>(20, size.width - padX * 2),
      math.max<double>(20, size.height - padY * 2),
    );
    final nodes = _layoutCollapsibleTree(inner, _initialCollapsedKeys());
    final isDark = colorScheme.brightness == Brightness.dark;

    final linkGen = d3s.linkHorizontal<_LinkGeom, (double, double)>()
      ..source = ((l) => (l.sx, l.sy))
      ..target = ((l) => (l.tx, l.ty))
      ..x = ((p) => padX + p.$2)
      ..y = ((p) => padY + p.$1);

    final linkPaint = Paint()
      ..color = colorScheme.outlineVariant
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;

    for (final node in nodes.values) {
      final parentKey = node.parentKey;
      if (parentKey == null) continue;
      final parent = nodes[parentKey];
      if (parent == null) continue;
      final ctx = d3p.uiPathContext();
      linkGen
        ..context = ctx
        ..call(
          _LinkGeom(
            sourceKey: parent.key,
            targetKey: node.key,
            sx: parent.x,
            sy: parent.y,
            tx: node.x,
            ty: node.y,
          ),
        );
      canvas.drawPath(ctx.path, linkPaint);
    }

    final fillPaint = Paint()..style = PaintingStyle.fill;
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    for (final node in nodes.values) {
      final center = Offset(padX + node.y, padY + node.x);
      final c = _nodeDepthColor(node.depth, isDark: isDark);
      if (node.isCollapsed) {
        fillPaint.color = c;
        canvas.drawCircle(center, 3.4, fillPaint);
      } else if (node.hasChildren) {
        fillPaint.color = colorScheme.surfaceContainerLowest;
        ringPaint.color = c;
        canvas
          ..drawCircle(center, 3, fillPaint)
          ..drawCircle(center, 3, ringPaint);
      } else {
        fillPaint.color = c.withValues(alpha: 0.78);
        canvas.drawCircle(center, 2.1, fillPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _CollapsibleTreeThumbnailPainter oldDelegate) =>
      colorScheme != oldDelegate.colorScheme;
}

final class const _CollapsibleHover({
  required final String key,
  required final String name,
  required final int depth,
  required final bool hasChildren,
  required final bool isCollapsed,
  required final int hiddenCount,
});

/// Interactive Collapsible Tree visualization (`@d3/collapsible-tree`).
class const CollapsibleTreePage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [CollapsibleTreePage].
  this;

  @override
  State<CollapsibleTreePage> createState() => _CollapsibleTreePageState();
}

class _CollapsibleTreePageState()
    extends State<CollapsibleTreePage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 560),
  );

  Set<String> _collapsed = _initialCollapsedKeys();
  Map<String, _NodeGeom> _fromNodes = const {};
  Map<String, _NodeGeom> _toNodes = const {};
  Size _lastInnerSize = Size.zero;
  String? _pivotKey;

  final ValueNotifier<_CollapsibleHover?> _hovered =
      ValueNotifier<_CollapsibleHover?>(null);

  @override
  void dispose() {
    _controller.dispose();
    _hovered.dispose();
    super.dispose();
  }

  Map<String, _NodeGeom> _currentInterpolated() {
    if (_fromNodes.isEmpty) return _toNodes;
    final t = easeCubicInOut(_controller.value);
    if (t >= 1) return _toNodes;

    final result = <String, _NodeGeom>{};
    for (final entry in _toNodes.entries) {
      final to = entry.value;
      final from = _fromNodes[entry.key] ?? _findAnchor(_fromNodes, to);
      result[entry.key] = _NodeGeom(
        key: to.key,
        name: to.name,
        parentKey: to.parentKey,
        depth: to.depth,
        hasChildren: to.hasChildren,
        isCollapsed: to.isCollapsed,
        hiddenCount: to.hiddenCount,
        x: from.x + (to.x - from.x) * t,
        y: from.y + (to.y - from.y) * t,
      );
    }
    return result;
  }

  _NodeGeom _findAnchor(Map<String, _NodeGeom> source, _NodeGeom target) {
    if (_pivotKey != null && source.containsKey(_pivotKey)) {
      return source[_pivotKey]!;
    }
    var k = target.parentKey;
    while (k != null) {
      final match = source[k];
      if (match != null) return match;
      final idx = k.lastIndexOf(' / ');
      k = idx > 0 ? k.substring(0, idx) : null;
    }
    return source['flare'] ?? target;
  }

  void _transitionTo(Set<String> nextCollapsed, {String? pivotKey}) {
    final snapshot = _currentInterpolated();
    final nextLayout = _lastInnerSize == Size.zero
        ? const <String, _NodeGeom>{}
        : _layoutCollapsibleTree(_lastInnerSize, nextCollapsed);
    setState(() {
      _collapsed = nextCollapsed;
      _pivotKey = pivotKey;
      _fromNodes = snapshot;
      _toNodes = nextLayout;
    });
    _controller
      ..value = 0
      ..forward();
  }

  void _toggleNode(String key) {
    final next = Set<String>.of(_collapsed);
    if (next.contains(key)) {
      next.remove(key);
    } else {
      next.add(key);
    }
    _transitionTo(next, pivotKey: key);
  }

  void _expandAll() {
    _transitionTo(<String>{}, pivotKey: 'flare');
  }

  void _collapseAll() {
    final allDepth1Plus = _collectInternalKeys(
      _flareCollapsibleData,
      '',
      minDepth: 1,
    );
    _transitionTo(allDepth1Plus, pivotKey: 'flare');
  }

  void _resetDefault() {
    _transitionTo(_initialCollapsedKeys(), pivotKey: 'flare');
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
          FilledButton.tonalIcon(
            onPressed: _expandAll,
            icon: const Icon(Icons.unfold_more, size: 18),
            label: const Text('Expand all'),
          ),
          OutlinedButton.icon(
            onPressed: _collapseAll,
            icon: const Icon(Icons.unfold_less, size: 18),
            label: const Text('Collapse all'),
          ),
          OutlinedButton.icon(
            onPressed: _resetDefault,
            icon: const Icon(Icons.refresh, size: 16),
            label: const Text('Default'),
          ),
          Text(
            _toNodes.isEmpty ? '' : '${_toNodes.length} visible nodes',
            style: theme.textTheme.labelMedium?.copyWith(
              color: scheme.onSurfaceVariant,
              fontFamily: 'monospace',
            ),
          ),
        ],
      ),
      readout: ValueListenableBuilder<_CollapsibleHover?>(
        valueListenable: _hovered,
        builder: (context, info, _) {
          if (info == null) {
            return Text(
              'Click any filled or ringed internal node to smoothly expand or '
              'collapse its subtree. Hover to inspect.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            );
          }
          final status = !info.hasChildren
              ? 'leaf'
              : info.isCollapsed
              ? 'collapsed (${info.hiddenCount} hidden) · click to expand'
              : 'expanded · click to collapse';
          return Wrap(
            spacing: 12,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                info.key.replaceAll(' / ', ' › '),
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
                status,
                style: theme.textTheme.labelMedium?.copyWith(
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
          const padLeft = 56.0;
          const padRight = 116.0;
          const padY = 24.0;
          final innerSize = Size(
            math.max<double>(40, size.width - padLeft - padRight),
            math.max<double>(40, size.height - padY * 2),
          );

          if (_lastInnerSize != innerSize) {
            _lastInnerSize = innerSize;
            _toNodes = _layoutCollapsibleTree(innerSize, _collapsed);
            _fromNodes = _toNodes;
          }

          _NodeGeom? hitTestNode(Offset local) {
            final current = _currentInterpolated();
            _NodeGeom? nearest;
            var bestDist2 = 24.0 * 24.0;
            for (final n in current.values) {
              final dx = local.dx - (padLeft + n.y);
              final dy = local.dy - (padY + n.x);
              final d2 = dx * dx + dy * dy;
              if (d2 < bestDist2) {
                bestDist2 = d2;
                nearest = n;
              }
            }
            return nearest;
          }

          void handleHover(Offset local) {
            final n = hitTestNode(local);
            if (n == null) {
              _hovered.value = null;
              return;
            }
            _hovered.value = _CollapsibleHover(
              key: n.key,
              name: n.name,
              depth: n.depth,
              hasChildren: n.hasChildren,
              isCollapsed: n.isCollapsed,
              hiddenCount: n.hiddenCount,
            );
          }

          void handleTap(Offset local) {
            final n = hitTestNode(local);
            if (n == null) return;
            handleHover(local);
            if (n.hasChildren) {
              _toggleNode(n.key);
            }
          }

          return MouseRegion(
            cursor: SystemMouseCursors.click,
            onHover: (e) => handleHover(e.localPosition),
            onExit: (_) => _hovered.value = null,
            child: GestureDetector(
              onTapDown: (d) => handleTap(d.localPosition),
              child: CustomPaint(
                size: size,
                painter: _CollapsibleTreePainter(
                  fromNodes: _fromNodes,
                  toNodes: _toNodes,
                  pivotKey: _pivotKey,
                  padLeft: padLeft,
                  padY: padY,
                  animation: _controller,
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
          '(uiPathContext), flutter_d3_ease_port (easeCubicInOut), and '
          'flutter_d3_scale_chromatic_port (interpolateViridis).',
    );
  }
}

class _CollapsibleTreePainter({
  required final Map<String, _NodeGeom> fromNodes,
  required final Map<String, _NodeGeom> toNodes,
  required final String? pivotKey,
  required final double padLeft,
  required final double padY,
  required final Animation<double> animation,
  required final ValueNotifier<_CollapsibleHover?> hovered,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  this : super(repaint: Listenable.merge([animation, hovered]));

  _NodeGeom _anchorFor(Map<String, _NodeGeom> map, _NodeGeom node) {
    if (pivotKey != null && map.containsKey(pivotKey)) {
      return map[pivotKey]!;
    }
    var k = node.parentKey;
    while (k != null) {
      final match = map[k];
      if (match != null) return match;
      final idx = k.lastIndexOf(' / ');
      k = idx > 0 ? k.substring(0, idx) : null;
    }
    return map['flare'] ?? node;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final t = easeCubicInOut(animation.value.clamp(0.0, 1.0));
    final isDark = colorScheme.brightness == Brightness.dark;
    final hoveredKey = hovered.value?.key;

    final linkGen = d3s.linkHorizontal<_LinkGeom, (double, double)>()
      ..source = ((l) => (l.sx, l.sy))
      ..target = ((l) => (l.tx, l.ty))
      ..x = ((p) => padLeft + p.$2)
      ..y = ((p) => padY + p.$1);

    // Draw exiting nodes & links fading back toward the collapsed parent.
    if (t < 0.999 && fromNodes.isNotEmpty) {
      final exitAlpha = (1 - t).clamp(0.0, 1.0);
      final exitLinkPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = colorScheme.outlineVariant.withValues(alpha: exitAlpha * 0.7);
      final exitDotPaint = Paint()..style = PaintingStyle.fill;

      for (final entry in fromNodes.entries) {
        if (toNodes.containsKey(entry.key)) continue;
        final from = entry.value;
        final dest = _anchorFor(toNodes, from);
        final x = from.x + (dest.x - from.x) * t;
        final y = from.y + (dest.y - from.y) * t;
        final parent = from.parentKey == null
            ? null
            : toNodes[from.parentKey] ?? fromNodes[from.parentKey];
        if (parent != null) {
          final pDest = toNodes[parent.key] ?? dest;
          final pFrom = fromNodes[parent.key] ?? parent;
          final px = pFrom.x + (pDest.x - pFrom.x) * t;
          final py = pFrom.y + (pDest.y - pFrom.y) * t;
          final ctx = d3p.uiPathContext();
          linkGen
            ..context = ctx
            ..call(
              _LinkGeom(
                sourceKey: parent.key,
                targetKey: from.key,
                sx: px,
                sy: py,
                tx: x,
                ty: y,
              ),
            );
          canvas.drawPath(ctx.path, exitLinkPaint);
        }
        exitDotPaint.color = _nodeDepthColor(
          from.depth,
          isDark: isDark,
        ).withValues(alpha: exitAlpha * 0.85);
        canvas.drawCircle(Offset(padLeft + y, padY + x), 3.6, exitDotPaint);
      }
    }

    // Compute interpolated positions for active/entering nodes.
    final activePos = <String, (double, double, double)>{};
    for (final entry in toNodes.entries) {
      final to = entry.value;
      final existed = fromNodes.containsKey(entry.key);
      final from = fromNodes[entry.key] ?? _anchorFor(fromNodes, to);
      final x = from.x + (to.x - from.x) * t;
      final y = from.y + (to.y - from.y) * t;
      final alpha = existed ? 1.0 : t;
      activePos[entry.key] = (x, y, alpha);
    }

    // Draw active links.
    final linkPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    for (final node in toNodes.values) {
      final parentKey = node.parentKey;
      if (parentKey == null) continue;
      final src = activePos[parentKey];
      final dst = activePos[node.key];
      if (src == null || dst == null) continue;
      final isHot = hoveredKey == node.key || hoveredKey == parentKey;
      linkPaint
        ..strokeWidth = isHot ? 2.4 : 1.5
        ..color = isHot
            ? colorScheme.primary.withValues(alpha: dst.$3)
            : colorScheme.outlineVariant.withValues(alpha: dst.$3 * 0.85);
      final ctx = d3p.uiPathContext();
      linkGen
        ..context = ctx
        ..call(
          _LinkGeom(
            sourceKey: parentKey,
            targetKey: node.key,
            sx: src.$1,
            sy: src.$2,
            tx: dst.$1,
            ty: dst.$2,
          ),
        );
      canvas.drawPath(ctx.path, linkPaint);
    }

    // Draw nodes and crisp labels.
    final fillPaint = Paint()..style = PaintingStyle.fill;
    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final haloPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..color = colorScheme.surfaceContainerLowest;

    for (final node in toNodes.values) {
      final pos = activePos[node.key];
      if (pos == null) continue;
      final cx = padLeft + pos.$2;
      final cy = padY + pos.$1;
      final alpha = pos.$3;
      final isHot = hoveredKey == node.key;
      final accent = isHot
          ? colorScheme.primary
          : _nodeDepthColor(node.depth, isDark: isDark);
      final center = Offset(cx, cy);
      final radius = isHot
          ? 6.2
          : node.isCollapsed
          ? 5.5
          : node.hasChildren
          ? 4.8
          : 3.6;

      canvas.drawCircle(center, radius + 1.4, haloPaint);
      if (node.isCollapsed) {
        fillPaint.color = accent.withValues(alpha: alpha);
        canvas.drawCircle(center, radius, fillPaint);
      } else if (node.hasChildren) {
        fillPaint.color = colorScheme.surfaceContainerLowest.withValues(
          alpha: alpha,
        );
        strokePaint.color = accent.withValues(alpha: alpha);
        canvas
          ..drawCircle(center, radius, fillPaint)
          ..drawCircle(center, radius, strokePaint);
      } else {
        fillPaint.color = accent.withValues(alpha: alpha * 0.85);
        canvas.drawCircle(center, radius, fillPaint);
      }

      final labelText = node.isCollapsed
          ? '${node.name} (+${node.hiddenCount})'
          : node.name;
      final placeRight = !node.hasChildren || node.isCollapsed;
      final tp = TextPainter(
        text: TextSpan(
          text: labelText,
          style: TextStyle(
            color:
                (isHot
                        ? colorScheme.primary
                        : node.isCollapsed
                        ? colorScheme.onSurface
                        : colorScheme.onSurface.withValues(alpha: 0.9))
                    .withValues(alpha: alpha),
            fontSize: node.hasChildren ? 11 : 10.5,
            fontWeight: isHot || node.hasChildren
                ? FontWeight.w700
                : FontWeight.w400,
          ),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout();

      final labelX = placeRight ? cx + radius + 5 : cx - radius - tp.width - 5;
      tp.paint(canvas, Offset(labelX, cy - tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant _CollapsibleTreePainter oldDelegate) =>
      fromNodes != oldDelegate.fromNodes ||
      toNodes != oldDelegate.toNodes ||
      colorScheme != oldDelegate.colorScheme;
}
