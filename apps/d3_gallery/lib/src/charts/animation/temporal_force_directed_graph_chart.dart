// Original code, not ported from D3: Temporal Force-Directed Graph (@d3/temporal-force-directed-graph).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_force_port/flutter_d3_force_port.dart';
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:material_ui/material_ui.dart';

const int _timeStepCount = 16;

final class const _NodeSpec(
  final String id,
  final String label,
  final int group,
  final int startStep,
  final int endStep,
);

final class const _EdgeSpec(
  final String sourceId,
  final String targetId,
  final int startStep,
  final int endStep,
  final double weight,
);

const List<String> _groupNames = ['Core Ops', 'Research', 'Design', 'Platform'];

const List<_NodeSpec> _nodeSpecs = [
  _NodeSpec('n0', 'Ada', 0, 0, 15),
  _NodeSpec('n1', 'Bram', 0, 0, 14),
  _NodeSpec('n2', 'Cora', 0, 0, 12),
  _NodeSpec('n3', 'Dax', 0, 2, 15),
  _NodeSpec('n4', 'Elin', 0, 4, 15),
  _NodeSpec('n5', 'Finn', 0, 7, 13),
  _NodeSpec('n6', 'Gia', 1, 0, 15),
  _NodeSpec('n7', 'Hugo', 1, 1, 13),
  _NodeSpec('n8', 'Iris', 1, 2, 15),
  _NodeSpec('n9', 'Juno', 1, 3, 11),
  _NodeSpec('n10', 'Kian', 1, 5, 15),
  _NodeSpec('n11', 'Lina', 1, 8, 15),
  _NodeSpec('n12', 'Milo', 2, 0, 10),
  _NodeSpec('n13', 'Nora', 2, 1, 15),
  _NodeSpec('n14', 'Omar', 2, 3, 14),
  _NodeSpec('n15', 'Pia', 2, 5, 15),
  _NodeSpec('n16', 'Quinn', 2, 6, 15),
  _NodeSpec('n17', 'Rhea', 2, 9, 15),
  _NodeSpec('n18', 'Soren', 3, 2, 15),
  _NodeSpec('n19', 'Tessa', 3, 4, 15),
  _NodeSpec('n20', 'Uri', 3, 6, 14),
  _NodeSpec('n21', 'Vera', 3, 7, 15),
  _NodeSpec('n22', 'Wren', 3, 9, 15),
  _NodeSpec('n23', 'Zane', 3, 10, 15),
];

const List<_EdgeSpec> _edgeSpecs = [
  // Core Ops internal
  _EdgeSpec('n0', 'n1', 0, 14, 1.5),
  _EdgeSpec('n0', 'n2', 0, 12, 1.2),
  _EdgeSpec('n1', 'n2', 0, 11, 1),
  _EdgeSpec('n0', 'n3', 2, 15, 1.4),
  _EdgeSpec('n1', 'n3', 3, 13, 1),
  _EdgeSpec('n3', 'n4', 4, 15, 1.3),
  _EdgeSpec('n0', 'n4', 5, 15, 1.1),
  _EdgeSpec('n4', 'n5', 7, 13, 1),
  _EdgeSpec('n3', 'n5', 8, 12, 0.9),
  // Research internal
  _EdgeSpec('n6', 'n7', 1, 12, 1.4),
  _EdgeSpec('n6', 'n8', 2, 15, 1.5),
  _EdgeSpec('n7', 'n8', 2, 13, 1.1),
  _EdgeSpec('n7', 'n9', 3, 10, 1),
  _EdgeSpec('n8', 'n9', 4, 11, 1),
  _EdgeSpec('n8', 'n10', 5, 15, 1.4),
  _EdgeSpec('n6', 'n10', 6, 14, 1.1),
  _EdgeSpec('n10', 'n11', 8, 15, 1.3),
  _EdgeSpec('n8', 'n11', 9, 15, 1.2),
  // Design internal
  _EdgeSpec('n12', 'n13', 1, 10, 1.3),
  _EdgeSpec('n13', 'n14', 3, 14, 1.4),
  _EdgeSpec('n12', 'n14', 3, 9, 0.9),
  _EdgeSpec('n13', 'n15', 5, 15, 1.3),
  _EdgeSpec('n14', 'n15', 5, 13, 1.1),
  _EdgeSpec('n15', 'n16', 6, 15, 1.4),
  _EdgeSpec('n13', 'n16', 7, 15, 1),
  _EdgeSpec('n16', 'n17', 9, 15, 1.3),
  _EdgeSpec('n15', 'n17', 10, 15, 1.1),
  // Platform internal
  _EdgeSpec('n18', 'n19', 4, 15, 1.5),
  _EdgeSpec('n18', 'n20', 6, 14, 1.2),
  _EdgeSpec('n19', 'n20', 6, 13, 1.1),
  _EdgeSpec('n19', 'n21', 7, 15, 1.4),
  _EdgeSpec('n20', 'n21', 7, 14, 1),
  _EdgeSpec('n21', 'n22', 9, 15, 1.3),
  _EdgeSpec('n18', 'n22', 10, 15, 1.1),
  _EdgeSpec('n21', 'n23', 10, 15, 1.4),
  _EdgeSpec('n22', 'n23', 11, 15, 1.2),
  // Cross-team bridges evolving over time
  _EdgeSpec('n0', 'n6', 0, 15, 1.2),
  _EdgeSpec('n2', 'n12', 1, 9, 1),
  _EdgeSpec('n6', 'n13', 2, 14, 1.1),
  _EdgeSpec('n3', 'n18', 3, 15, 1.3),
  _EdgeSpec('n8', 'n14', 4, 12, 1),
  _EdgeSpec('n4', 'n19', 5, 15, 1.2),
  _EdgeSpec('n10', 'n18', 6, 14, 1.1),
  _EdgeSpec('n15', 'n20', 7, 13, 1),
  _EdgeSpec('n11', 'n16', 8, 15, 1.2),
  _EdgeSpec('n5', 'n21', 8, 13, 1),
  _EdgeSpec('n16', 'n22', 10, 15, 1.3),
  _EdgeSpec('n11', 'n23', 11, 15, 1.1),
  _EdgeSpec('n4', 'n17', 12, 15, 1),
];

