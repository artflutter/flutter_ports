// Original code, not ported from D3: Hierarchical edge bundling (@d3/hierarchical-edge-bundling).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_hierarchy_port/flutter_d3_hierarchy_port.dart'
    as d3h;
import 'package:flutter_d3_shape_port/flutter_d3_shape_port.dart' as d3s;
import 'package:material_ui/material_ui.dart';

final class _ModuleNode(
  final String name, {
  @override final List<_ModuleNode>? children,
  final List<String> imports = const [],
}) implements d3h.HierarchyDatum<_ModuleNode>;

const Map<String, List<(String, List<String>)>> _flarePackages = {
  'animate': [
    ('Easing', ['interpolate.Number']),
    (
      'Interpolator',
      ['animate.Easing', 'interpolate.Number', 'interpolate.Color'],
    ),
    ('Scheduler', ['animate.Transition', 'util.Arrays']),
    (
      'Transition',
      ['animate.Easing', 'animate.Interpolator', 'animate.Scheduler'],
    ),
    ('Tween', ['animate.Transition', 'animate.Interpolator']),
  ],
  'interpolate': [
    ('Color', ['util.Colors']),
    ('Date', ['util.Dates']),
    ('Number', ['util.Math']),
    ('Object', ['interpolate.Number', 'interpolate.Color']),
    ('Path', ['interpolate.Number', 'vis.Shape']),
  ],
  'data': [
    ('Converter', ['data.DataSet', 'data.DataField']),
    ('DataField', ['util.Arrays']),
    ('DataList', ['data.DataField', 'util.Arrays']),
    ('DataSet', ['data.DataList', 'data.DataTable']),
    ('DataTable', ['data.DataField', 'data.DataList']),
    ('Graph', ['data.DataList', 'data.NodeSprite']),
    ('NodeSprite', ['vis.Display', 'data.DataList']),
  ],
  'scale': [
    ('BandScale', ['scale.OrdinalScale', 'util.Arrays']),
    ('LinearScale', ['scale.Scale', 'interpolate.Number', 'util.Math']),
    ('LogScale', ['scale.LinearScale', 'util.Math']),
    ('OrdinalScale', ['scale.Scale', 'util.Arrays']),
    ('QuantileScale', ['scale.Scale', 'util.Arrays']),
    ('Scale', ['util.Math']),
    ('TimeScale', ['scale.LinearScale', 'util.Dates']),
  ],
  'vis': [
    ('Axis', ['scale.Scale', 'vis.Display', 'vis.Label']),
    ('Display', ['util.Colors', 'vis.Shape']),
    ('ForceLayout', ['data.Graph', 'data.NodeSprite', 'vis.Layout']),
    ('Label', ['vis.Display', 'util.Colors']),
    ('Layout', ['data.DataSet', 'animate.Transition']),
    ('Legend', ['scale.OrdinalScale', 'vis.Display', 'vis.Label']),
    ('Shape', ['util.Math', 'util.Colors']),
    ('Tooltip', ['vis.Display', 'vis.Label', 'animate.Tween']),
    ('TreeLayout', ['data.Graph', 'vis.Layout']),
  ],
  'util': [
    ('Arrays', ['util.Math']),
    ('Colors', ['util.Math']),
    ('Dates', ['util.Math']),
    ('Math', []),
  ],
};

d3h.HierarchyNode<_ModuleNode> _buildFlareHierarchy() {
  final root = _ModuleNode(
    'flare',
    children: [
      for (final entry in _flarePackages.entries)
        _ModuleNode(
          entry.key,
          children: [
            for (final item in entry.value)
              _ModuleNode('${entry.key}.${item.$1}', imports: item.$2),
          ],
        ),
    ],
  );
  return d3h.hierarchy<_ModuleNode>(root)
    ..sort((a, b) => a.data.name.compareTo(b.data.name));
}

final class _BundledEdge(
  final d3h.HierarchyPointNode<_ModuleNode> source,
  final d3h.HierarchyPointNode<_ModuleNode> target,
  final List<d3h.HierarchyPointNode<_ModuleNode>> pathNodes,
);

