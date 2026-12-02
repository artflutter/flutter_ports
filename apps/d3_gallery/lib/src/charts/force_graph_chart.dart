// Original code, not ported from D3: Force-directed graph (@d3/force-directed-graph/2).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_force_port/flutter_d3_force_port.dart' as d3f;
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:flutter_d3_timer_port/flutter_d3_timer_port.dart' as d3t;
import 'package:material_ui/material_ui.dart';

final class _GraphNode(final String id, final int group)
    extends d3f.SimulationNode;

(List<_GraphNode>, List<d3f.SimulationLink<_GraphNode>>) _buildClusterGraph() {
  final rng = math.Random(17);
  final nodes = <_GraphNode>[];
  final links = <d3f.SimulationLink<_GraphNode>>[];
  const groups = 6;
  const perGroup = 11;

  for (var g = 0; g < groups; g++) {
    for (var k = 0; k < perGroup; k++) {
      final node = _GraphNode('C${g + 1}-${k + 1}', g);
      nodes.add(node);
      if (k > 0) {
        final parent = g * perGroup + rng.nextInt(k);
        links.add(d3f.SimulationLink<_GraphNode>(node, nodes[parent]));
        if (k > 2 && rng.nextDouble() < 0.35) {
          final extra = g * perGroup + rng.nextInt(k);
          if (extra != parent) {
            links.add(d3f.SimulationLink<_GraphNode>(node, nodes[extra]));
          }
        }
      }
    }
  }

  // Inter-cluster bridges.
  for (var g = 0; g < groups; g++) {
    final next = (g + 1) % groups;
    links.add(
      d3f.SimulationLink<_GraphNode>(
        nodes[g * perGroup],
        nodes[next * perGroup + 1],
      ),
    );
    final across = (g + 2) % groups;
    if (g < 3) {
      links.add(
        d3f.SimulationLink<_GraphNode>(
          nodes[g * perGroup + 3],
          nodes[across * perGroup + 4],
        ),
      );
    }
  }

  return (nodes, links);
}

/// Pre-settled snapshot for fast thumbnail rendering without a live timer.
final (List<_GraphNode>, List<d3f.SimulationLink<_GraphNode>>) _settledThumb =
    () {
      final (nodes, links) = _buildClusterGraph();
      d3f.forceSimulation<_GraphNode>(nodes)
        ..stop()
        ..force(
          'link',
          d3f.forceLink<_GraphNode, d3f.SimulationLink<_GraphNode>>(links)
            ..distanceConst(16),
        )
        ..force('charge', d3f.forceManyBody<_GraphNode>()..strengthConst(-24))
        ..force('center', d3f.forceCenter<_GraphNode>())
        ..tick(120);
      return (nodes, links);
    }();

/// Live miniature thumbnail for the Force-directed graph gallery card.
class const ForceGraphThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [ForceGraphThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _ForceThumbnailPainter(
        linkColor: scheme.outlineVariant,
        devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
      ),
    );
  }
}

class _ForceThumbnailPainter({
  required final Color linkColor,
  required final double devicePixelRatio,
}) extends CustomPainter {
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

    // A hairline (width 0, one device pixel) is the cheapest stroke on the
    // web renderer; the alpha scaled by width * devicePixelRatio keeps the
    // ink of the old 0.9 logical px stroke.
    final linkPaint = Paint()
      ..color = linkColor.withValues(
        alpha: (linkColor.a * 0.9 * devicePixelRatio).clamp(0.0, 1.0),
      )
      ..strokeWidth = 0;
    for (final l in links) {
      canvas.drawLine(
        Offset(ox + l.source.x * scale, oy + l.source.y * scale),
        Offset(ox + l.target.x * scale, oy + l.target.y * scale),
        linkPaint,
      );
    }

    final nodePaint = Paint()..style = PaintingStyle.fill;
    for (final n in nodes) {
      nodePaint.color = _palette[n.group % _palette.length];
      canvas.drawCircle(
        Offset(ox + n.x * scale, oy + n.y * scale),
        3.2,
        nodePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ForceThumbnailPainter oldDelegate) =>
      linkColor != oldDelegate.linkColor ||
      devicePixelRatio != oldDelegate.devicePixelRatio;
}

/// Interactive Force-directed graph (`@d3/force-directed-graph/2`).
class const ForceGraphPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [ForceGraphPage].
  this;

  @override
  State<ForceGraphPage> createState() => _ForceGraphPageState();
}

