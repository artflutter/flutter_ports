// Original code, not ported from D3: Force-directed tree (@d3/force-directed-tree).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_force_port/flutter_d3_force_port.dart' as d3f;
import 'package:flutter_d3_hierarchy_port/flutter_d3_hierarchy_port.dart';
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:flutter_d3_timer_port/flutter_d3_timer_port.dart' as d3t;
import 'package:material_ui/material_ui.dart';

final class const _ForceTreeDatum(
  final String name, {
  final List<_ForceTreeDatum> children = const [],
});

const _ForceTreeDatum _forceTreeData = _ForceTreeDatum(
  'd3',
  children: [
    _ForceTreeDatum(
      'hierarchy',
      children: [
        _ForceTreeDatum('tree'),
        _ForceTreeDatum('cluster'),
        _ForceTreeDatum('treemap'),
        _ForceTreeDatum('partition'),
        _ForceTreeDatum('pack'),
        _ForceTreeDatum('stratify'),
      ],
    ),
    _ForceTreeDatum(
      'force',
      children: [
        _ForceTreeDatum('simulation'),
        _ForceTreeDatum('forceLink'),
        _ForceTreeDatum('forceManyBody'),
        _ForceTreeDatum('forceX'),
        _ForceTreeDatum('forceY'),
        _ForceTreeDatum('forceCollide'),
      ],
    ),
    _ForceTreeDatum(
      'shape',
      children: [
        _ForceTreeDatum(
          'curves',
          children: [
            _ForceTreeDatum('basis'),
            _ForceTreeDatum('cardinal'),
            _ForceTreeDatum('catmullRom'),
            _ForceTreeDatum('monotone'),
            _ForceTreeDatum('step'),
          ],
        ),
        _ForceTreeDatum(
          'arcs',
          children: [
            _ForceTreeDatum('arc'),
            _ForceTreeDatum('pie'),
            _ForceTreeDatum('radialArea'),
          ],
        ),
        _ForceTreeDatum('line'),
        _ForceTreeDatum('area'),
        _ForceTreeDatum('stack'),
      ],
    ),
    _ForceTreeDatum(
      'scale',
      children: [
        _ForceTreeDatum(
          'continuous',
          children: [
            _ForceTreeDatum('linear'),
            _ForceTreeDatum('log'),
            _ForceTreeDatum('pow'),
            _ForceTreeDatum('time'),
          ],
        ),
        _ForceTreeDatum(
          'ordinal',
          children: [
            _ForceTreeDatum('band'),
            _ForceTreeDatum('point'),
            _ForceTreeDatum('quantize'),
          ],
        ),
      ],
    ),
    _ForceTreeDatum(
      'geo',
      children: [
        _ForceTreeDatum('mercator'),
        _ForceTreeDatum('orthographic'),
        _ForceTreeDatum('equalEarth'),
        _ForceTreeDatum('geoPath'),
        _ForceTreeDatum('graticule'),
        _ForceTreeDatum('stream'),
      ],
    ),
    _ForceTreeDatum(
      'color',
      children: [
        _ForceTreeDatum('rgb'),
        _ForceTreeDatum('lab'),
        _ForceTreeDatum('hcl'),
        _ForceTreeDatum('interpolate'),
        _ForceTreeDatum('chromatic'),
      ],
    ),
    _ForceTreeDatum(
      'interaction',
      children: [
        _ForceTreeDatum('zoom'),
        _ForceTreeDatum('drag'),
        _ForceTreeDatum('brush'),
        _ForceTreeDatum('dispatch'),
      ],
    ),
  ],
);

final class _TreeSimNode({
  required final String name,
  required final String fullPath,
  required final int depth,
  required final int group,
  required final bool isLeaf,
  final _TreeSimNode? parentNode,
}) extends d3f.SimulationNode;

