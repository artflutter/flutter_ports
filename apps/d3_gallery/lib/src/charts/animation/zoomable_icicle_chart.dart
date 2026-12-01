// Original code, not ported from D3: Zoomable Icicle (@d3/zoomable-icicle).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_ease_port/flutter_d3_ease_port.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_hierarchy_port/flutter_d3_hierarchy_port.dart';
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:material_ui/material_ui.dart';

final class const _ZoomIcicleNode(
  final String name, {
  final double? value,
  final List<_ZoomIcicleNode> children = const [],
});

const _ZoomIcicleNode _flareZoomIcicleTree = _ZoomIcicleNode(
  'flare',
  children: [
    _ZoomIcicleNode(
      'vis',
      children: [
        _ZoomIcicleNode(
          'operator',
          children: [
            _ZoomIcicleNode(
              'layout',
              children: [
                _ZoomIcicleNode('CirclePacking', value: 12003),
                _ZoomIcicleNode('ForceDirected', value: 10411),
                _ZoomIcicleNode('RadialTree', value: 9354),
                _ZoomIcicleNode('Treemap', value: 9191),
                _ZoomIcicleNode('AxisLayout', value: 6725),
                _ZoomIcicleNode('IcicleTree', value: 4864),
              ],
            ),
            _ZoomIcicleNode(
              'encoder',
              children: [
                _ZoomIcicleNode('PropertyEncoder', value: 4138),
                _ZoomIcicleNode('ColorEncoder', value: 3179),
                _ZoomIcicleNode('SizeEncoder', value: 1830),
                _ZoomIcicleNode('ShapeEncoder', value: 1690),
              ],
            ),
            _ZoomIcicleNode(
              'filter',
              children: [
                _ZoomIcicleNode('FisheyeTree', value: 5219),
                _ZoomIcicleNode('Visibility', value: 3509),
                _ZoomIcicleNode('GraphDistance', value: 3165),
              ],
            ),
          ],
        ),
        _ZoomIcicleNode(
          'data',
          children: [
            _ZoomIcicleNode('DataList', value: 19788),
            _ZoomIcicleNode('NodeSprite', value: 19382),
            _ZoomIcicleNode('DataSprite', value: 10349),
            _ZoomIcicleNode('TreeBuilder', value: 9930),
            _ZoomIcicleNode('EdgeSprite', value: 3301),
          ],
        ),
      ],
    ),
    _ZoomIcicleNode(
      'analytics',
      children: [
        _ZoomIcicleNode(
          'graph',
          children: [
            _ZoomIcicleNode('MaxFlowMinCut', value: 7840),
            _ZoomIcicleNode('ShortestPaths', value: 5914),
            _ZoomIcicleNode('LinkDistance', value: 5731),
            _ZoomIcicleNode('Betweenness', value: 3534),
            _ZoomIcicleNode('SpanningTree', value: 3416),
          ],
        ),
        _ZoomIcicleNode(
          'cluster',
          children: [
            _ZoomIcicleNode('Hierarchical', value: 6714),
            _ZoomIcicleNode('Agglomerative', value: 3938),
            _ZoomIcicleNode('Community', value: 3812),
          ],
        ),
        _ZoomIcicleNode('AspectRatioBanker', value: 7074),
      ],
    ),
    _ZoomIcicleNode(
      'animate',
      children: [
        _ZoomIcicleNode('Easing', value: 17010),
        _ZoomIcicleNode('Transition', value: 9201),
        _ZoomIcicleNode('Interpolator', value: 8746),
        _ZoomIcicleNode('Tween', value: 6006),
        _ZoomIcicleNode('Scheduler', value: 5593),
      ],
    ),
    _ZoomIcicleNode(
      'physics',
      children: [
        _ZoomIcicleNode('NBodyForce', value: 10498),
        _ZoomIcicleNode('Simulation', value: 9983),
        _ZoomIcicleNode('Particle', value: 2822),
        _ZoomIcicleNode('SpringForce', value: 1681),
        _ZoomIcicleNode('GravityForce', value: 1336),
      ],
    ),
    _ZoomIcicleNode(
      'query',
      children: [
        _ZoomIcicleNode('Query', value: 13896),
        _ZoomIcicleNode('Expression', value: 5130),
        _ZoomIcicleNode('Aggregate', value: 1616),
        _ZoomIcicleNode('Range', value: 1594),
      ],
    ),
    _ZoomIcicleNode(
      'display',
      children: [
        _ZoomIcicleNode('TextSprite', value: 10066),
        _ZoomIcicleNode('DirtySprite', value: 8833),
        _ZoomIcicleNode('RectSprite', value: 3623),
        _ZoomIcicleNode('LineSprite', value: 1732),
      ],
    ),
  ],
);

