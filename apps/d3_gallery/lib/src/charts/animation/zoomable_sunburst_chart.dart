// Original code, not ported from D3: Zoomable Sunburst (@d3/zoomable-sunburst).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_ease_port/flutter_d3_ease_port.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_hierarchy_port/flutter_d3_hierarchy_port.dart';
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:flutter_d3_shape_port/flutter_d3_shape_port.dart';
import 'package:material_ui/material_ui.dart';

final class const _ZoomSunburstNode(
  final String name, {
  final double? value,
  final List<_ZoomSunburstNode> children = const [],
});

const _ZoomSunburstNode _flareZoomSunburstTree = _ZoomSunburstNode(
  'flare',
  children: [
    _ZoomSunburstNode(
      'vis',
      children: [
        _ZoomSunburstNode(
          'operator',
          children: [
            _ZoomSunburstNode(
              'layout',
              children: [
                _ZoomSunburstNode('AxisLayout', value: 6725),
                _ZoomSunburstNode('CirclePacking', value: 12003),
                _ZoomSunburstNode('ForceDirected', value: 10411),
                _ZoomSunburstNode('IcicleTree', value: 4864),
                _ZoomSunburstNode('RadialTree', value: 9354),
                _ZoomSunburstNode('Treemap', value: 9191),
              ],
            ),
            _ZoomSunburstNode(
              'encoder',
              children: [
                _ZoomSunburstNode('ColorEncoder', value: 3179),
                _ZoomSunburstNode('PropertyEncoder', value: 4138),
                _ZoomSunburstNode('ShapeEncoder', value: 1690),
                _ZoomSunburstNode('SizeEncoder', value: 1830),
              ],
            ),
            _ZoomSunburstNode(
              'filter',
              children: [
                _ZoomSunburstNode('FisheyeTree', value: 5219),
                _ZoomSunburstNode('GraphDistance', value: 3165),
                _ZoomSunburstNode('Visibility', value: 3509),
              ],
            ),
          ],
        ),
        _ZoomSunburstNode(
          'data',
          children: [
            _ZoomSunburstNode('DataList', value: 19788),
            _ZoomSunburstNode('DataSprite', value: 10349),
            _ZoomSunburstNode('EdgeSprite', value: 3301),
            _ZoomSunburstNode('NodeSprite', value: 19382),
            _ZoomSunburstNode('TreeBuilder', value: 9930),
          ],
        ),
      ],
    ),
    _ZoomSunburstNode(
      'analytics',
      children: [
        _ZoomSunburstNode(
          'cluster',
          children: [
            _ZoomSunburstNode('Agglomerative', value: 3938),
            _ZoomSunburstNode('Community', value: 3812),
            _ZoomSunburstNode('Hierarchical', value: 6714),
            _ZoomSunburstNode('MergeEdge', value: 743),
          ],
        ),
        _ZoomSunburstNode(
          'graph',
          children: [
            _ZoomSunburstNode('Betweenness', value: 3534),
            _ZoomSunburstNode('LinkDistance', value: 5731),
            _ZoomSunburstNode('MaxFlowMinCut', value: 7840),
            _ZoomSunburstNode('ShortestPaths', value: 5914),
            _ZoomSunburstNode('SpanningTree', value: 3416),
          ],
        ),
        _ZoomSunburstNode(
          'optimization',
          children: [_ZoomSunburstNode('AspectRatioBanker', value: 7074)],
        ),
      ],
    ),
    _ZoomSunburstNode(
      'animate',
      children: [
        _ZoomSunburstNode('Easing', value: 17010),
        _ZoomSunburstNode('Interpolator', value: 8746),
        _ZoomSunburstNode('Scheduler', value: 5593),
        _ZoomSunburstNode('Transition', value: 9201),
        _ZoomSunburstNode('Tween', value: 6006),
      ],
    ),
    _ZoomSunburstNode(
      'physics',
      children: [
        _ZoomSunburstNode('DragForce', value: 1082),
        _ZoomSunburstNode('GravityForce', value: 1336),
        _ZoomSunburstNode('NBodyForce', value: 10498),
        _ZoomSunburstNode('Particle', value: 2822),
        _ZoomSunburstNode('Simulation', value: 9983),
        _ZoomSunburstNode('SpringForce', value: 1681),
      ],
    ),
    _ZoomSunburstNode(
      'scale',
      children: [
        _ZoomSunburstNode('LinearScale', value: 4206),
        _ZoomSunburstNode('LogScale', value: 3151),
        _ZoomSunburstNode('OrdinalScale', value: 3770),
        _ZoomSunburstNode('QuantileScale', value: 2435),
        _ZoomSunburstNode('TimeScale', value: 5833),
      ],
    ),
    _ZoomSunburstNode(
      'query',
      children: [
        _ZoomSunburstNode('Aggregate', value: 1616),
        _ZoomSunburstNode('Expression', value: 5130),
        _ZoomSunburstNode('Query', value: 13896),
        _ZoomSunburstNode('Range', value: 1594),
        _ZoomSunburstNode('Variable', value: 1124),
      ],
    ),
    _ZoomSunburstNode(
      'display',
      children: [
        _ZoomSunburstNode('DirtySprite', value: 8833),
        _ZoomSunburstNode('LineSprite', value: 1732),
        _ZoomSunburstNode('RectSprite', value: 3623),
        _ZoomSunburstNode('TextSprite', value: 10066),
      ],
    ),
  ],
);