(List<_TreeSimNode>, List<d3f.SimulationLink<_TreeSimNode>>) _buildTreeGraph() {
  final root = hierarchy<_ForceTreeDatum>(
    _forceTreeData,
    (d) => d.children.isEmpty ? null : d.children,
  );
  final descendants = root.descendants();
  final nodeMap = <HierarchyNode<_ForceTreeDatum>, _TreeSimNode>{};

  int groupFor(HierarchyNode<_ForceTreeDatum> node) {
    if (node.depth == 0) return 0;
    var cur = node;
    while (cur.depth > 1 && cur.parent != null) {
      cur = cur.parent!;
    }
    final siblings = cur.parent?.children;
    if (siblings == null) return 0;
    final idx = siblings.indexOf(cur);
    return idx < 0 ? 0 : idx;
  }

  final simNodes = <_TreeSimNode>[];
  for (final hNode in descendants) {
    final fullPath = hNode
        .ancestors()
        .reversed
        .map((n) => n.data.name)
        .join(' › ');
    final simNode = _TreeSimNode(
      name: hNode.data.name,
      fullPath: fullPath,
      depth: hNode.depth,
      group: groupFor(hNode),
      isLeaf: hNode.children == null,
      parentNode: hNode.parent != null ? nodeMap[hNode.parent!] : null,
    );
    nodeMap[hNode] = simNode;
    simNodes.add(simNode);
  }

  final simLinks = <d3f.SimulationLink<_TreeSimNode>>[
    for (final link in root.links())
      d3f.SimulationLink<_TreeSimNode>(
        nodeMap[link.source]!,
        nodeMap[link.target]!,
      ),
  ];

  return (simNodes, simLinks);
}

/// Pre-settled snapshot for fast static thumbnail rendering without a timer.
final (List<_TreeSimNode>, List<d3f.SimulationLink<_TreeSimNode>>)
_settledTreeThumb = () {
  final (nodes, links) = _buildTreeGraph();
  d3f.forceSimulation<_TreeSimNode>(nodes)
    ..stop()
    ..force(
      'link',
      d3f.forceLink<_TreeSimNode, d3f.SimulationLink<_TreeSimNode>>(links)
        ..distanceConst(10)
        ..strengthConst(1),
    )
    ..force('charge', d3f.forceManyBody<_TreeSimNode>()..strengthConst(-40))
    ..force('x', d3f.ForceX<_TreeSimNode>((_, _, _) => 0)..strengthConst(0.08))
    ..force('y', d3f.ForceY<_TreeSimNode>((_, _, _) => 0)..strengthConst(0.08))
    ..tick(180);
  return (nodes, links);
}();

/// Live miniature thumbnail for the Force-directed tree gallery card.
class const ForceDirectedTreeThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [ForceDirectedTreeThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _ForceTreeThumbnailPainter(
        linkColor: scheme.outlineVariant,
        surfaceColor: scheme.surfaceContainerLowest,
        devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
      ),
    );
  }
}

