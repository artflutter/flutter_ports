// Original code, not ported from D3: Hierarchical edge bundling, bichrome (@d3/hierarchical-edge-bundling/2).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_hierarchy_port/flutter_d3_hierarchy_port.dart'
    as d3h;
import 'package:flutter_d3_shape_port/flutter_d3_shape_port.dart' as d3s;
import 'package:material_ui/material_ui.dart';

const Color _kOutgoingColor = Color(0xFF2563EB);
const Color _kIncomingColor = Color(0xFFDC2626);

final class _BichromeNode(
  final String name, {
  @override final List<_BichromeNode>? children,
  final List<String> imports = const [],
}) implements d3h.HierarchyDatum<_BichromeNode>;

const Map<String, List<(String, List<String>)>> _bichromePackages = {
  'animate': [
    ('Easing', ['interpolate.Number']),
    ('Interpolator', ['animate.Easing', 'interpolate.Color']),
    ('Scheduler', ['animate.Transition', 'util.Arrays']),
    ('Transition', ['animate.Easing', 'animate.Interpolator']),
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

d3h.HierarchyNode<_BichromeNode> _buildHierarchy() {
  final root = _BichromeNode(
    'flare',
    children: [
      for (final entry in _bichromePackages.entries)
        _BichromeNode(
          entry.key,
          children: [
            for (final item in entry.value)
              _BichromeNode('${entry.key}.${item.$1}', imports: item.$2),
          ],
        ),
    ],
  );
  return d3h.hierarchy<_BichromeNode>(root)
    ..sort((a, b) => a.data.name.compareTo(b.data.name));
}

final class _BichromeEdge(
  final d3h.HierarchyPointNode<_BichromeNode> source,
  final d3h.HierarchyPointNode<_BichromeNode> target,
  final List<d3h.HierarchyPointNode<_BichromeNode>> pathNodes,
);

(List<d3h.HierarchyPointNode<_BichromeNode>>, List<_BichromeEdge>)
_layoutBichrome(double radius) {
  final root = _buildHierarchy();
  final pointRoot = d3h.cluster<_BichromeNode>(size: (2 * math.pi, radius))(
    root,
  );
  final leaves = pointRoot.leaves();
  final byName = {for (final l in leaves) l.data.name: l};
  final edges = <_BichromeEdge>[];
  for (final leaf in leaves) {
    for (final imp in leaf.data.imports) {
      final target = byName[imp];
      if (target != null && !identical(leaf, target)) {
        edges.add(_BichromeEdge(leaf, target, leaf.path(target)));
      }
    }
  }
  return (leaves, edges);
}

void _drawBichromePath(
  Canvas canvas,
  Path path, {
  required int segments,
  required double strokeWidth,
  required double alpha,
}) {
  final paint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = strokeWidth
    ..strokeCap = StrokeCap.round;

  for (final metric in path.computeMetrics()) {
    final totalLen = metric.length;
    if (totalLen <= 0) continue;
    for (var i = 0; i < segments; i++) {
      final t0 = i / segments;
      final t1 = (i + 1) / segments;
      final sub = metric.extractPath(t0 * totalLen, t1 * totalLen);
      final color = Color.lerp(
        _kOutgoingColor,
        _kIncomingColor,
        (i + 0.5) / segments,
      )!;
      paint.color = color.withValues(alpha: alpha);
      canvas.drawPath(sub, paint);
    }
  }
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

/// Static miniature thumbnail for the Bichrome hierarchical edge bundling card.
class const HierarchicalEdgeBundlingBichromeThumbnail({super.key})
    extends StatelessWidget {
  /// Creates a [HierarchicalEdgeBundlingBichromeThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _BichromeThumbnailPainter(
        dotColor: scheme.onSurfaceVariant,
        devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
      ),
    );
  }
}

class _BichromeThumbnailPainter({
  required final Color dotColor,
  required final double devicePixelRatio,
}) extends CustomPainter {
  static const int _segments = 5;

  /// The edges as one polyline path per gradient step, and all leaves as one
  /// dot path, for the last thumbnail radius.
  static final Map<double, (List<Path>, Path)> _pathsByRadius = {};

  static (List<Path>, Path) _pathsFor(double radius) {
    final cached = _pathsByRadius[radius];
    if (cached != null) return cached;
    final (leaves, edges) = _layoutBichrome(radius);
    final stepPaths = List<Path>.generate(_segments, (_) => Path());
    for (final e in edges) {
      final line = Path()
        ..addPolygon(
          _bundlePolyline([
            for (final node in e.pathNodes)
              Offset(math.sin(node.x) * node.y, -math.cos(node.x) * node.y),
          ], 0.85),
          false,
        );
      for (final metric in line.computeMetrics()) {
        final totalLen = metric.length;
        if (totalLen <= 0) continue;
        for (var i = 0; i < _segments; i++) {
          stepPaths[i].addPath(
            metric.extractPath(
              i / _segments * totalLen,
              (i + 1) / _segments * totalLen,
            ),
            Offset.zero,
          );
        }
      }
    }
    final dotPath = Path();
    for (final leaf in leaves) {
      final a = leaf.x - math.pi / 2;
      dotPath.addOval(
        Rect.fromCircle(
          center: Offset(math.cos(a) * leaf.y, math.sin(a) * leaf.y),
          radius: 1.5,
        ),
      );
    }
    _pathsByRadius
      ..clear()
      ..[radius] = (stepPaths, dotPath);
    return (stepPaths, dotPath);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final radius = math.min(size.width, size.height) * 0.42;
    final (stepPaths, dotPath) = _pathsFor(radius);

    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2);

    // The edges are hairlines (width 0, one device pixel), the cheapest
    // stroke on the web renderer; the alpha scaled by width * devicePixelRatio
    // keeps the ink of the old 0.9 logical px stroke.
    final edgeAlpha = (0.42 * 0.9 * devicePixelRatio).clamp(0.0, 1.0);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < _segments; i++) {
      final color = Color.lerp(
        _kOutgoingColor,
        _kIncomingColor,
        (i + 0.5) / _segments,
      )!;
      paint.color = color.withValues(alpha: edgeAlpha);
      canvas.drawPath(stepPaths[i], paint);
    }

    canvas
      ..drawPath(dotPath, Paint()..color = dotColor.withValues(alpha: 0.68))
      ..restore();
  }

  @override
  bool shouldRepaint(covariant _BichromeThumbnailPainter oldDelegate) =>
      dotColor != oldDelegate.dotColor ||
      devicePixelRatio != oldDelegate.devicePixelRatio;
}