final class const _ArcExtent({
  required final double x0,
  required final double x1,
  required final double y0,
  required final double y1,
});

HierarchyRectangularNode<_ZoomSunburstNode> _buildSunburstRoot() {
  final root =
      hierarchy<_ZoomSunburstNode>(
          _flareZoomSunburstTree,
          (d) => d.children.isEmpty ? null : d.children,
        )
        ..sum((d) => d.value ?? 0)
        ..sort((a, b) => (b.value ?? 0).compareTo(a.value ?? 0));

  return partition<_ZoomSunburstNode>(
    size: (2 * math.pi, (root.height + 1).toDouble()),
  )(root);
}

_ArcExtent _arcTargetFor(
  HierarchyRectangularNode<_ZoomSunburstNode> node,
  HierarchyRectangularNode<_ZoomSunburstNode> focus,
) {
  final span = math.max<double>(1e-9, focus.x1 - focus.x0);
  return _ArcExtent(
    x0: ((node.x0 - focus.x0) / span).clamp(0.0, 1.0) * 2 * math.pi,
    x1: ((node.x1 - focus.x0) / span).clamp(0.0, 1.0) * 2 * math.pi,
    y0: math.max<double>(0, node.y0 - focus.depth),
    y1: math.max<double>(0, node.y1 - focus.depth),
  );
}

_ArcExtent _lerpArcExtent(_ArcExtent a, _ArcExtent b, double t) => _ArcExtent(
  x0: a.x0 + (b.x0 - a.x0) * t,
  x1: a.x1 + (b.x1 - a.x1) * t,
  y0: a.y0 + (b.y0 - a.y0) * t,
  y1: a.y1 + (b.y1 - a.y1) * t,
);

bool _arcVisible(_ArcExtent d) => d.y1 <= 3.001 && d.y0 >= 0.999 && d.x1 > d.x0;

bool _labelVisible(_ArcExtent d) =>
    d.y1 <= 3.001 && d.y0 >= 0.999 && (d.y1 - d.y0) * (d.x1 - d.x0) > 0.05;

int _sunburstBranchIdx(HierarchyNode<_ZoomSunburstNode> node) {
  var current = node;
  while (current.depth > 1 && current.parent != null) {
    current = current.parent!;
  }
  final siblings = current.parent?.children;
  if (siblings == null) return 0;
  final idx = siblings.indexOf(current);
  return idx < 0 ? 0 : idx;
}

String _zoomSunburstKey(HierarchyNode<_ZoomSunburstNode> node) =>
    node.ancestors().reversed.map((n) => n.data.name).join(' / ');

final Color Function(double) _sunburstRainbow = interpolateRainbow
    .toUiColorInterpolator();