String _zoomIcicleKey(HierarchyNode<_ZoomIcicleNode> node) =>
    node.ancestors().reversed.map((n) => n.data.name).join(' / ');

int _zoomIcicleBranchIndex(HierarchyNode<_ZoomIcicleNode> node) {
  var current = node;
  while (current.depth > 1 && current.parent != null) {
    current = current.parent!;
  }
  final siblings = current.parent?.children;
  if (siblings == null) return 0;
  final idx = siblings.indexOf(current);
  return idx < 0 ? 0 : idx;
}

HierarchyRectangularNode<_ZoomIcicleNode> _buildPartitionRoot() {
  final root =
      hierarchy<_ZoomIcicleNode>(
          _flareZoomIcicleTree,
          (d) => d.children.isEmpty ? null : d.children,
        )
        ..sum((d) => d.value ?? 0)
        ..sort((a, b) {
          final byHeight = b.height.compareTo(a.height);
          return byHeight != 0
              ? byHeight
              : (b.value ?? 0).compareTo(a.value ?? 0);
        });

  // Normalized coordinates: x in [0, 1] (vertical), y in [0, depthLevels].
  return partition<_ZoomIcicleNode>(size: (1, (root.height + 1).toDouble()))(
    root,
  );
}

final class const _IcicleTargetRect({
  required final double x0,
  required final double x1,
  required final double y0,
  required final double y1,
});

_IcicleTargetRect _targetForFocus(
  HierarchyRectangularNode<_ZoomIcicleNode> node,
  HierarchyRectangularNode<_ZoomIcicleNode> focus,
) {
  final spanX = math.max<double>(1e-9, focus.x1 - focus.x0);
  return _IcicleTargetRect(
    x0: (node.x0 - focus.x0) / spanX,
    x1: (node.x1 - focus.x0) / spanX,
    y0: node.y0 - focus.y0,
    y1: node.y1 - focus.y0,
  );
}

_IcicleTargetRect _lerpTarget(
  _IcicleTargetRect a,
  _IcicleTargetRect b,
  double t,
) => _IcicleTargetRect(
  x0: a.x0 + (b.x0 - a.x0) * t,
  x1: a.x1 + (b.x1 - a.x1) * t,
  y0: a.y0 + (b.y0 - a.y0) * t,
  y1: a.y1 + (b.y1 - a.y1) * t,
);

/// Static miniature thumbnail for the Zoomable Icicle gallery card.
class const ZoomableIcicleThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [ZoomableIcicleThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _ZoomableIcicleThumbnailPainter(
        rootColor: scheme.surfaceContainerHigh,
      ),
    );
  }
}

class _ZoomableIcicleThumbnailPainter({required final Color rootColor})
    extends CustomPainter {
  static final HierarchyRectangularNode<_ZoomIcicleNode> _root =
      _buildPartitionRoot();
  static final List<Color> _palette = schemeTableau10.toUiColors();

  @override
  void paint(Canvas canvas, Size size) {
    const pad = 4.0;
    final w = math.max<double>(10, size.width - pad * 2);
    final h = math.max<double>(10, size.height - pad * 2);
    final colW = w / 3;
    final paint = Paint()..style = PaintingStyle.fill;

    canvas
      ..save()
      ..translate(pad, pad)
      ..clipRect(Rect.fromLTWH(0, 0, w, h));

    for (final node in _root.descendants()) {
      if (node.y0 >= 3) continue;
      final left = node.y0 * colW;
      final right = node.y1 * colW - 1.2;
      final top = node.x0 * h;
      final bottom = node.x1 * h - 1.2;
      if (right <= left || bottom <= top) continue;

      if (node.depth == 0) {
        paint.color = rootColor;
      } else {
        final base = _palette[_zoomIcicleBranchIndex(node) % _palette.length];
        final alpha = (0.9 - (node.depth - 1) * 0.14).clamp(0.45, 0.9);
        paint.color = base.withValues(alpha: alpha);
      }
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(left, top, right, bottom),
          const Radius.circular(1.5),
        ),
        paint,
      );
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ZoomableIcicleThumbnailPainter oldDelegate) =>
      rootColor != oldDelegate.rootColor;
}

/// Interactive Zoomable Icicle visualization (`@d3/zoomable-icicle`).
class const ZoomableIciclePage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [ZoomableIciclePage].
  this;

  @override
  State<ZoomableIciclePage> createState() => _ZoomableIciclePageState();
}