/// Interactive Bichrome hierarchical edge bundling
/// (`@d3/hierarchical-edge-bundling/2`).
class const HierarchicalEdgeBundlingBichromePage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [HierarchicalEdgeBundlingBichromePage].
  this;

  @override
  State<HierarchicalEdgeBundlingBichromePage> createState() =>
      _HierarchicalEdgeBundlingBichromePageState();
}

class _HierarchicalEdgeBundlingBichromePageState()
    extends State<HierarchicalEdgeBundlingBichromePage> {
  double _beta = 0.85;
  int _segments = 8;
  String? _hoveredLeaf;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (leaves, edges) = _layoutBichrome(100);

    String readoutText;
    if (_hoveredLeaf case final name?) {
      final outNames = [
        for (final e in edges)
          if (e.source.data.name == name) e.target.data.name.split('.').last,
      ];
      final inNames = [
        for (final e in edges)
          if (e.target.data.name == name) e.source.data.name.split('.').last,
      ];
      readoutText =
          '$name · imports (${outNames.length}): '
          '${outNames.isEmpty ? "none" : outNames.join(", ")} · '
          'imported by (${inNames.length}): '
          '${inNames.isEmpty ? "none" : inNames.join(", ")}';
    } else {
      readoutText =
          'Every spline transitions from blue (source / outgoing) to red '
          '(target / incoming). Hover any module to inspect '
          '(${leaves.length} modules · ${edges.length} edges).';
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
                'Bundle tension',
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              SizedBox(
                width: 145,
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
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Segments',
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              SizedBox(
                width: 100,
                child: Slider(
                  value: _segments.toDouble(),
                  min: 4,
                  max: 14,
                  divisions: 10,
                  onChanged: (v) => setState(() => _segments = v.round()),
                ),
              ),
              Text(
                '$_segments',
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(fontFamily: 'monospace'),
              ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Outgoing',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: _kOutgoingColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                width: 56,
                height: 6,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(3),
                  gradient: const LinearGradient(
                    colors: [_kOutgoingColor, _kIncomingColor],
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                'Incoming',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: _kIncomingColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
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
          final (laidOutLeaves, laidOutEdges) = _layoutBichrome(radius);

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
                painter: _BichromeBundlingPainter(
                  leaves: laidOutLeaves,
                  edges: laidOutEdges,
                  beta: _beta,
                  segments: _segments,
                  hoveredLeaf: _hoveredLeaf,
                  colorScheme: scheme,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Splits each bundled radial spline (cluster + lineRadial + '
          'curveBundle.beta) into arc-length sub-paths via PathMetrics so '
          'flow direction reads directly along the curve from blue (source) '
          'to red (target).',
    );
  }

  void _hitTest(
    Offset local,
    Size size,
    double radius,
    List<d3h.HierarchyPointNode<_BichromeNode>> leaves,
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

class _BichromeBundlingPainter({
  required final List<d3h.HierarchyPointNode<_BichromeNode>> leaves,
  required final List<_BichromeEdge> edges,
  required final double beta,
  required final int segments,
  required final String? hoveredLeaf,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final lineGen = d3s.lineRadial<d3h.HierarchyPointNode<_BichromeNode>>()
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

    // Draw dimmed/background edges first, then focused edges on top.
    for (final pass in [false, true]) {
      for (final e in edges) {
        final isActive =
            hoveredLeaf != null &&
            (e.source.data.name == hoveredLeaf ||
                e.target.data.name == hoveredLeaf);
        if (isActive != pass) continue;

        final path = lineGen.toUiPath(e.pathNodes);
        if (hoveredLeaf == null) {
          _drawBichromePath(
            canvas,
            path,
            segments: segments,
            strokeWidth: 1.2,
            alpha: 0.34,
          );
        } else if (isActive) {
          _drawBichromePath(
            canvas,
            path,
            segments: segments,
            strokeWidth: 2.2,
            alpha: 0.94,
          );
        } else {
          canvas.drawPath(
            path,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 0.8
              ..color = colorScheme.onSurfaceVariant.withValues(alpha: 0.06),
          );
        }
      }
    }

    // Perimeter labels.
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
        textColor = _kIncomingColor;
      } else if (isInSource) {
        textColor = _kOutgoingColor;
      } else {
        textColor = colorScheme.onSurface.withValues(
          alpha: hoveredLeaf == null ? 0.8 : 0.25,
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
  bool shouldRepaint(covariant _BichromeBundlingPainter oldDelegate) =>
      beta != oldDelegate.beta ||
      segments != oldDelegate.segments ||
      hoveredLeaf != oldDelegate.hoveredLeaf ||
      colorScheme != oldDelegate.colorScheme;
}
