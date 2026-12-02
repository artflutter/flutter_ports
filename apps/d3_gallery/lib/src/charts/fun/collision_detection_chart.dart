// Original code, not ported from D3: Collision detection (@d3/collision-detection/2).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_force_port/flutter_d3_force_port.dart' as d3f;
import 'package:flutter_d3_random_port/flutter_d3_random_port.dart';
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:flutter_d3_timer_port/flutter_d3_timer_port.dart' as d3t;
import 'package:material_ui/material_ui.dart';

const int _particleCount = 180;
const double _repellerBaseRadius = 56;
const double _goldenAngle = 2.399963229728653;

final List<Color> _collisionPalette = schemeTableau10.toUiColors();

final class _CollisionNode(
  final double baseRadius,
  final int group, {
  final bool isRepeller = false,
}) extends d3f.SimulationNode;

List<_CollisionNode> _buildCollisionNodes(double radiusScale) {
  final rng = randomLcg(0.421337);
  final nodes = <_CollisionNode>[
    _CollisionNode(_repellerBaseRadius, 0, isRepeller: true)
      ..x = 0
      ..y = 0
      ..fx = 0
      ..fy = 0,
  ];
  for (var i = 0; i < _particleCount; i++) {
    final t = rng();
    final baseR = 4.5 + math.pow(t, 2.2) * 14.5;
    final theta = i * _goldenAngle;
    final dist = 16 + math.sqrt(i + 1) * 12.5 * radiusScale;
    final node = _CollisionNode(baseR, i % _collisionPalette.length)
      ..x = math.cos(theta) * dist
      ..y = math.sin(theta) * dist
      ..vx = 0
      ..vy = 0;
    nodes.add(node);
  }
  return nodes;
}

final List<({double nx, double ny, double nr, int group})> _thumbCircles = () {
  final rng = randomLcg(0.618033);
  const count = 78;
  final out = <({double nx, double ny, double nr, int group})>[];
  for (var i = 0; i < count; i++) {
    final t = rng();
    final nr = 0.022 + math.pow(t, 2.0) * 0.042;
    final dist = 0.06 + math.sqrt((i + 0.5) / count) * 0.40;
    final theta = i * _goldenAngle;
    out.add((
      nx: 0.5 + math.cos(theta) * dist,
      ny: 0.5 + math.sin(theta) * dist,
      nr: nr,
      group: i % _collisionPalette.length,
    ));
  }
  return out;
}();

/// Static miniature thumbnail for the Collision Detection gallery card.
class const CollisionDetectionThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [CollisionDetectionThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _CollisionThumbnailPainter(
        colorScheme: Theme.of(context).colorScheme,
        devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
      ),
    );
  }
}

class _CollisionThumbnailPainter({
  required final ColorScheme colorScheme,
  required final double devicePixelRatio,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final side = math.min(size.width, size.height);
    final ox = (size.width - side) * 0.5;
    final oy = (size.height - side) * 0.5;
    final fill = Paint()..style = PaintingStyle.fill;
    // A hairline is the cheapest stroke on the web renderer; the alpha keeps
    // the ink of the old 0.9 logical px outline.
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0
      ..color = colorScheme.surfaceContainerLowest.withValues(
        alpha: (0.8 * 0.9 * devicePixelRatio).clamp(0.0, 1.0),
      );

    for (final c in _thumbCircles) {
      final center = Offset(ox + c.nx * side, oy + c.ny * side);
      final r = c.nr * side;
      fill.color = _collisionPalette[c.group];
      canvas
        ..drawCircle(center, r, fill)
        ..drawCircle(center, r, stroke);
    }
  }

  @override
  bool shouldRepaint(covariant _CollisionThumbnailPainter oldDelegate) =>
      colorScheme != oldDelegate.colorScheme ||
      devicePixelRatio != oldDelegate.devicePixelRatio;
}

/// Interactive collision detection cluster (`@d3/collision-detection/2`).
class const CollisionDetectionPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [CollisionDetectionPage].
  this;

  @override
  State<CollisionDetectionPage> createState() => _CollisionDetectionPageState();
}