final class _TemporalNode(final _NodeSpec spec) extends SimulationNode;

final class _TemporalLink(
  super.source,
  super.target, {
  required final double weight,
}) extends SimulationLink<_TemporalNode>;

String _stepLabel(int step) => '${(8 + step).toString().padLeft(2, '0')}:00';

/// Computes a settled static snapshot for the thumbnail with no live timer.
(List<_TemporalNode>, List<_TemporalLink>) _computeStaticSnapshot(int step) {
  final nodes = <String, _TemporalNode>{};
  for (final s in _nodeSpecs) {
    if (step >= s.startStep && step <= s.endStep) {
      nodes[s.id] = _TemporalNode(s);
    }
  }
  final links = <_TemporalLink>[];
  for (final e in _edgeSpecs) {
    if (step >= e.startStep && step <= e.endStep) {
      final a = nodes[e.sourceId];
      final b = nodes[e.targetId];
      if (a != null && b != null) {
        links.add(_TemporalLink(a, b, weight: e.weight));
      }
    }
  }
  final nodeList = nodes.values.toList();
  // Deterministic phyllotaxis seed + synchronous Verlet relaxation so the
  // static thumbnail never schedules a d3-timer frame callback.
  final golden = math.pi * (3 - math.sqrt(5));
  for (var i = 0; i < nodeList.length; i++) {
    final r = 12.0 * math.sqrt(i + 0.5);
    final a = i * golden;
    nodeList[i]
      ..x = r * math.cos(a)
      ..y = r * math.sin(a)
      ..vx = 0
      ..vy = 0;
  }
  for (var iter = 0; iter < 120; iter++) {
    final alpha = math.pow(0.97, iter).toDouble();
    for (var i = 0; i < nodeList.length; i++) {
      final ni = nodeList[i];
      for (var j = i + 1; j < nodeList.length; j++) {
        final nj = nodeList[j];
        final dx = nj.x - ni.x;
        final dy = nj.y - ni.y;
        final d2 = math.max<double>(4, dx * dx + dy * dy);
        final f = (-110 * alpha) / d2;
        ni
          ..vx += dx * f
          ..vy += dy * f;
        nj
          ..vx -= dx * f
          ..vy -= dy * f;
      }
    }
    for (final link in links) {
      final s = link.source;
      final t = link.target;
      final dx = t.x - s.x;
      final dy = t.y - s.y;
      final d = math.max<double>(1, math.sqrt(dx * dx + dy * dy));
      final pull = ((d - 28) / d) * 0.14 * alpha;
      s
        ..vx += dx * pull
        ..vy += dy * pull;
      t
        ..vx -= dx * pull
        ..vy -= dy * pull;
    }
    for (final n in nodeList) {
      n
        ..vx = (n.vx - n.x * 0.04 * alpha) * 0.6
        ..vy = (n.vy - n.y * 0.04 * alpha) * 0.6;
      n
        ..x += n.vx
        ..y += n.vy;
    }
  }
  return (nodeList, links);
}