class _ZoomableIciclePageState()
    extends State<ZoomableIciclePage>
    with SingleTickerProviderStateMixin {
  late final HierarchyRectangularNode<_ZoomIcicleNode> _root =
      _buildPartitionRoot();
  late final List<HierarchyRectangularNode<_ZoomIcicleNode>> _nodes = _root
      .descendants();
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 680),
  );

  late HierarchyRectangularNode<_ZoomIcicleNode> _focus = _root;
  late List<_IcicleTargetRect> _fromRects = [
    for (final n in _nodes) _targetForFocus(n, _root),
  ];
  late List<_IcicleTargetRect> _toRects = List<_IcicleTargetRect>.of(
    _fromRects,
  );

  final ValueNotifier<int?> _hoveredIdx = ValueNotifier<int?>(null);
  final d3fmt.NumberFormat _valFmt = d3fmt.format(',.0f');
  final d3fmt.NumberFormat _pctFmt = d3fmt.format('.1%');

  @override
  void dispose() {
    _controller.dispose();
    _hoveredIdx.dispose();
    super.dispose();
  }

  void _zoomTo(HierarchyRectangularNode<_ZoomIcicleNode> target) {
    final t = easeCubicInOut(_controller.value.clamp(0.0, 1.0));
    final currentSnapshot = [
      for (var i = 0; i < _nodes.length; i++)
        _lerpTarget(_fromRects[i], _toRects[i], t),
    ];
    final nextTargets = [for (final n in _nodes) _targetForFocus(n, target)];
    setState(() {
      _focus = target;
      _fromRects = currentSnapshot;
      _toRects = nextTargets;
    });
    _controller
      ..value = 0
      ..forward();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final crumbs = _focus.ancestors().reversed.toList();
    final total = _root.value ?? 1;
    final focusVal = _focus.value ?? total;

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 500,
      controls: Wrap(
        spacing: 6,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (_focus != _root)
            OutlinedButton.icon(
              onPressed: () => _zoomTo(_focus.parent ?? _root),
              icon: const Icon(Icons.arrow_back, size: 16),
              label: const Text('Zoom out'),
            ),
          for (var i = 0; i < crumbs.length; i++) ...[
            if (i > 0)
              Icon(
                Icons.chevron_right,
                size: 16,
                color: scheme.onSurfaceVariant,
              ),
            ChoiceChip(
              label: Text(crumbs[i].data.name),
              selected: i == crumbs.length - 1,
              onSelected: (_) => _zoomTo(crumbs[i]),
            ),
          ],
          if (_focus != _root) ...[
            const SizedBox(width: 4),
            TextButton(
              onPressed: () => _zoomTo(_root),
              child: const Text('Reset'),
            ),
          ],
        ],
      ),
      readout: ValueListenableBuilder<int?>(
        valueListenable: _hoveredIdx,
        builder: (context, idx, _) {
          if (idx == null) {
            return Text(
              'Click any rectangle to zoom into that subtree. Click the '
              'leftmost focused column to zoom back up.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            );
          }
          final node = _nodes[idx];
          final v = node.value ?? 0;
          return Wrap(
            spacing: 12,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                _zoomIcicleKey(node).replaceAll(' / ', ' › '),
                style: theme.textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '${_valFmt(v)} B · ${_pctFmt(v / focusVal)} of view '
                '(${_pctFmt(v / total)} total)',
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
          const pad = 10.0;
          final w = math.max<double>(40, size.width - pad * 2);
          final h = math.max<double>(40, size.height - pad * 2);
          final colW = w / 3;

          int? hitIndex(Offset local) {
            final px = local.dx - pad;
            final py = local.dy - pad;
            if (px < 0 || px > w || py < 0 || py > h) return null;
            final t = easeCubicInOut(_controller.value.clamp(0.0, 1.0));
            for (var i = _nodes.length - 1; i >= 0; i--) {
              final r = _lerpTarget(_fromRects[i], _toRects[i], t);
              final rect = Rect.fromLTRB(
                r.y0 * colW,
                r.x0 * h,
                r.y1 * colW,
                r.x1 * h,
              );
              if (rect.contains(Offset(px, py))) {
                return i;
              }
            }
            return null;
          }

          return MouseRegion(
            cursor: SystemMouseCursors.click,
            onHover: (e) => _hoveredIdx.value = hitIndex(e.localPosition),
            onExit: (_) => _hoveredIdx.value = null,
            child: GestureDetector(
              onTapDown: (d) {
                final idx = hitIndex(d.localPosition);
                if (idx == null) return;
                final clicked = _nodes[idx];
                if (clicked == _focus) {
                  _zoomTo(_focus.parent ?? _root);
                } else {
                  _zoomTo(clicked);
                }
              },
              child: CustomPaint(
                size: size,
                painter: _ZoomableIciclePainter(
                  nodes: _nodes,
                  fromRects: _fromRects,
                  toRects: _toRects,
                  focus: _focus,
                  padding: pad,
                  animation: _controller,
                  hoveredIdx: _hoveredIdx,
                  colorScheme: scheme,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_hierarchy_port (hierarchy, partition), '
          'flutter_d3_ease_port (easeCubicInOut), '
          'flutter_d3_scale_chromatic_port (schemeTableau10), and '
          'flutter_d3_format_port.',
    );
  }
}

class _ZoomableIciclePainter({
  required final List<HierarchyRectangularNode<_ZoomIcicleNode>> nodes,
  required final List<_IcicleTargetRect> fromRects,
  required final List<_IcicleTargetRect> toRects,
  required final HierarchyRectangularNode<_ZoomIcicleNode> focus,
  required final double padding,
  required final Animation<double> animation,
  required final ValueNotifier<int?> hoveredIdx,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  this : super(repaint: Listenable.merge([animation, hoveredIdx]));

  static final List<Color> _palette = schemeTableau10.toUiColors();
  static final d3fmt.NumberFormat _valFmt = d3fmt.format(',.0f');

  @override
  void paint(Canvas canvas, Size size) {
    final w = math.max<double>(40, size.width - padding * 2);
    final h = math.max<double>(40, size.height - padding * 2);
    final colW = w / 3;
    final t = easeCubicInOut(animation.value.clamp(0.0, 1.0));
    final hovered = hoveredIdx.value;

    canvas
      ..save()
      ..translate(padding, padding)
      ..clipRect(Rect.fromLTWH(0, 0, w, h));

    final fillPaint = Paint()..style = PaintingStyle.fill;
    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = colorScheme.onSurface;

    for (var i = 0; i < nodes.length; i++) {
      final node = nodes[i];
      final r = _lerpTarget(fromRects[i], toRects[i], t);
      final left = r.y0 * colW;
      final right = r.y1 * colW - 1.5;
      final top = r.x0 * h;
      final bottom = r.x1 * h - 1.5;
      if (right <= 0 || left >= w || bottom <= 0 || top >= h) continue;
      final rect = Rect.fromLTRB(left, top, right, bottom);
      if (rect.width <= 1 || rect.height <= 1) continue;

      final isHovered = hovered == i;
      final isFocus = node == focus;

      final Color cellColor;
      if (node.depth == 0) {
        cellColor = colorScheme.surfaceContainerHigh;
      } else {
        final base = _palette[_zoomIcicleBranchIndex(node) % _palette.length];
        final baseAlpha = (0.92 - (node.depth - 1) * 0.12).clamp(0.5, 0.92);
        cellColor = base.withValues(alpha: isHovered ? 1.0 : baseAlpha);
      }

      fillPaint.color = cellColor;
      final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(3));
      canvas.drawRRect(rrect, fillPaint);

      if (isHovered) {
        canvas.drawRRect(rrect, borderPaint);
      }

      // Draw cell label clipped to visible viewport portion.
      final visRect = rect.intersect(Rect.fromLTWH(0, 0, w, h));
      if (visRect.width > 34 && visRect.height > 15) {
        final textAlpha = ((visRect.height - 14) / 10).clamp(0.0, 1.0);
        final textColor =
            (node.depth == 0 ? colorScheme.onSurface : Colors.white).withValues(
              alpha: 0.96 * textAlpha,
            );
        final prefix = isFocus && node.parent != null ? '‹ ' : '';
        final label = visRect.height > 34
            ? '$prefix${node.data.name}\n${_valFmt(node.value ?? 0)}'
            : visRect.width > 120
            ? '$prefix${node.data.name} · ${_valFmt(node.value ?? 0)}'
            : '$prefix${node.data.name}';

        TextPainter(
            text: TextSpan(
              text: label,
              style: TextStyle(
                color: textColor,
                fontSize: visRect.height > 20 ? 11.5 : 9.8,
                fontWeight: isFocus || node.depth <= 1
                    ? FontWeight.w700
                    : FontWeight.w600,
                height: 1.25,
              ),
            ),
            textDirection: TextDirection.ltr,
            maxLines: visRect.height > 34 ? 2 : 1,
            ellipsis: '…',
          )
          ..layout(maxWidth: visRect.width - 10)
          ..paint(canvas, Offset(visRect.left + 6, visRect.top + 4));
      }
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ZoomableIciclePainter oldDelegate) =>
      fromRects != oldDelegate.fromRects ||
      toRects != oldDelegate.toRects ||
      focus != oldDelegate.focus ||
      colorScheme != oldDelegate.colorScheme;
}