class _CollisionDetectionPageState()
    extends State<CollisionDetectionPage>
    with SingleTickerProviderStateMixin {
  late final d3t.FlutterTimerClock _clock = d3t.FlutterTimerClock(this);
  d3t.TimerClock? _previousClock;
  bool _tickerActive = false;

  double _radiusScale = 1;
  bool _playing = true;
  bool _pointerActive = false;

  late final List<_CollisionNode> _nodes = _buildCollisionNodes(_radiusScale);
  d3f.ForceSimulation<_CollisionNode>? _simulation;
  d3f.ForceSimulationNotifier<_CollisionNode>? _notifier;
  d3f.ForceCollide<_CollisionNode>? _collideForce;

  final ValueNotifier<Offset?> _pointerPos = ValueNotifier<Offset?>(null);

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
      } else if (_playing) {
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

  double _nodeRadius(_CollisionNode n, int index, List<_CollisionNode> nodes) {
    if (n.isRepeller) {
      return _pointerActive ? n.baseRadius * _radiusScale : 0;
    }
    return n.baseRadius * _radiusScale + 1.2;
  }

  void _initSimulation() {
    final collide = d3f.ForceCollide<_CollisionNode>(_nodeRadius)
      ..strength = 0.9
      ..iterations = 3;
    _collideForce = collide;

    final sim = d3f.forceSimulation<_CollisionNode>(_nodes)
      ..alphaTarget = 0.28
      ..velocityDecay = 0.14
      ..force('x', d3f.forceX<_CollisionNode>()..strengthConst(0.018))
      ..force('y', d3f.forceY<_CollisionNode>()..strengthConst(0.018))
      ..force('collide', collide);

    _simulation = sim;
    _notifier = d3f.ForceSimulationNotifier<_CollisionNode>(
      sim,
      name: 'collision',
    );
    if (!_playing) {
      sim.stop();
    }
  }

  void _updateCollideRadii() {
    _collideForce?.radius = _nodeRadius;
  }

  void _togglePlay() {
    setState(() => _playing = !_playing);
    if (_playing) {
      _simulation
        ?..alpha = 0.5
        ..alphaTarget = 0.28
        ..restart();
    } else {
      _simulation?.stop();
    }
  }

  void _scatterReset() {
    final rng = math.Random();
    for (final n in _nodes) {
      if (n.isRepeller) continue;
      final angle = rng.nextDouble() * math.pi * 2;
      final dist = 80 + rng.nextDouble() * 170;
      n
        ..x = math.cos(angle) * dist
        ..y = math.sin(angle) * dist
        ..vx = math.cos(angle) * 4.5
        ..vy = math.sin(angle) * 4.5;
    }
    if (!_playing) {
      setState(() => _playing = true);
    }
    _simulation
      ?..alpha = 0.9
      ..alphaTarget = 0.28
      ..restart();
  }

  void _movePointer(Offset local, Size size) {
    final rel = Offset(local.dx - size.width / 2, local.dy - size.height / 2);
    _nodes.first
      ..fx = rel.dx
      ..fy = rel.dy;
    if (!_pointerActive) {
      _pointerActive = true;
      _updateCollideRadii();
    }
    _pointerPos.value = rel;
    if (_playing) {
      _simulation
        ?..alphaTarget = 0.32
        ..restart();
    }
  }

  void _clearPointer() {
    if (!_pointerActive) return;
    _pointerActive = false;
    _nodes.first
      ..fx = 0
      ..fy = 0;
    _updateCollideRadii();
    _pointerPos.value = null;
  }

  @override
  void dispose() {
    _notifier?.dispose();
    _simulation?.stop();
    if (_previousClock case final prev?) {
      d3t.setTimerClock(prev);
      _previousClock = null;
    }
    _clock.dispose();
    _pointerPos.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 480,
      controls: Wrap(
        spacing: 10,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          FilledButton.icon(
            onPressed: _togglePlay,
            icon: Icon(_playing ? Icons.pause : Icons.play_arrow, size: 18),
            label: Text(_playing ? 'Pause' : 'Resume'),
          ),
          FilledButton.tonalIcon(
            onPressed: _scatterReset,
            icon: const Icon(Icons.scatter_plot, size: 17),
            label: const Text('Scatter Reset'),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Radius',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(
                width: 136,
                child: Slider(
                  value: _radiusScale,
                  min: 0.6,
                  max: 1.5,
                  divisions: 18,
                  onChanged: (v) {
                    setState(() => _radiusScale = v);
                    _updateCollideRadii();
                    if (_playing) {
                      _simulation
                        ?..alpha = 0.55
                        ..restart();
                    }
                  },
                ),
              ),
              Text(
                '${_radiusScale.toStringAsFixed(2)}×',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontFamily: 'monospace',
                ),
              ),
            ],
          ),
        ],
      ),
      readout: ValueListenableBuilder<Offset?>(
        valueListenable: _pointerPos,
        builder: (context, pos, _) {
          final status = _playing ? 'Live' : 'Paused';
          final pointerText = pos == null
              ? 'Move or drag pointer across the cluster to part spheres'
              : 'Repeller (${pos.dx.round()}, ${pos.dy.round()}) · '
                    'R = ${(_repellerBaseRadius * _radiusScale).round()} px';
          return Wrap(
            spacing: 12,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '$_particleCount spheres · $status',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                pointerText,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontFamily: pos == null ? null : 'monospace',
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          );
        },
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          return MouseRegion(
            cursor: SystemMouseCursors.move,
            onHover: (e) => _movePointer(e.localPosition, size),
            onExit: (_) => _clearPointer(),
            child: GestureDetector(
              onPanStart: (d) => _movePointer(d.localPosition, size),
              onPanUpdate: (d) => _movePointer(d.localPosition, size),
              onPanEnd: (_) => _clearPointer(),
              onTapDown: (d) => _movePointer(d.localPosition, size),
              child: CustomPaint(
                size: size,
                painter: _CollisionPainter(
                  nodes: _nodes,
                  radiusScale: _radiusScale,
                  pointerPos: _pointerPos,
                  repaint: Listenable.merge([?_notifier, _pointerPos]),
                  colorScheme: scheme,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_force_port (forceSimulation, ForceCollide, '
          'forceX, forceY, ForceSimulationNotifier), flutter_d3_timer_port '
          '(FlutterTimerClock), flutter_d3_random_port, and '
          'flutter_d3_scale_chromatic_port (schemeTableau10).',
    );
  }
}

class _CollisionPainter({
  required final List<_CollisionNode> nodes,
  required final double radiusScale,
  required final ValueNotifier<Offset?> pointerPos,
  required final Listenable repaint,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  this : super(repaint: repaint);

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;

    canvas
      ..save()
      ..translate(cx, cy);

    final fillPaint = Paint()..style = PaintingStyle.fill;
    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..color = colorScheme.surfaceContainerLowest.withValues(alpha: 0.72);

    for (final node in nodes) {
      if (node.isRepeller) continue;
      if (node.x.isNaN || node.y.isNaN) continue;
      final r = node.baseRadius * radiusScale;
      final center = Offset(node.x, node.y);
      fillPaint.color = _collisionPalette[node.group];
      canvas
        ..drawCircle(center, r, fillPaint)
        ..drawCircle(center, r, strokePaint);
    }

    if (pointerPos.value case final p?) {
      final repR = _repellerBaseRadius * radiusScale;
      canvas
        ..drawCircle(
          p,
          repR,
          Paint()
            ..color = colorScheme.primary.withValues(alpha: 0.08)
            ..style = PaintingStyle.fill,
        )
        ..drawCircle(
          p,
          repR,
          Paint()
            ..color = colorScheme.primary.withValues(alpha: 0.45)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        );
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CollisionPainter oldDelegate) =>
      radiusScale != oldDelegate.radiusScale ||
      colorScheme != oldDelegate.colorScheme ||
      nodes != oldDelegate.nodes;
}
