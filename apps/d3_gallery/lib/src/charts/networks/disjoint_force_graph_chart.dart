// Original code, not ported from D3: Disjoint force-directed graph (@d3/disjoint-force-directed-graph/2).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_force_port/flutter_d3_force_port.dart' as d3f;
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:flutter_d3_timer_port/flutter_d3_timer_port.dart' as d3t;
import 'package:material_ui/material_ui.dart';

const List<String> _componentNames = [
  'Visual Encoding',
  'Graph Layouts',
  'Spatial Indexing',
  'Color Science',
  'Time Series',
  'Cartography',
  'Interaction',
];

final class _CitationNode(
  final String id,
  final int component,
  final int citations,
) extends d3f.SimulationNode;

(List<_CitationNode>, List<d3f.SimulationLink<_CitationNode>>)
_buildDisjointCitationGraph() {
  final rng = math.Random(42);
  final nodes = <_CitationNode>[];
  final links = <d3f.SimulationLink<_CitationNode>>[];
  const componentSizes = [13, 10, 9, 8, 6, 5, 4];

  for (var c = 0; c < componentSizes.length; c++) {
    final size = componentSizes[c];
    final startIdx = nodes.length;
    for (var i = 0; i < size; i++) {
      final citations = i == 0
          ? 24 + rng.nextInt(18)
          : (i < 3 ? 10 + rng.nextInt(12) : 2 + rng.nextInt(8));
      nodes.add(_CitationNode('P${c + 1}.${i + 1}', c, citations));
    }
    // Build a connected spanning backbone plus occasional intra-component
    // co-citation triangles, while keeping components strictly disjoint.
    for (var i = 1; i < size; i++) {
      final parent = i <= 2 ? 0 : rng.nextInt(i);
      links.add(
        d3f.SimulationLink<_CitationNode>(
          nodes[startIdx + i],
          nodes[startIdx + parent],
        ),
      );
      if (i > 2 && rng.nextDouble() < 0.32) {
        final extra = rng.nextInt(i);
        if (extra != parent) {
          links.add(
            d3f.SimulationLink<_CitationNode>(
              nodes[startIdx + i],
              nodes[startIdx + extra],
            ),
          );
        }
      }
    }
  }
  return (nodes, links);
}

/// Pre-settled snapshot for fast thumbnail rendering without a live timer.
final (List<_CitationNode>, List<d3f.SimulationLink<_CitationNode>>)
_settledThumb = () {
  final (nodes, links) = _buildDisjointCitationGraph();
  d3f.forceSimulation<_CitationNode>(nodes)
    ..stop()
    ..force(
      'link',
      d3f.forceLink<_CitationNode, d3f.SimulationLink<_CitationNode>>(links)
        ..distanceConst(16),
    )
    ..force('charge', d3f.forceManyBody<_CitationNode>()..strengthConst(-28))
    ..force('x', d3f.forceX<_CitationNode>()..strengthConst(0.08))
    ..force('y', d3f.forceY<_CitationNode>()..strengthConst(0.08))
    ..tick(150);
  return (nodes, links);
}();

/// Static miniature thumbnail for the Disjoint force-directed graph card.
class const DisjointForceGraphThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [DisjointForceGraphThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _DisjointThumbnailPainter(linkColor: scheme.outlineVariant),
    );
  }
}