(List<d3h.HierarchyPointNode<_ModuleNode>>, List<_BundledEdge>)
_layoutBundledGraph(double radius) {
  final root = _buildFlareHierarchy();
  final pointRoot = d3h.cluster<_ModuleNode>(size: (2 * math.pi, radius))(root);
  final leaves = pointRoot.leaves();
  final byName = {for (final l in leaves) l.data.name: l};
  final edges = <_BundledEdge>[];
  for (final leaf in leaves) {
    for (final imp in leaf.data.imports) {
      final target = byName[imp];
      if (target != null && !identical(leaf, target)) {
        edges.add(_BundledEdge(leaf, target, leaf.path(target)));
      }
    }
  }
  return (leaves, edges);
}

/// The edge through the radial [nodes] as a polyline: d3 `curveBundle` with
/// [beta], whose cubic B-spline is sampled at [steps] points per span, so a
/// thumbnail strokes only line segments.
List<Offset> _bundlePolyline(List<Offset> nodes, double beta, {int steps = 3}) {
  final n = nodes.length;
  if (n < 3) return nodes;
  final p0 = nodes.first;
  final d = nodes.last - p0;
  final q = [
    for (var i = 0; i < n; i++)
      nodes[i] * beta + (p0 + d * (i / (n - 1))) * (1 - beta),
  ];
  final c = [q.first, ...q, q.last];
  final out = <Offset>[q.first];
  for (var k = 0; k + 3 < c.length; k++) {
    final a = c[k];
    final b = c[k + 1];
    final cc = c[k + 2];
    final dd = c[k + 3];
    for (var s = k == 0 ? 0 : 1; s <= steps; s++) {
      final t = s / steps;
      final t2 = t * t;
      final t3 = t2 * t;
      final wa = (1 - t) * (1 - t) * (1 - t);
      final wb = 3 * t3 - 6 * t2 + 4;
      final wc = -3 * t3 + 3 * t2 + 3 * t + 1;
      out.add((a * wa + b * wb + cc * wc + dd * t3) / 6);
    }
  }
  out.add(q.last);
  return out;
}

/// Static miniature thumbnail for the Hierarchical edge bundling card.
class const HierarchicalEdgeBundlingThumbnail({super.key})
    extends StatelessWidget {
  /// Creates a [HierarchicalEdgeBundlingThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _EdgeBundlingThumbnailPainter(
        strokeColor: scheme.primary,
        dotColor: scheme.onSurfaceVariant,
      ),
    );
  }
}

class _EdgeBundlingThumbnailPainter({
  required final Color strokeColor,
  required final Color dotColor,
}) extends CustomPainter {
  /// All edges as one polyline path and all leaves as one dot path, for the
  /// last thumbnail radius.
  static final Map<double, (Path, Path)> _pathsByRadius = {};

  static (Path, Path) _pathsFor(double radius) {
    final cached = _pathsByRadius[radius];
    if (cached != null) return cached;
    final (leaves, edges) = _layoutBundledGraph(radius);
    final edgePath = Path();
    for (final e in edges) {
      edgePath.addPolygon(
        _bundlePolyline([
          for (final node in e.pathNodes)
            Offset(math.sin(node.x) * node.y, -math.cos(node.x) * node.y),
        ], 0.85),
        false,
      );
    }
    final dotPath = Path();
    for (final leaf in leaves) {
      final a = leaf.x - math.pi / 2;
      dotPath.addOval(
        Rect.fromCircle(
          center: Offset(math.cos(a) * leaf.y, math.sin(a) * leaf.y),
          radius: 1.6,
        ),
      );
    }
    _pathsByRadius
      ..clear()
      ..[radius] = (edgePath, dotPath);
    return (edgePath, dotPath);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final radius = math.min(size.width, size.height) * 0.42;
    final (edgePath, dotPath) = _pathsFor(radius);

    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2)
      ..drawPath(
        edgePath,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.85
          ..color = strokeColor.withValues(alpha: 0.36),
      )
      ..drawPath(dotPath, Paint()..color = dotColor.withValues(alpha: 0.7))
      ..restore();
  }

  @override
  bool shouldRepaint(covariant _EdgeBundlingThumbnailPainter oldDelegate) =>
      strokeColor != oldDelegate.strokeColor ||
      dotColor != oldDelegate.dotColor;
}