Color _sunburstFillColor(
  HierarchyRectangularNode<_ZoomSunburstNode> node,
  int topCount,
) {
  final idx = _sunburstBranchIdx(node);
  final base = _sunburstRainbow(topCount <= 1 ? 0 : idx / (topCount + 1));
  final hasKids = node.children != null && node.children!.isNotEmpty;
  return base.withValues(alpha: hasKids ? 0.85 : 0.56);
}

/// Static miniature thumbnail for the Zoomable Sunburst gallery card.
class const ZoomableSunburstThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [ZoomableSunburstThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _ZoomableSunburstThumbnailPainter());
  }
}

class _ZoomableSunburstThumbnailPainter() extends CustomPainter {
  static final HierarchyRectangularNode<_ZoomSunburstNode> _root =
      _buildSunburstRoot();

  @override
  void paint(Canvas canvas, Size size) {
    final unitR = math.min(size.width, size.height) * 0.45 / 3;
    final topCount = _root.children?.length ?? 1;

    final arcGen = arc<_ArcExtent>()
      ..startAngle = ((d) => d.x0)
      ..endAngle = ((d) => d.x1)
      ..padAngle = ((d) => math.min((d.x1 - d.x0) / 2, 0.008))
      ..padRadiusConst(unitR * 1.5)
      ..innerRadius = ((d) => d.y0 * unitR)
      ..outerRadius = ((d) => math.max<double>(d.y0 * unitR, d.y1 * unitR - 1));

    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2);

    final paint = Paint()..style = PaintingStyle.fill;
    for (final node in _root.descendants()) {
      if (node.depth == 0) continue;
      final ext = _arcTargetFor(node, _root);
      if (!_arcVisible(ext)) continue;
      paint.color = _sunburstFillColor(node, topCount);
      canvas.drawPath(arcGen.toUiPath(ext), paint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ZoomableSunburstThumbnailPainter oldDelegate) =>
      false;
}

/// Interactive Zoomable Sunburst visualization (`@d3/zoomable-sunburst`).
class const ZoomableSunburstPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [ZoomableSunburstPage].
  this;

  @override
  State<ZoomableSunburstPage> createState() => _ZoomableSunburstPageState();
}