class _DisjointThumbnailPainter({required final Color linkColor})
    extends CustomPainter {
  static final List<Color> _palette = schemeTableau10.toUiColors();

  @override
  void paint(Canvas canvas, Size size) {
    final (nodes, links) = _settledThumb;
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

    final linkPaint = Paint()
      ..color = linkColor
      ..strokeWidth = 0.9;
    for (final l in links) {
      canvas.drawLine(
        Offset(ox + l.source.x * scale, oy + l.source.y * scale),
        Offset(ox + l.target.x * scale, oy + l.target.y * scale),
        linkPaint,
      );
    }

    final nodePaint = Paint()..style = PaintingStyle.fill;
    for (final n in nodes) {
      nodePaint.color = _palette[n.component % _palette.length];
      canvas.drawCircle(
        Offset(ox + n.x * scale, oy + n.y * scale),
        2.5 + math.sqrt(n.citations) * 0.35,
        nodePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DisjointThumbnailPainter oldDelegate) =>
      linkColor != oldDelegate.linkColor;
}

/// Interactive Disjoint force-directed graph
/// (`@d3/disjoint-force-directed-graph/2`).
class const DisjointForceGraphPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [DisjointForceGraphPage].
  this;

  @override
  State<DisjointForceGraphPage> createState() => _DisjointForceGraphPageState();
}

class _DisjointForceGraphPageState()
    extends State<DisjointForceGraphPage>
    with SingleTickerProviderStateMixin {
  late final d3t.FlutterTimerClock _clock = d3t.FlutterTimerClock(this);
  d3t.TimerClock? _previousClock;
  bool _tickerActive = false;

  late List<_CitationNode> _nodes;
  late List<d3f.SimulationLink<_CitationNode>> _links;
  d3f.ForceSimulation<_CitationNode>? _simulation;
  d3f.ForceX<_CitationNode>? _forceX;
  d3f.ForceY<_CitationNode>? _forceY;

  double _gravity = 0.08;
  _CitationNode? _draggedNode;
  _CitationNode? _hoveredNode;
  final ValueNotifier<int> _frame = ValueNotifier<int>(0);
  final ValueNotifier<String> _status = ValueNotifier<String>(
    'Drag any node; ForceX + ForceY keep detached components in frame.',
  );

  @override
  void initState() {
    super.initState();
    final (nodes, links) = _buildDisjointCitationGraph();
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
    _forceX = d3f.forceX<_CitationNode>()..strengthConst(_gravity);
    _forceY = d3f.forceY<_CitationNode>()..strengthConst(_gravity);
    _simulation = d3f.forceSimulation<_CitationNode>(_nodes)
      ..force(
        'link',
        d3f.forceLink<_CitationNode, d3f.SimulationLink<_CitationNode>>(_links)
          ..distanceConst(28),
      )
      ..force('charge', d3f.forceManyBody<_CitationNode>()..strengthConst(-52))
      ..force('x', _forceX)
      ..force('y', _forceY)
      ..force(
        'collide',
        d3f.ForceCollide<_CitationNode>(
          (n, _, _) => 5 + math.sqrt(n.citations) * 0.9,
        ),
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
    _status.value = 'Reheated disjoint citation simulation (alpha = 1.0).';
  }

  @override
  void dispose() {
    _simulation?.stop();
    if (_previousClock case final prev?) {
      d3t.setTimerClock(prev);
      _previousClock = null;
    }
    _clock.dispose();
    _frame.dispose();
    _status.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final palette = schemeTableau10.toUiColors();

    return GalleryChartScaffold(
      entry: widget.entry,
      controls: Wrap(
        spacing: 12,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'X/Y Pull',
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              SizedBox(
                width: 140,
                child: Slider(
                  value: _gravity,
                  min: 0.02,
                  max: 0.24,
                  onChanged: (v) {
                    setState(() => _gravity = v);
                    _forceX?.strengthConst(v);
                    _forceY?.strengthConst(v);
                    _simulation
                      ?..alpha = 0.5
                      ..restart();
                  },
                ),
              ),
              Text(
                _gravity.toStringAsFixed(2),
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
          for (var i = 0; i < _componentNames.length; i++)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: palette[i % palette.length],
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  _componentNames[i],
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
        ],
      ),
      readout: ValueListenableBuilder<String>(
        valueListenable: _status,
        builder: (context, text, _) => Text(
          '$text  (${_componentNames.length} components · '
          '${_nodes.length} papers · ${_links.length} citations)',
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
            onHover: (event) {
              if (_draggedNode != null) return;
              final found = _simulation?.find(
                event.localPosition.dx - cx,
                event.localPosition.dy - cy,
                18,
              );
              if (!identical(found, _hoveredNode)) {
                _hoveredNode = found;
                _frame.value++;
                if (found != null) {
                  _status.value =
                      '${found.id} · ${_componentNames[found.component]} '
                      '(${found.citations} citations)';
                } else {
                  _status.value =
                      'Drag any node; ForceX + ForceY keep detached '
                      'components in frame.';
                }
              }
            },
            onExit: (_) {
              if (_hoveredNode != null) {
                _hoveredNode = null;
                _frame.value++;
              }
            },
            child: GestureDetector(
              onPanStart: (details) {
                final found = _simulation?.find(
                  details.localPosition.dx - cx,
                  details.localPosition.dy - cy,
                  24,
                );
                if (found != null) {
                  _draggedNode = found
                    ..fx = found.x
                    ..fy = found.y;
                  _simulation
                    ?..alphaTarget = 0.3
                    ..restart();
                  _status.value =
                      'Dragging ${found.id} '
                      '(${_componentNames[found.component]})';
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
                      'Drag any node; ForceX + ForceY keep detached '
                      'components in frame.';
                }
              },
              child: CustomPaint(
                size: size,
                painter: _DisjointForcePainter(
                  nodes: _nodes,
                  links: _links,
                  frame: _frame,
                  colorScheme: scheme,
                  getHovered: () => _hoveredNode ?? _draggedNode,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Unlike forceCenter (which only translates the mean centroid), '
          'ForceX + ForceY exert independent restoring forces toward the '
          'origin so disconnected subgraphs cannot drift off-screen. Built '
          'with flutter_d3_force_port and flutter_d3_timer_port.',
    );
  }
}

class _DisjointForcePainter({
  required final List<_CitationNode> nodes,
  required final List<d3f.SimulationLink<_CitationNode>> links,
  required final ValueNotifier<int> frame,
  required final ColorScheme colorScheme,
  required final _CitationNode? Function() getHovered,
}) extends CustomPainter {
  this : super(repaint: frame);

  static final List<Color> _palette = schemeTableau10.toUiColors();

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final active = getHovered();

    canvas
      ..save()
      ..translate(cx, cy);

    final linkPaint = Paint()..strokeWidth = 1.3;
    for (final link in links) {
      final inActiveComp =
          active == null || link.source.component == active.component;
      linkPaint
        ..color = inActiveComp
            ? colorScheme.onSurfaceVariant.withValues(
                alpha: active != null ? 0.65 : 0.35,
              )
            : colorScheme.outlineVariant.withValues(alpha: 0.25)
        ..strokeWidth = active != null && inActiveComp ? 1.8 : 1.2;
      canvas.drawLine(
        Offset(link.source.x, link.source.y),
        Offset(link.target.x, link.target.y),
        linkPaint,
      );
    }

    final fillPaint = Paint()..style = PaintingStyle.fill;
    final haloPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..color = colorScheme.surfaceContainerLowest;

    for (final node in nodes) {
      final pos = Offset(node.x, node.y);
      final baseR = 3.8 + math.sqrt(node.citations) * 0.72;
      final r = identical(node, active) ? baseR + 2.2 : baseR;
      final dimmed = active != null && node.component != active.component;
      final color = _palette[node.component % _palette.length];
      fillPaint.color = dimmed ? color.withValues(alpha: 0.22) : color;
      canvas
        ..drawCircle(pos, r, fillPaint)
        ..drawCircle(pos, r, haloPaint);
    }

    if (active != null) {
      final tp = TextPainter(
        text: TextSpan(
          text: '${active.id} · ${_componentNames[active.component]}',
          style: TextStyle(
            color: colorScheme.onSurface,
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final labelPos = Offset(active.x + 12, active.y - tp.height / 2);
      final bg = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          labelPos.dx - 5,
          labelPos.dy - 2,
          tp.width + 10,
          tp.height + 4,
        ),
        const Radius.circular(4),
      );
      canvas
        ..drawRRect(
          bg,
          Paint()..color = colorScheme.surface.withValues(alpha: 0.92),
        )
        ..drawRRect(
          bg,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.8
            ..color = colorScheme.outlineVariant,
        );
      tp.paint(canvas, labelPos);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _DisjointForcePainter oldDelegate) =>
      colorScheme != oldDelegate.colorScheme;
}