class _ForceGraphPageState()
    extends State<ForceGraphPage>
    with SingleTickerProviderStateMixin {
  late final d3t.FlutterTimerClock _clock = d3t.FlutterTimerClock(this);
  d3t.TimerClock? _previousClock;
  bool _tickerActive = false;

  late List<_GraphNode> _nodes;
  late List<d3f.SimulationLink<_GraphNode>> _links;
  d3f.ForceSimulation<_GraphNode>? _simulation;
  d3f.ForceManyBody<_GraphNode>? _chargeForce;

  double _chargeStrength = -55;
  _GraphNode? _draggedNode;
  final ValueNotifier<int> _frame = ValueNotifier<int>(0);
  final ValueNotifier<String> _status = ValueNotifier<String>(
    'Drag any node to pin & pull the network.',
  );

  @override
  void initState() {
    super.initState();
    final (nodes, links) = _buildClusterGraph();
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
    _chargeForce = d3f.forceManyBody<_GraphNode>()
      ..strengthConst(_chargeStrength);
    _simulation = d3f.forceSimulation<_GraphNode>(_nodes)
      ..force(
        'link',
        d3f.forceLink<_GraphNode, d3f.SimulationLink<_GraphNode>>(_links)
          ..distanceConst(28),
      )
      ..force('charge', _chargeForce)
      ..force('center', d3f.forceCenter<_GraphNode>())
      ..force('collide', d3f.ForceCollide<_GraphNode>((_, _, _) => 7))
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
    _status.value = 'Reheated simulation (alpha = 1.0).';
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
                'Charge',
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              SizedBox(
                width: 140,
                child: Slider(
                  value: _chargeStrength,
                  min: -140,
                  max: -10,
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
          '$text  (${_nodes.length} nodes · ${_links.length} links)',
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: scheme.onSurfaceVariant),
        ),
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          final cx = size.width / 2;
          final cy = size.height / 2;

          return GestureDetector(
            onPanStart: (details) {
              final simX = details.localPosition.dx - cx;
              final simY = details.localPosition.dy - cy;
              final found = _simulation?.find(simX, simY, 24);
              if (found != null) {
                _draggedNode = found
                  ..fx = found.x
                  ..fy = found.y;
                _simulation
                  ?..alphaTarget = 0.3
                  ..restart();
                _status.value =
                    'Dragging ${found.id} (cluster ${found.group + 1})';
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
                _status.value = 'Drag any node to pin & pull the network.';
              }
            },
            child: CustomPaint(
              size: size,
              painter: _ForceGraphPainter(
                nodes: _nodes,
                links: _links,
                frame: _frame,
                colorScheme: scheme,
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_force_port (forceSimulation, forceLink, '
          'forceManyBody, forceCenter, ForceCollide), flutter_d3_timer_port '
          '(FlutterTimerClock), and flutter_d3_scale_chromatic_port.',
    );
  }
}

class _ForceGraphPainter({
  required final List<_GraphNode> nodes,
  required final List<d3f.SimulationLink<_GraphNode>> links,
  required final ValueNotifier<int> frame,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  this : super(repaint: frame);

  static final List<Color> _palette = schemeTableau10.toUiColors();

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;

    canvas
      ..save()
      ..translate(cx, cy);

    final linkPaint = Paint()
      ..color = colorScheme.onSurfaceVariant.withValues(alpha: 0.35)
      ..strokeWidth = 1.3;
    for (final link in links) {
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
      final r = node.fx != null ? 8.0 : 5.8;
      fillPaint.color = _palette[node.group % _palette.length];
      canvas
        ..drawCircle(pos, r, fillPaint)
        ..drawCircle(pos, r, haloPaint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ForceGraphPainter oldDelegate) =>
      colorScheme != oldDelegate.colorScheme;
}