class _ForceTreeThumbnailPainter({
  required final Color linkColor,
  required final Color surfaceColor,

  /// The device pixel ratio of the view: the link strokes are hairlines
  /// whose alpha keeps the ink of their logical width.
  required final double devicePixelRatio,
}) extends CustomPainter {
  static final List<Color> _palette = schemeTableau10.toUiColors();

  @override
  void paint(Canvas canvas, Size size) {
    final (nodes, links) = _settledTreeThumb;
    var minX = double.infinity;
    var maxX = double.negativeInfinity;
    var minY = double.infinity;
    var maxY = double.negativeInfinity;
    for (final n in nodes) {
      if (n.x < minX) minX = n.x;
      if (n.x > maxX) maxX = n.x;
      if (n.y < minY) minY = n.y;
      if (n.y > maxY) maxY = n.y;
    }
    final spanX = math.max<double>(1, maxX - minX);
    final spanY = math.max<double>(1, maxY - minY);
    const pad = 12.0;
    final scale = math.min(
      (size.width - pad * 2) / spanX,
      (size.height - pad * 2) / spanY,
    );
    final ox = size.width / 2 - (minX + maxX) * 0.5 * scale;
    final oy = size.height / 2 - (minY + maxY) * 0.5 * scale;

    // The links are hairlines (width 0, one device pixel), the cheapest
    // stroke on the web renderer; the alpha scaled by
    // width * devicePixelRatio keeps the ink of the old 0.95 px stroke.
    final linkPaint = Paint()
      ..color = linkColor.withValues(
        alpha: (linkColor.a * 0.95 * devicePixelRatio).clamp(0.0, 1.0),
      )
      ..strokeWidth = 0;
    for (final l in links) {
      canvas.drawLine(
        Offset(ox + l.source.x * scale, oy + l.source.y * scale),
        Offset(ox + l.target.x * scale, oy + l.target.y * scale),
        linkPaint,
      );
    }

    final fillPaint = Paint()..style = PaintingStyle.fill;
    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    for (final n in nodes) {
      final pos = Offset(ox + n.x * scale, oy + n.y * scale);
      final color = _palette[n.group % _palette.length];
      if (n.isLeaf) {
        fillPaint.color = color;
        canvas.drawCircle(pos, 2.7, fillPaint);
      } else {
        fillPaint.color = surfaceColor;
        strokePaint.color = color;
        canvas
          ..drawCircle(pos, 3.2, fillPaint)
          ..drawCircle(pos, 3.2, strokePaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ForceTreeThumbnailPainter oldDelegate) =>
      linkColor != oldDelegate.linkColor ||
      surfaceColor != oldDelegate.surfaceColor ||
      devicePixelRatio != oldDelegate.devicePixelRatio;
}

/// Interactive Force-directed tree (`@d3/force-directed-tree`).
class const ForceDirectedTreePage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [ForceDirectedTreePage].
  this;

  @override
  State<ForceDirectedTreePage> createState() => _ForceDirectedTreePageState();
}

class _ForceDirectedTreePageState()
    extends State<ForceDirectedTreePage>
    with SingleTickerProviderStateMixin {
  late final d3t.FlutterTimerClock _clock = d3t.FlutterTimerClock(this);
  d3t.TimerClock? _previousClock;
  bool _tickerActive = false;

  late List<_TreeSimNode> _nodes;
  late List<d3f.SimulationLink<_TreeSimNode>> _links;
  d3f.ForceSimulation<_TreeSimNode>? _simulation;
  d3f.ForceManyBody<_TreeSimNode>? _chargeForce;
  d3f.ForceLink<_TreeSimNode, d3f.SimulationLink<_TreeSimNode>>? _linkForce;

  double _chargeStrength = -55;
  double _linkDistance = 16;
  _TreeSimNode? _draggedNode;
  final ValueNotifier<_TreeSimNode?> _hoveredNode = ValueNotifier(null);
  final ValueNotifier<int> _frame = ValueNotifier<int>(0);
  final ValueNotifier<String> _status = ValueNotifier<String>(
    'Drag any branch or leaf to pull the hierarchy tree.',
  );

  @override
  void initState() {
    super.initState();
    final (nodes, links) = _buildTreeGraph();
    _nodes = nodes;
    _links = links;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final active = TickerMode.valuesOf(context).enabled;
    if (active == _tickerActive) return;
    _tickerActive = active;
    if (active) {
      _previousClock = d3t.setTimerClock(_clock);
      if (_simulation == null) {
        _initSimulation();
      } else {
        _simulation!.restart();
      }
    } else {
      _simulation?.stop();
      if (_previousClock case final prev?) {
        d3t.setTimerClock(prev);
        _previousClock = null;
      }
    }
  }

  void _initSimulation() {
    _chargeForce = d3f.forceManyBody<_TreeSimNode>()
      ..strengthConst(_chargeStrength);
    _linkForce =
        d3f.forceLink<_TreeSimNode, d3f.SimulationLink<_TreeSimNode>>(_links)
          ..distanceConst(_linkDistance)
          ..strengthConst(1);
    _simulation = d3f.forceSimulation<_TreeSimNode>(_nodes)
      ..force('link', _linkForce)
      ..force('charge', _chargeForce)
      ..force(
        'x',
        d3f.ForceX<_TreeSimNode>((_, _, _) => 0)..strengthConst(0.08),
      )
      ..force(
        'y',
        d3f.ForceY<_TreeSimNode>((_, _, _) => 0)..strengthConst(0.08),
      )
      ..on('tick.gallery', (_) {
        _frame.value++;
      });
  }

  void _reheat() {
    for (final n in _nodes) {
      n
        ..fx = null
        ..fy = null;
    }
    _simulation
      ?..alpha = 1
      ..restart();
    _status.value = 'Reheated tree simulation (alpha = 1.0).';
  }

  @override
  void dispose() {
    _simulation?.stop();
    if (_previousClock case final prev?) {
      d3t.setTimerClock(prev);
      _previousClock = null;
    }
    _clock.dispose();
    _hoveredNode.dispose();
    _frame.dispose();
    _status.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 500,
      controls: Wrap(
        spacing: 14,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Charge',
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              SizedBox(
                width: 120,
                child: Slider(
                  value: _chargeStrength,
                  min: -120,
                  max: -15,
                  onChanged: (v) {
                    setState(() => _chargeStrength = v);
                    _chargeForce?.strengthConst(v);
                    _simulation
                      ?..alpha = 0.5
                      ..restart();
                  },
                ),
              ),
              Text(
                '${_chargeStrength.round()}',
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(fontFamily: 'monospace'),
              ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Link',
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              SizedBox(
                width: 110,
                child: Slider(
                  value: _linkDistance,
                  min: 4,
                  max: 38,
                  onChanged: (v) {
                    setState(() => _linkDistance = v);
                    _linkForce?.distanceConst(v);
                    _simulation
                      ?..alpha = 0.5
                      ..restart();
                  },
                ),
              ),
              Text(
                '${_linkDistance.round()}',
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(fontFamily: 'monospace'),
              ),
            ],
          ),
          FilledButton.tonalIcon(
            onPressed: _reheat,
            icon: const Icon(Icons.refresh, size: 16),
            label: const Text('Reheat'),
          ),
        ],
      ),
      readout: ValueListenableBuilder<String>(
        valueListenable: _status,
        builder: (context, text, _) => Text(
          '$text  (${_nodes.length} nodes · ${_links.length} tree links)',
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: scheme.onSurfaceVariant),
        ),
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          final cx = size.width / 2;
          final cy = size.height / 2;

          return MouseRegion(
            onHover: (e) {
              if (_draggedNode != null) return;
              final found = _simulation?.find(
                e.localPosition.dx - cx,
                e.localPosition.dy - cy,
                18,
              );
              if (found != _hoveredNode.value) {
                _hoveredNode.value = found;
                _status.value = found == null
                    ? 'Drag any branch or leaf to pull the hierarchy tree.'
                    : '${found.fullPath} (${found.isLeaf ? 'leaf' : 'branch'}, '
                          'depth ${found.depth})';
              }
            },
            onExit: (_) {
              if (_draggedNode == null) {
                _hoveredNode.value = null;
                _status.value =
                    'Drag any branch or leaf to pull the hierarchy tree.';
              }
            },
            child: GestureDetector(
              onPanStart: (details) {
                final simX = details.localPosition.dx - cx;
                final simY = details.localPosition.dy - cy;
                final found = _simulation?.find(simX, simY, 24);
                if (found != null) {
                  _draggedNode = found
                    ..fx = found.x
                    ..fy = found.y;
                  _hoveredNode.value = found;
                  _simulation
                    ?..alphaTarget = 0.3
                    ..restart();
                  _status.value = 'Dragging ${found.fullPath}';
                }
              },
              onPanUpdate: (details) {
                final node = _draggedNode;
                if (node == null) return;
                node
                  ..fx = details.localPosition.dx - cx
                  ..fy = details.localPosition.dy - cy;
                _frame.value++;
              },
              onPanEnd: (_) {
                final node = _draggedNode;
                if (node != null) {
                  node
                    ..fx = null
                    ..fy = null;
                  _draggedNode = null;
                  _simulation?.alphaTarget = 0;
                  _status.value =
                      'Drag any branch or leaf to pull the hierarchy tree.';
                }
              },
              child: CustomPaint(
                size: size,
                painter: _ForceTreePainter(
                  nodes: _nodes,
                  links: _links,
                  frame: _frame,
                  hoveredNode: _hoveredNode,
                  colorScheme: scheme,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_hierarchy_port (hierarchy, descendants, '
          'links), flutter_d3_force_port (forceSimulation, forceLink, '
          'forceManyBody, ForceX, ForceY), flutter_d3_timer_port '
          '(FlutterTimerClock), and flutter_d3_scale_chromatic_port.',
    );
  }
}

class _ForceTreePainter({
  required final List<_TreeSimNode> nodes,
  required final List<d3f.SimulationLink<_TreeSimNode>> links,
  required final ValueNotifier<int> frame,
  required final ValueNotifier<_TreeSimNode?> hoveredNode,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  this : super(repaint: Listenable.merge([frame, hoveredNode]));

  static final List<Color> _palette = schemeTableau10.toUiColors();

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final hovered = hoveredNode.value;

    final ancestorSet = <_TreeSimNode>{};
    var cur = hovered;
    while (cur != null) {
      ancestorSet.add(cur);
      cur = cur.parentNode;
    }

    canvas
      ..save()
      ..translate(cx, cy);

    final linkPaint = Paint()..strokeCap = StrokeCap.round;
    for (final link in links) {
      final isHighlighted =
          hovered != null && ancestorSet.contains(link.target);
      final color = _palette[link.target.group % _palette.length];
      linkPaint
        ..color = isHighlighted
            ? color
            : colorScheme.onSurfaceVariant.withValues(
                alpha: hovered == null ? 0.36 : 0.16,
              )
        ..strokeWidth = isHighlighted ? 2.4 : 1.3;
      canvas.drawLine(
        Offset(link.source.x, link.source.y),
        Offset(link.target.x, link.target.y),
        linkPaint,
      );
    }

    final fillPaint = Paint()..style = PaintingStyle.fill;
    final strokePaint = Paint()..style = PaintingStyle.stroke;

    for (final node in nodes) {
      final pos = Offset(node.x, node.y);
      final isDragging = node.fx != null;
      final isAnc = ancestorSet.contains(node);
      final color = node.depth == 0
          ? colorScheme.onSurface
          : _palette[node.group % _palette.length];
      final alpha = hovered == null || isAnc ? 1.0 : 0.35;

      final r = isDragging
          ? 7.8
          : node.depth == 0
          ? 6.8
          : node.isLeaf
          ? 4.6
          : 5.4;

      if (node.isLeaf) {
        fillPaint.color = color.withValues(alpha: alpha);
        strokePaint
          ..color = colorScheme.surfaceContainerLowest
          ..strokeWidth = 1.4;
        canvas
          ..drawCircle(pos, r, fillPaint)
          ..drawCircle(pos, r, strokePaint);
      } else {
        // Hollow interior with colored ring for internal branch nodes, matching
        // `@d3/force-directed-tree`.
        fillPaint.color = colorScheme.surfaceContainerLowest;
        strokePaint
          ..color = color.withValues(alpha: alpha)
          ..strokeWidth = isAnc ? 2.6 : 2.0;
        canvas
          ..drawCircle(pos, r, fillPaint)
          ..drawCircle(pos, r, strokePaint);
      }

      if (!node.isLeaf || isAnc || isDragging) {
        final tp = TextPainter(
          text: TextSpan(
            text: node.name,
            style: TextStyle(
              color: isAnc
                  ? colorScheme.onSurface
                  : colorScheme.onSurface.withValues(alpha: 0.78),
              fontSize: node.depth <= 1 || isAnc ? 10.5 : 9.2,
              fontWeight: node.depth <= 1 || isAnc
                  ? FontWeight.w700
                  : FontWeight.w500,
            ),
          ),
          textDirection: TextDirection.ltr,
          maxLines: 1,
        )..layout();
        tp.paint(canvas, Offset(pos.dx + r + 4, pos.dy - tp.height / 2));
      }
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ForceTreePainter oldDelegate) =>
      colorScheme != oldDelegate.colorScheme;
}