class _ZoomableSunburstPageState()
    extends State<ZoomableSunburstPage>
    with SingleTickerProviderStateMixin {
  late final HierarchyRectangularNode<_ZoomSunburstNode> _root =
      _buildSunburstRoot();
  late final List<HierarchyRectangularNode<_ZoomSunburstNode>> _nodes = _root
      .descendants();
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 720),
  );

  late HierarchyRectangularNode<_ZoomSunburstNode> _focus = _root;
  late List<_ArcExtent> _fromExtents = [
    for (final n in _nodes) _arcTargetFor(n, _root),
  ];
  late List<_ArcExtent> _toExtents = List<_ArcExtent>.of(_fromExtents);

  final ValueNotifier<int?> _hoveredIdx = ValueNotifier<int?>(null);
  final d3fmt.NumberFormat _valFmt = d3fmt.format(',.0f');
  final d3fmt.NumberFormat _pctFmt = d3fmt.format('.1%');

  @override
  void dispose() {
    _controller.dispose();
    _hoveredIdx.dispose();
    super.dispose();
  }

  void _zoomTo(HierarchyRectangularNode<_ZoomSunburstNode> target) {
    if (target.children == null || target.children!.isEmpty) return;
    final t = easeCubicInOut(_controller.value.clamp(0.0, 1.0));
    final current = [
      for (var i = 0; i < _nodes.length; i++)
        _lerpArcExtent(_fromExtents[i], _toExtents[i], t),
    ];
    final next = [for (final n in _nodes) _arcTargetFor(n, target)];
    setState(() {
      _focus = target;
      _fromExtents = current;
      _toExtents = next;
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
      chartHeight: 530,
      controls: Wrap(
        spacing: 6,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (_focus != _root)
            OutlinedButton.icon(
              onPressed: () => _zoomTo(_focus.parent ?? _root),
              icon: const Icon(Icons.zoom_out, size: 16),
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
              'Two descendant rings are shown at a time. Click any arc with '
              'children to zoom in, or click the center circle to zoom out.',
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
                _zoomSunburstKey(node).replaceAll(' / ', ' › '),
                style: theme.textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '${_valFmt(v)} B · ${_pctFmt(v / focusVal)} of focus '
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
          final unitR =
              math.max<double>(54, math.min(size.width, size.height) * 0.46) /
              3;
          final center = Offset(size.width / 2, size.height / 2);

          int? hitArc(Offset local) {
            final p = local - center;
            final dist = p.distance;
            if (dist < unitR) return -1; // Center circle.
            if (dist > unitR * 3) return null;
            var angle = math.atan2(p.dy, p.dx) + math.pi / 2;
            if (angle < 0) angle += 2 * math.pi;

            final t = easeCubicInOut(_controller.value.clamp(0.0, 1.0));
            for (var i = 1; i < _nodes.length; i++) {
              final ext = _lerpArcExtent(_fromExtents[i], _toExtents[i], t);
              if (!_arcVisible(ext)) continue;
              if (dist >= ext.y0 * unitR &&
                  dist <= ext.y1 * unitR &&
                  angle >= ext.x0 &&
                  angle <= ext.x1) {
                return i;
              }
            }
            return null;
          }

          return MouseRegion(
            cursor: SystemMouseCursors.click,
            onHover: (e) {
              final hit = hitArc(e.localPosition);
              _hoveredIdx.value = hit != null && hit > 0 ? hit : null;
            },
            onExit: (_) => _hoveredIdx.value = null,
            child: GestureDetector(
              onTapDown: (d) {
                final hit = hitArc(d.localPosition);
                if (hit == -1) {
                  if (_focus.parent != null) {
                    _zoomTo(_focus.parent!);
                  }
                } else if (hit != null && hit > 0) {
                  _zoomTo(_nodes[hit]);
                }
              },
              child: CustomPaint(
                size: size,
                painter: _ZoomableSunburstPainter(
                  root: _root,
                  nodes: _nodes,
                  fromExtents: _fromExtents,
                  toExtents: _toExtents,
                  focus: _focus,
                  unitR: unitR,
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
          'flutter_d3_shape_port (arc, ArcUiPath.toUiPath), '
          'flutter_d3_ease_port (easeCubicInOut), '
          'flutter_d3_scale_chromatic_port (interpolateRainbow), and '
          'flutter_d3_format_port.',
    );
  }
}

class _ZoomableSunburstPainter({
  required final HierarchyRectangularNode<_ZoomSunburstNode> root,
  required final List<HierarchyRectangularNode<_ZoomSunburstNode>> nodes,
  required final List<_ArcExtent> fromExtents,
  required final List<_ArcExtent> toExtents,
  required final HierarchyRectangularNode<_ZoomSunburstNode> focus,
  required final double unitR,
  required final Animation<double> animation,
  required final ValueNotifier<int?> hoveredIdx,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  this : super(repaint: Listenable.merge([animation, hoveredIdx]));

  static final d3fmt.NumberFormat _valFmt = d3fmt.format(',.0f');
  static final d3fmt.NumberFormat _pctFmt = d3fmt.format('.1%');

  @override
  void paint(Canvas canvas, Size size) {
    final t = easeCubicInOut(animation.value.clamp(0.0, 1.0));
    final topCount = root.children?.length ?? 1;
    final hovered = hoveredIdx.value;

    final arcGen = arc<_ArcExtent>()
      ..startAngle = ((d) => d.x0)
      ..endAngle = ((d) => d.x1)
      ..padAngle = ((d) => math.min((d.x1 - d.x0) / 2, 0.005))
      ..padRadiusConst(unitR * 1.5)
      ..innerRadius = ((d) => d.y0 * unitR)
      ..outerRadius = ((d) => math.max<double>(d.y0 * unitR, d.y1 * unitR - 1));

    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2);

    final fillPaint = Paint()..style = PaintingStyle.fill;
    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..color = colorScheme.onSurface;

    for (var i = 1; i < nodes.length; i++) {
      final node = nodes[i];
      final fromVis = _arcVisible(fromExtents[i]);
      final toVis = _arcVisible(toExtents[i]);
      if (!fromVis && !toVis) continue;

      final ext = _lerpArcExtent(fromExtents[i], toExtents[i], t);
      if (ext.x1 - ext.x0 <= 1e-4 || ext.y1 <= ext.y0) continue;

      final visibility = fromVis && toVis
          ? 1.0
          : toVis
          ? t
          : 1.0 - t;
      if (visibility <= 0.01) continue;

      final isHovered = hovered == i;
      final base = _sunburstFillColor(node, topCount);
      final alpha = (base.a * visibility).clamp(0.0, 1.0);
      fillPaint.color = isHovered
          ? base.withValues(alpha: math.min<double>(1, alpha + 0.14))
          : base.withValues(alpha: alpha);

      final path = arcGen.toUiPath(ext);
      canvas.drawPath(path, fillPaint);
      if (isHovered) {
        canvas.drawPath(path, strokePaint);
      }

      // Draw rotated radial label when the arc is roomy enough.
      final labelFromVis = _labelVisible(fromExtents[i]);
      final labelToVis = _labelVisible(toExtents[i]);
      if (labelFromVis || labelToVis) {
        final labelOpacity = labelFromVis && labelToVis
            ? 1.0
            : labelToVis
            ? t
            : 1.0 - t;
        final midAngle = (ext.x0 + ext.x1) * 0.5;
        final midR = (ext.y0 + ext.y1) * 0.5 * unitR;
        final thickness = (ext.y1 - ext.y0) * unitR;
        if (labelOpacity > 0.05 &&
            (ext.x1 - ext.x0) * midR > 12 &&
            thickness > 22) {
          final flip = midAngle >= math.pi;
          final tp = TextPainter(
            text: TextSpan(
              text: node.data.name,
              style: TextStyle(
                color: colorScheme.onSurface.withValues(alpha: labelOpacity),
                fontSize: ext.y0 < 1.5 ? 10.5 : 9.4,
                fontWeight: isHovered || ext.y0 < 1.5
                    ? FontWeight.w700
                    : FontWeight.w500,
              ),
            ),
            textDirection: TextDirection.ltr,
            maxLines: 1,
            ellipsis: '…',
          )..layout(maxWidth: math.max<double>(16, thickness - 10));

          canvas
            ..save()
            ..rotate(midAngle - math.pi / 2)
            ..translate(midR, 0);
          if (flip) {
            canvas.rotate(math.pi);
          }
          tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
          canvas.restore();
        }
      }
    }

    // Center interactive zoom-out button circle.
    canvas
      ..drawCircle(
        Offset.zero,
        unitR - 3,
        Paint()..color = colorScheme.surfaceContainerLow,
      )
      ..drawCircle(
        Offset.zero,
        unitR - 3,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = colorScheme.outlineVariant,
      );

    final hoveredNode = hovered != null ? nodes[hovered] : null;
    final focusVal = focus.value ?? 1;
    final primaryText = hoveredNode != null
        ? _pctFmt((hoveredNode.value ?? 0) / focusVal)
        : focus.data.name;
    final secondaryText = hoveredNode != null
        ? hoveredNode.data.name
        : focus.parent != null
        ? '‹ zoom out'
        : _valFmt(focusVal);

    final maxLabelW = math.max<double>(30, unitR * 1.65);
    final pTp = TextPainter(
      text: TextSpan(
        text: primaryText,
        style: TextStyle(
          color: colorScheme.onSurface,
          fontSize: 14,
          fontWeight: FontWeight.w700,
          fontFamily: hoveredNode != null ? 'monospace' : null,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: maxLabelW);

    final sTp = TextPainter(
      text: TextSpan(
        text: secondaryText,
        style: TextStyle(
          color: focus.parent != null && hoveredNode == null
              ? colorScheme.primary
              : colorScheme.onSurfaceVariant,
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: maxLabelW);

    pTp.paint(canvas, Offset(-pTp.width / 2, -pTp.height + 1));
    sTp.paint(canvas, Offset(-sTp.width / 2, 3));

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ZoomableSunburstPainter oldDelegate) =>
      fromExtents != oldDelegate.fromExtents ||
      toExtents != oldDelegate.toExtents ||
      focus != oldDelegate.focus ||
      colorScheme != oldDelegate.colorScheme;
}