/// Static miniature thumbnail for the Temporal Force-Directed Graph card.
class const TemporalForceDirectedGraphThumbnail({super.key})
    extends StatelessWidget {
  /// Creates a [TemporalForceDirectedGraphThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _TemporalGraphThumbnailPainter(colorScheme: scheme),
    );
  }
}

class _TemporalGraphThumbnailPainter({required final ColorScheme colorScheme})
    extends CustomPainter {
  static final List<Color> _palette = schemeTableau10.toUiColors();
  static final (List<_TemporalNode>, List<_TemporalLink>) _snapshot =
      _computeStaticSnapshot(11);

  @override
  void paint(Canvas canvas, Size size) {
    final (nodes, links) = _snapshot;
    if (nodes.isEmpty) return;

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

    const pad = 12.0;
    final spanX = math.max<double>(1, maxX - minX);
    final spanY = math.max<double>(1, maxY - minY);
    final scale = math.min(
      (size.width - pad * 2) / spanX,
      (size.height - pad * 2) / spanY,
    );
    final cx = (minX + maxX) * 0.5;
    final cy = (minY + maxY) * 0.5;

    Offset project(_TemporalNode n) => Offset(
      size.width * 0.5 + (n.x - cx) * scale,
      size.height * 0.5 + (n.y - cy) * scale,
    );

    final edgePaint = Paint()
      ..color = colorScheme.outlineVariant.withValues(alpha: 0.7)
      ..strokeWidth = 1;
    for (final l in links) {
      canvas.drawLine(project(l.source), project(l.target), edgePaint);
    }

    final fillPaint = Paint()..style = PaintingStyle.fill;
    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = colorScheme.surface;
    for (final n in nodes) {
      final pt = project(n);
      fillPaint.color = _palette[n.spec.group % _palette.length];
      canvas
        ..drawCircle(pt, 4.2, fillPaint)
        ..drawCircle(pt, 4.2, strokePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _TemporalGraphThumbnailPainter oldDelegate) =>
      colorScheme != oldDelegate.colorScheme;
}

/// Interactive Temporal Force-Directed Graph visualization
/// (`@d3/temporal-force-directed-graph`).
class const TemporalForceDirectedGraphPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [TemporalForceDirectedGraphPage].
  this;

  @override
  State<TemporalForceDirectedGraphPage> createState() =>
      _TemporalForceDirectedGraphPageState();
}

class _TemporalForceDirectedGraphPageState()
    extends State<TemporalForceDirectedGraphPage>
    with SingleTickerProviderStateMixin {
  late final ForceSimulation<_TemporalNode> _simulation;
  late final ForceLink<_TemporalNode, _TemporalLink> _linkForce;
  late final ForceSimulationNotifier<_TemporalNode> _simNotifier;
  late final AnimationController _stepController;

  final Map<String, _TemporalNode> _nodePool = {};
  final ValueNotifier<String?> _hoveredId = ValueNotifier<String?>(null);

  List<_TemporalNode> _activeNodes = const [];
  List<_TemporalLink> _activeLinks = const [];
  int _step = 0;
  bool _playing = true;

  static final List<Color> _palette = schemeTableau10.toUiColors();

  @override
  void initState() {
    super.initState();
    for (final spec in _nodeSpecs) {
      _nodePool[spec.id] = _TemporalNode(spec);
    }

    _linkForce = forceLink<_TemporalNode, _TemporalLink>()..distanceConst(52);
    _simulation = forceSimulation<_TemporalNode>()
      ..force('charge', forceManyBody<_TemporalNode>()..strengthConst(-220))
      ..force('link', _linkForce)
      ..force('x', forceX<_TemporalNode>()..strengthConst(0.08))
      ..force('y', forceY<_TemporalNode>()..strengthConst(0.08));
    _simNotifier = ForceSimulationNotifier<_TemporalNode>(_simulation);

    _applyStep(0, reheat: 1);

    _stepController =
        AnimationController(
            vsync: this,
            duration: const Duration(milliseconds: 1100),
          )
          ..addStatusListener((status) {
            if (status == AnimationStatus.completed && _playing) {
              final next = (_step + 1) % _timeStepCount;
              setState(() => _applyStep(next));
              _stepController.forward(from: 0);
            }
          })
          ..forward();
  }

  void _applyStep(int step, {double reheat = 0.7}) {
    _step = step;
    final nextNodes = <_TemporalNode>[];
    final activeSet = <String, _TemporalNode>{};

    for (final spec in _nodeSpecs) {
      if (step >= spec.startStep && step <= spec.endStep) {
        final node = _nodePool[spec.id]!;
        nextNodes.add(node);
        activeSet[spec.id] = node;
      }
    }

    final nextLinks = <_TemporalLink>[];
    for (final edge in _edgeSpecs) {
      if (step >= edge.startStep && step <= edge.endStep) {
        final src = activeSet[edge.sourceId];
        final dst = activeSet[edge.targetId];
        if (src != null && dst != null) {
          nextLinks.add(_TemporalLink(src, dst, weight: edge.weight));
        }
      }
    }

    _activeNodes = nextNodes;
    _activeLinks = nextLinks;

    if (_hoveredId.value != null && !activeSet.containsKey(_hoveredId.value)) {
      _hoveredId.value = null;
    }

    _simulation.nodes = nextNodes;
    _linkForce.links = nextLinks;
    _simulation
      ..alpha = reheat
      ..restart();
  }

  void _togglePlay() {
    if (_playing) {
      _stepController.stop();
      setState(() => _playing = false);
    } else {
      _stepController.forward(from: 0);
      setState(() => _playing = true);
    }
  }

  void _setStep(int step) {
    _stepController.stop();
    setState(() {
      _playing = false;
      _applyStep(step);
    });
  }

  @override
  void dispose() {
    _stepController.dispose();
    _simNotifier.dispose();
    _simulation.stop();
    _hoveredId.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 500,
      controls: Wrap(
        spacing: 12,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          FilledButton.icon(
            onPressed: _togglePlay,
            icon: Icon(_playing ? Icons.pause : Icons.play_arrow, size: 18),
            label: Text(_playing ? 'Pause' : 'Play'),
          ),
          OutlinedButton.icon(
            onPressed: () {
              setState(() => _applyStep(0, reheat: 1));
              if (_playing) _stepController.forward(from: 0);
            },
            icon: const Icon(Icons.replay, size: 16),
            label: const Text('Reset'),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Window',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(
                width: 180,
                child: Slider(
                  value: _step.toDouble(),
                  max: (_timeStepCount - 1).toDouble(),
                  divisions: _timeStepCount - 1,
                  label: _stepLabel(_step),
                  onChanged: (v) => _setStep(v.round()),
                ),
              ),
              Text(
                _stepLabel(_step),
                style: theme.textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          for (var i = 0; i < _groupNames.length; i++)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: _palette[i % _palette.length],
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  _groupNames[i],
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
        ],
      ),
      readout: ValueListenableBuilder<String?>(
        valueListenable: _hoveredId,
        builder: (context, hoveredId, _) {
          if (hoveredId == null) {
            return Text(
              'Window ${_stepLabel(_step)} · '
              '${_activeNodes.length} active nodes · '
              '${_activeLinks.length} edges · '
              'Hover or tap any node to highlight its neighborhood.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
                fontFamily: 'monospace',
              ),
            );
          }
          final node = _nodePool[hoveredId];
          if (node == null) return const SizedBox.shrink();
          var degree = 0;
          for (final l in _activeLinks) {
            if (l.source.spec.id == hoveredId ||
                l.target.spec.id == hoveredId) {
              degree++;
            }
          }
          return Wrap(
            spacing: 12,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                node.spec.label,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                _groupNames[node.spec.group],
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              Text(
                'degree $degree · active '
                '${_stepLabel(node.spec.startStep)}–'
                '${_stepLabel(node.spec.endStep)}',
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
          final cx = size.width * 0.5;
          final cy = size.height * 0.5;

          void hitTest(Offset local) {
            _TemporalNode? best;
            var bestDist2 = 22.0 * 22.0;
            for (final n in _activeNodes) {
              final dx = (cx + n.x) - local.dx;
              final dy = (cy + n.y) - local.dy;
              final d2 = dx * dx + dy * dy;
              if (d2 < bestDist2) {
                bestDist2 = d2;
                best = n;
              }
            }
            _hoveredId.value = best?.spec.id;
          }

          return MouseRegion(
            onHover: (e) => hitTest(e.localPosition),
            onExit: (_) => _hoveredId.value = null,
            child: GestureDetector(
              onTapDown: (d) => hitTest(d.localPosition),
              child: CustomPaint(
                size: size,
                painter: _TemporalGraphPainter(
                  nodes: _activeNodes,
                  links: _activeLinks,
                  step: _step,
                  hoveredId: _hoveredId,
                  simNotifier: _simNotifier,
                  colorScheme: scheme,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_force_port (forceSimulation, forceLink, '
          'forceManyBody, forceX, forceY, ForceSimulationNotifier) and '
          'flutter_d3_scale_chromatic_port (schemeTableau10). Existing nodes '
          'keep their position and velocity across time steps while entering '
          'nodes join smoothly.',
    );
  }
}

class _TemporalGraphPainter({
  required final List<_TemporalNode> nodes,
  required final List<_TemporalLink> links,
  required final int step,
  required final ValueNotifier<String?> hoveredId,
  required final ForceSimulationNotifier<_TemporalNode> simNotifier,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  this : super(repaint: Listenable.merge([simNotifier, hoveredId]));

  static final List<Color> _palette = schemeTableau10.toUiColors();

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width * 0.5;
    final cy = size.height * 0.5;
    final hovered = hoveredId.value;

    final neighbors = <String>{};
    if (hovered != null) {
      neighbors.add(hovered);
      for (final l in links) {
        if (l.source.spec.id == hovered) neighbors.add(l.target.spec.id);
        if (l.target.spec.id == hovered) neighbors.add(l.source.spec.id);
      }
    }

    // Subtle concentric guide rings.
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = colorScheme.outlineVariant.withValues(alpha: 0.25);
    for (final r in const [80.0, 150.0, 220.0]) {
      canvas.drawCircle(Offset(cx, cy), r, ringPaint);
    }

    // Draw edges.
    final edgePaint = Paint()..strokeCap = StrokeCap.round;
    for (final l in links) {
      final p0 = Offset(cx + l.source.x, cy + l.source.y);
      final p1 = Offset(cx + l.target.x, cy + l.target.y);
      final incident =
          hovered != null &&
          (l.source.spec.id == hovered || l.target.spec.id == hovered);
      edgePaint
        ..color = incident
            ? colorScheme.primary.withValues(alpha: 0.85)
            : colorScheme.outlineVariant.withValues(
                alpha: hovered != null ? 0.22 : 0.65,
              )
        ..strokeWidth = incident ? 2.4 : 1.0 + l.weight * 0.6;
      canvas.drawLine(p0, p1, edgePaint);
    }

    // Draw nodes and labels.
    final fillPaint = Paint()..style = PaintingStyle.fill;
    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    for (final n in nodes) {
      final pt = Offset(cx + n.x, cy + n.y);
      final base = _palette[n.spec.group % _palette.length];
      final isHovered = n.spec.id == hovered;
      final isHighlighted = hovered == null || neighbors.contains(n.spec.id);
      final isFresh = n.spec.startStep == step;
      final radius = isHovered ? 11.0 : (isFresh ? 9.5 : 8.0);

      if (isFresh) {
        canvas.drawCircle(
          pt,
          radius + 5,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6
            ..color = base.withValues(alpha: 0.45),
        );
      }

      fillPaint.color = isHighlighted ? base : base.withValues(alpha: 0.28);
      borderPaint.color = isHovered
          ? colorScheme.onSurface
          : colorScheme.surface;
      canvas
        ..drawCircle(pt, radius, fillPaint)
        ..drawCircle(pt, radius, borderPaint);

      if (isHighlighted) {
        final tp = TextPainter(
          text: TextSpan(
            text: n.spec.label,
            style: TextStyle(
              color: colorScheme.onSurface.withValues(
                alpha: isHovered ? 1.0 : 0.82,
              ),
              fontSize: isHovered ? 11.5 : 10.0,
              fontWeight: isHovered ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(pt.dx - tp.width * 0.5, pt.dy + radius + 3));
      }
    }

    // Time window watermark in bottom-right corner.
    final stamp = TextPainter(
      text: TextSpan(
        text: _stepLabel(step),
        style: TextStyle(
          color: colorScheme.onSurface.withValues(alpha: 0.14),
          fontSize: 48,
          fontWeight: FontWeight.w900,
          fontFamily: 'monospace',
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    stamp.paint(
      canvas,
      Offset(size.width - stamp.width - 20, size.height - stamp.height - 14),
    );
  }

  @override
  bool shouldRepaint(covariant _TemporalGraphPainter oldDelegate) =>
      nodes != oldDelegate.nodes ||
      links != oldDelegate.links ||
      step != oldDelegate.step ||
      colorScheme != oldDelegate.colorScheme;
}