/// Interactive Hierarchical edge bundling (`@d3/hierarchical-edge-bundling`).
class const HierarchicalEdgeBundlingPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [HierarchicalEdgeBundlingPage].
  this;

  @override
  State<HierarchicalEdgeBundlingPage> createState() =>
      _HierarchicalEdgeBundlingPageState();
}

class _HierarchicalEdgeBundlingPageState()
    extends State<HierarchicalEdgeBundlingPage> {
  static const Color _outgoingColor = Color(0xFF2563EB);
  static const Color _incomingColor = Color(0xFFDC2626);

  double _beta = 0.85;
  String? _hoveredLeaf;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (leaves, edges) = _layoutBundledGraph(100);

    String readoutText;
    if (_hoveredLeaf case final name?) {
      final outgoing = [
        for (final e in edges)
          if (e.source.data.name == name) e.target.data.name,
      ];
      final incoming = [
        for (final e in edges)
          if (e.target.data.name == name) e.source.data.name,
      ];
      readoutText =
          '$name · ${outgoing.length} outgoing imports (blue) · '
          '${incoming.length} incoming dependents (red)';
    } else {
      readoutText =
          'Hover any module around the ring to inspect outgoing (blue) and '
          'incoming (red) imports (${leaves.length} modules · '
          '${edges.length} edges).';
    }

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 540,
      controls: Wrap(
        spacing: 16,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Bundle tension (beta)',
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              SizedBox(
                width: 160,
                child: Slider(
                  value: _beta,
                  onChanged: (v) => setState(() => _beta = v),
                ),
              ),
              Text(
                _beta.toStringAsFixed(2),
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(fontFamily: 'monospace'),
              ),
            ],
          ),
          const _LegendChip(color: _outgoingColor, label: 'Outgoing import'),
          const _LegendChip(color: _incomingColor, label: 'Incoming dependent'),
        ],
      ),
      readout: Text(
        readoutText,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: scheme.onSurfaceVariant),
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          final radius = math.max<double>(
            64,
            math.min(size.width, size.height) * 0.5 - 92,
          );
          final (laidOutLeaves, laidOutEdges) = _layoutBundledGraph(radius);

          return MouseRegion(
            onHover: (event) =>
                _hitTest(event.localPosition, size, radius, laidOutLeaves),
            onExit: (_) {
              if (_hoveredLeaf != null) {
                setState(() => _hoveredLeaf = null);
              }
            },
            child: GestureDetector(
              onTapDown: (details) =>
                  _hitTest(details.localPosition, size, radius, laidOutLeaves),
              child: CustomPaint(
                size: size,
                painter: _EdgeBundlingPainter(
                  leaves: laidOutLeaves,
                  edges: laidOutEdges,
                  beta: _beta,
                  hoveredLeaf: _hoveredLeaf,
                  outgoingColor: _outgoingColor,
                  incomingColor: _incomingColor,
                  colorScheme: scheme,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Uses flutter_d3_hierarchy_port (hierarchy, cluster, node.path) '
          'paired with flutter_d3_shape_port (lineRadial + curveBundle.beta) '
          'to route module import splines along shared hierarchical ancestors.',
    );
  }

  void _hitTest(
    Offset local,
    Size size,
    double radius,
    List<d3h.HierarchyPointNode<_ModuleNode>> leaves,
  ) {
    final dx = local.dx - size.width / 2;
    final dy = local.dy - size.height / 2;
    final dist = math.sqrt(dx * dx + dy * dy);
    if (dist < radius * 0.65 || dist > radius + 92) {
      if (_hoveredLeaf != null) {
        setState(() => _hoveredLeaf = null);
      }
      return;
    }
    var angle = math.atan2(dy, dx) + math.pi / 2;
    if (angle < 0) angle += 2 * math.pi;

    String? closest;
    var minDiff = 0.22;
    for (final l in leaves) {
      var diff = (l.x - angle).abs();
      if (diff > math.pi) diff = 2 * math.pi - diff;
      if (diff < minDiff) {
        minDiff = diff;
        closest = l.data.name;
      }
    }
    if (closest != _hoveredLeaf) {
      setState(() => _hoveredLeaf = closest);
    }
  }
}

class const _LegendChip({
  required final Color color,
  required final String label,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 3,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _EdgeBundlingPainter({
  required final List<d3h.HierarchyPointNode<_ModuleNode>> leaves,
  required final List<_BundledEdge> edges,
  required final double beta,
  required final String? hoveredLeaf,
  required final Color outgoingColor,
  required final Color incomingColor,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final lineGen = d3s.lineRadial<d3h.HierarchyPointNode<_ModuleNode>>()
      ..curve = d3s.curveBundle.beta(beta).call
      ..angle = ((d, _, _) => d.x)
      ..radius = ((d, _, _) => d.y);

    final outgoingTargets = <String>{};
    final incomingSources = <String>{};
    if (hoveredLeaf != null) {
      for (final e in edges) {
        if (e.source.data.name == hoveredLeaf) {
          outgoingTargets.add(e.target.data.name);
        } else if (e.target.data.name == hoveredLeaf) {
          incomingSources.add(e.source.data.name);
        }
      }
    }

    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2);

    // Draw inactive splines first, then active incoming/outgoing on top.
    final basePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..color = colorScheme.onSurfaceVariant.withValues(
        alpha: hoveredLeaf == null ? 0.28 : 0.06,
      );
    for (final e in edges) {
      final isOut = hoveredLeaf != null && e.source.data.name == hoveredLeaf;
      final isIn = hoveredLeaf != null && e.target.data.name == hoveredLeaf;
      if (isOut || isIn) continue;
      canvas.drawPath(lineGen.toUiPath(e.pathNodes), basePaint);
    }

    if (hoveredLeaf != null) {
      final outPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = outgoingColor.withValues(alpha: 0.9);
      final inPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = incomingColor.withValues(alpha: 0.9);
      for (final e in edges) {
        if (e.source.data.name == hoveredLeaf) {
          canvas.drawPath(lineGen.toUiPath(e.pathNodes), outPaint);
        } else if (e.target.data.name == hoveredLeaf) {
          canvas.drawPath(lineGen.toUiPath(e.pathNodes), inPaint);
        }
      }
    }

    // Perimeter labels and tiny leaf ticks.
    for (final leaf in leaves) {
      final name = leaf.data.name;
      final isFocus = name == hoveredLeaf;
      final isOutTarget = outgoingTargets.contains(name);
      final isInSource = incomingSources.contains(name);
      final angleRad = leaf.x - math.pi / 2;
      final flipped = leaf.x >= math.pi;

      final Color textColor;
      if (isFocus) {
        textColor = colorScheme.onSurface;
      } else if (isOutTarget) {
        textColor = outgoingColor;
      } else if (isInSource) {
        textColor = incomingColor;
      } else {
        textColor = colorScheme.onSurface.withValues(
          alpha: hoveredLeaf == null ? 0.78 : 0.25,
        );
      }

      canvas
        ..save()
        ..rotate(angleRad)
        ..translate(leaf.y, 0)
        ..drawCircle(
          Offset.zero,
          isFocus ? 3.5 : 2,
          Paint()..color = textColor,
        );

      final shortName = name.split('.').last;
      final tp = TextPainter(
        text: TextSpan(
          text: isFocus ? name : shortName,
          style: TextStyle(
            color: textColor,
            fontSize: isFocus ? 11.5 : 10,
            fontWeight: isFocus || isOutTarget || isInSource
                ? FontWeight.w700
                : FontWeight.w400,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      if (flipped) {
        canvas
          ..rotate(math.pi)
          ..translate(-tp.width - 7, -tp.height / 2);
      } else {
        canvas.translate(7, -tp.height / 2);
      }
      tp.paint(canvas, Offset.zero);
      canvas.restore();
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _EdgeBundlingPainter oldDelegate) =>
      beta != oldDelegate.beta ||
      hoveredLeaf != oldDelegate.hoveredLeaf ||
      colorScheme != oldDelegate.colorScheme;
}
