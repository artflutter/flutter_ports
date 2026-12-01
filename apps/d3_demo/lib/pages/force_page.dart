// Original code, not ported from D3: interactive d3-force physics playground.

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter_d3_force_port/flutter_d3_force_port.dart' as d3;
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart'
    as chromatic;
import 'package:flutter_d3_timer_port/flutter_d3_timer_port.dart' as timer;
import 'package:material_ui/material_ui.dart';

/// A node of the playground: its group and its radius in simulation units.
final class ForceDemoNode(
  /// The group of the node: its cluster, bubble group or ring.
  final int group,

  /// The radius of the node in simulation units.
  final double radius,
) extends d3.SimulationNode {
  /// Creates a node of [group] with [radius].
  this;
}

/// The three layouts of the playground.
enum ForcePreset(
  /// The short label of the preset switch.
  final String label,

  /// The name of the layout.
  final String title,
) {
  /// Linked clusters: link, many-body, center and collide forces.
  graph('Graph', 'Force-Directed Graph'),

  /// Bubbles of several sizes: x, y and collide forces, a weak charge.
  bubbles('Bubbles', 'Clustered Bubbles'),

  /// Three rings: radial and collide forces, a weak charge.
  orbit('Orbit', 'Radial Orbit'),
}

/// The extent of the simulation that the canvas shows, in simulation units.
const double _world = 440;

/// The model of the playground: the simulation, its nodes and its options.
///
/// The simulation ticks on the d3-timer clock that the page installs. Each
/// tick changes only [frame], which repaints the canvas, and, at most once in
/// six ticks, [readout]: no widget rebuilds at a tick.
final class ForceDemoController() {
  /// Creates a stopped model; [start] makes the simulation.
  this;

  /// The current layout.
  ForcePreset preset = ForcePreset.graph;

  /// The strength of the many-body force.
  double charge = -40;

  /// The distance of the link force.
  double distance = 30;

  /// The factor of the collision radius of each node.
  double radiusScale = 1;

  /// The nodes of the current layout.
  List<ForceDemoNode> nodes = const [];

  /// The links of the current layout.
  List<d3.SimulationLink<ForceDemoNode>> links = const [];

  /// The ARGB color of each node, by index.
  Int32List colors = Int32List(0);

  /// The nodes that a pointer pins now.
  final List<ForceDemoNode> pinned = [];

  /// The number of ticks since the start.
  int ticks = 0;

  /// The repaint signal of the canvas: one change for each tick.
  final ValueNotifier<int> frame = ValueNotifier<int>(0);

  /// The signal of the readout, at most once in six ticks.
  final ValueNotifier<int> readout = ValueNotifier<int>(0);

  d3.ForceSimulation<ForceDemoNode>? _simulation;
  d3.ForceManyBody<ForceDemoNode>? _charge;
  d3.ForceLink<ForceDemoNode, d3.SimulationLink<ForceDemoNode>>? _link;
  d3.ForceCollide<ForceDemoNode>? _collide;
  bool _active = false;

  /// The simulation, after the first [start].
  d3.ForceSimulation<ForceDemoNode>? get simulation => _simulation;

  /// The scale from simulation units to canvas pixels.
  static double scaleFor(Size size) =>
      math.min(size.width, size.height) / _world;

  /// The canvas position of [node] on a canvas of [size].
  static Offset toCanvas(d3.SimulationNode node, Size size) {
    final s = scaleFor(size);
    return Offset(size.width / 2 + node.x * s, size.height / 2 + node.y * s);
  }

  /// Makes the simulation on the installed timer clock at the first call,
  /// then runs it.
  void start() {
    _active = true;
    if (_simulation == null) {
      _simulation = d3.forceSimulation<ForceDemoNode>()
        ..on('tick.demo', _onTick)
        ..on('end.demo', _onEnd);
      _configure();
    } else {
      _simulation!.restart();
    }
  }

  /// Stops the simulation.
  void stop() {
    _active = false;
    _simulation?.stop();
    readout.value++;
  }

  void _onTick(d3.ForceSimulation<ForceDemoNode> simulation) {
    frame.value = ++ticks;
    if (ticks % 6 == 0) readout.value++;
  }

  void _onEnd(d3.ForceSimulation<ForceDemoNode> simulation) => readout.value++;

  /// Switches to [value] and starts its layout from the spiral.
  void selectPreset(ForcePreset value) {
    preset = value;
    charge = switch (value) {
      ForcePreset.graph => -40,
      ForcePreset.bubbles => -3,
      ForcePreset.orbit => -8,
    };
    _configure();
  }

  double _collideRadius(ForceDemoNode node, int i, List<ForceDemoNode> nodes) =>
      node.radius * radiusScale + 1;

  void _configure() {
    final simulation = _simulation;
    if (simulation == null) return;
    pinned.clear();
    for (final name in const ['link', 'charge', 'center', 'collide']) {
      simulation.force(name, null);
    }
    for (final name in const ['x', 'y', 'radial']) {
      simulation.force(name, null);
    }
    final random = d3.forceLcg();
    final palette = chromatic.schemeTableau10.toUiColors();
    final nodes = <ForceDemoNode>[];
    final links = <d3.SimulationLink<ForceDemoNode>>[];
    final colors = <int>[];
    switch (preset) {
      case ForcePreset.graph:
        for (var g = 0; g < 8; ++g) {
          for (var k = 0; k < 15; ++k) {
            nodes.add(ForceDemoNode(g, 4.5));
            colors.add(palette[g].toARGB32());
            if (k > 0) {
              final i = g * 15 + k;
              links.add(
                d3.SimulationLink(
                  nodes[i],
                  nodes[g * 15 + (random() * k).floor()],
                ),
              );
            }
          }
        }
        for (var k = 0; k < 14; ++k) {
          final g = (random() * 8).floor();
          final h = (g + 1 + (random() * 7).floor()) % 8;
          links.add(
            d3.SimulationLink(
              nodes[g * 15 + (random() * 15).floor()],
              nodes[h * 15 + (random() * 15).floor()],
            ),
          );
        }
      case ForcePreset.bubbles:
        for (var i = 0; i < 200; ++i) {
          final g = i % 6;
          final r = random();
          nodes.add(ForceDemoNode(g, 3 + r * r * 13));
          colors.add(palette[g].toARGB32());
        }
      case ForcePreset.orbit:
        const counts = [30, 50, 70];
        for (var ring = 0; ring < 3; ++ring) {
          for (var k = 0; k < counts[ring]; ++k) {
            nodes.add(ForceDemoNode(ring, 4.5));
            colors.add(palette[ring * 3 + k % 3].toARGB32());
          }
        }
    }
    this.nodes = nodes;
    this.links = links;
    this.colors = Int32List.fromList(colors);
    simulation.nodes = nodes;

    final charge = _charge = d3.forceManyBody<ForceDemoNode>()
      ..strengthConst(this.charge);
    final collide = _collide = d3.ForceCollide<ForceDemoNode>(_collideRadius);
    simulation
      ..force('charge', charge)
      ..force('collide', collide);
    _link = null;
    switch (preset) {
      case ForcePreset.graph:
        final link = _link =
            d3.forceLink<ForceDemoNode, d3.SimulationLink<ForceDemoNode>>(links)
              ..distanceConst(distance);
        simulation
          ..force('link', link)
          ..force('center', d3.forceCenter<ForceDemoNode>());
      case ForcePreset.bubbles:
        final cx = [
          for (var g = 0; g < 6; ++g) 130 * math.cos(g * math.pi / 3),
        ];
        final cy = [
          for (var g = 0; g < 6; ++g) 130 * math.sin(g * math.pi / 3),
        ];
        collide.iterations = 2;
        simulation
          ..force(
            'x',
            d3.ForceX<ForceDemoNode>((d, _, _) => cx[d.group])
              ..strengthConst(0.09),
          )
          ..force(
            'y',
            d3.ForceY<ForceDemoNode>((d, _, _) => cy[d.group])
              ..strengthConst(0.09),
          );
      case ForcePreset.orbit:
        const rings = [60.0, 120.0, 185.0];
        simulation.force(
          'radial',
          d3.ForceRadial<ForceDemoNode>((d, _, _) => rings[d.group])
            ..strengthConst(0.5),
        );
    }
    simulation
      ..alphaTarget = 0
      ..alpha = 1;
    if (_active) {
      simulation.restart();
    } else {
      simulation.stop();
    }
    frame.value++;
    readout.value++;
  }

  void _reheat() {
    final simulation = _simulation;
    if (simulation == null) return;
    if (simulation.alpha < 0.3) simulation.alpha = 0.3;
    if (_active) simulation.restart();
  }

  /// Sets the strength of the many-body force and reheats.
  void setCharge(double value) {
    charge = value;
    _charge?.strengthConst(value);
    _reheat();
  }

  /// Sets the link distance and reheats.
  void setDistance(double value) {
    distance = value;
    _link?.distanceConst(value);
    _reheat();
  }

  /// Sets the factor of the collision radius and reheats.
  void setRadiusScale(double value) {
    radiusScale = value;
    _collide?.radius = _collideRadius;
    _reheat();
  }

  /// Reheats the simulation fully: `alpha = 1` and restart.
  void reheat() {
    final simulation = _simulation;
    if (simulation == null) return;
    simulation
      ..alpha = 1
      ..restart();
    readout.value++;
  }

  /// The node nearest to the canvas point [local] within 24 pixels.
  ForceDemoNode? hit(Offset local, Size size) {
    final s = scaleFor(size);
    return _simulation?.find(
      (local.dx - size.width / 2) / s,
      (local.dy - size.height / 2) / s,
      24 / s,
    );
  }

  /// Fixes [node] at its position and keeps the simulation warm.
  void pin(ForceDemoNode node) {
    node
      ..fx = node.x
      ..fy = node.y;
    pinned.add(node);
    _simulation
      ?..alphaTarget = 0.3
      ..restart();
  }

  /// Moves the fixed position of [node] by `(dx, dy)` simulation units.
  void movePin(ForceDemoNode node, double dx, double dy) {
    node
      ..fx = node.fx! + dx
      ..fy = node.fy! + dy;
  }

  /// Frees [node]; the simulation cools when no node is pinned.
  void release(ForceDemoNode node) {
    if (!pinned.remove(node)) return;
    node
      ..fx = null
      ..fy = null;
    if (pinned.isEmpty) _simulation?.alphaTarget = 0;
  }

  /// Stops the simulation and releases the notifiers.
  void dispose() {
    _simulation
      ?..stop()
      ..onRemove('.demo');
    frame.dispose();
    readout.dispose();
  }
}

/// A time source of the page clock: the [timer.AsyncTimerClock] time plus
/// [epoch], so that `timer.now()` tells whether the page clock is installed.
final class _EpochClock() implements timer.TimerClock {
  /// The offset of the page clock: no other clock of the app reaches it.
  static const double epoch = 1000000000000;

  final timer.AsyncTimerClock _source = timer.AsyncTimerClock();

  @override
  double now() => epoch + _source.now();

  @override
  timer.TimerHandle requestFrame(void Function() callback) =>
      _source.requestFrame(callback);

  @override
  timer.TimerHandle schedule(double delay, void Function() callback) =>
      _source.schedule(delay, callback);

  @override
  timer.TimerHandle repeat(double delay, void Function() callback) =>
      _source.repeat(delay, callback);
}

/// The d3-force playground: three layouts, sliders, reheat and pinning.
class const ForceDemoPage({
  /// The model of the page, for the tests; the page makes one when null.
  final ForceDemoController? controller,
  super.key,
}) extends StatefulWidget {
  /// Creates the playground.
  this;

  @override
  State<ForceDemoPage> createState() => _ForceDemoPageState();
}

class _ForceDemoPageState()
    extends State<ForceDemoPage>
    with SingleTickerProviderStateMixin {
  late final ForceDemoController _model =
      widget.controller ?? ForceDemoController();
  late final _clock = timer.FlutterTimerClock(this, timeSource: _EpochClock());
  late final ui.Image _sprite = _circleSprite();
  late final _painter = _ForcePainter(_model, _sprite);
  late final Map<Type, GestureRecognizerFactory> _gestures = {
    _NodeDragRecognizer:
        GestureRecognizerFactoryWithHandlers<_NodeDragRecognizer>(
          () => _NodeDragRecognizer(_hits),
          (recognizer) => recognizer.onStart = _startDrag,
        ),
  };
  timer.TimerClock? _previous;
  bool _active = false;
  Size _canvasSize = Size.zero;
  ForceDemoNode? _candidate;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scheme = Theme.of(context).colorScheme;
    _painter
      ..linkColor = scheme.outline.withValues(alpha: 0.45)
      ..pinColor = scheme.onSurface.toARGB32();
    _model.frame.value++;
    final active = TickerMode.valuesOf(context).enabled;
    if (active == _active) return;
    _active = active;
    if (active) {
      // The timer page can restore this clock: keep the clock under it.
      final previous = timer.setTimerClock(_clock);
      if (!identical(previous, _clock)) _previous = previous;
      _model.start();
    } else {
      _model.stop();
      _restore();
    }
  }

  // The tabs update in order: a tab before this one (the Timer tab) can
  // install its clock in the same frame, before this tab goes inactive. The
  // page restores its previous clock only while its own clock is installed.
  void _restore() {
    if (timer.now() >= _EpochClock.epoch) {
      timer.setTimerClock(_previous ?? timer.AsyncTimerClock());
    }
  }

  @override
  void dispose() {
    _model.stop();
    if (_active) _restore();
    if (widget.controller == null) _model.dispose();
    _clock.dispose();
    _sprite.dispose();
    super.dispose();
  }

  bool _hits(Offset local) {
    _candidate = _model.hit(local, _canvasSize);
    return _candidate != null;
  }

  Drag? _startDrag(Offset position) {
    final node = _candidate;
    if (node == null) return null;
    _candidate = null;
    _model.pin(node);
    return _PinDrag(_model, node, ForceDemoController.scaleFor(_canvasSize));
  }

  static ui.Image _circleSprite() {
    final recorder = ui.PictureRecorder();
    Canvas(recorder)
      ..drawCircle(
        const Offset(32, 32),
        31,
        Paint()..color = const Color(0xFFFFFFFF),
      )
      ..drawCircle(
        const Offset(32, 32),
        29.5,
        Paint()
          ..color = const Color(0xFFB8B8B8)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
    final picture = recorder.endRecording();
    final image = picture.toImageSync(64, 64);
    picture.dispose();
    return image;
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Force · a physics playground',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 4),
        const Text('Drag a node to pin it. Sliders reheat the layout.'),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: SegmentedButton<ForcePreset>(
            showSelectedIcon: false,
            segments: [
              for (final preset in ForcePreset.values)
                ButtonSegment(
                  value: preset,
                  label: Text(
                    preset.label,
                    key: ValueKey('force.preset.${preset.name}'),
                  ),
                  tooltip: preset.title,
                ),
            ],
            selected: {_model.preset},
            onSelectionChanged: (value) =>
                setState(() => _model.selectPreset(value.single)),
          ),
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final size = _canvasSize = Size(
              constraints.maxWidth,
              math.min(440, constraints.maxWidth * 0.9),
            );
            return RawGestureDetector(
              gestures: _gestures,
              child: RepaintBoundary(
                key: const ValueKey('force.canvas'),
                child: CustomPaint(painter: _painter, size: size),
              ),
            );
          },
        ),
        const SizedBox(height: 8),
        ValueListenableBuilder<int>(
          valueListenable: _model.readout,
          builder: (context, _, _) {
            final alpha = _model.simulation?.alpha ?? 1;
            return Text(
              '${_model.preset.title} · α ${alpha.toStringAsFixed(3)} · '
              '${_model.ticks} ticks · ${_model.nodes.length} nodes · '
              '${_model.links.length} links',
              key: const ValueKey('force.readout'),
              style: const TextStyle(
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            );
          },
        ),
        const SizedBox(height: 4),
        _SliderRow(
          id: 'charge',
          label: 'Charge ${_model.charge.round()}',
          value: _model.charge,
          min: -100,
          max: 0,
          onChanged: (v) => setState(() => _model.setCharge(v)),
        ),
        _SliderRow(
          id: 'distance',
          label: 'Link ${_model.distance.round()}',
          value: _model.distance,
          min: 5,
          max: 100,
          onChanged: _model.preset == ForcePreset.graph
              ? (v) => setState(() => _model.setDistance(v))
              : null,
        ),
        _SliderRow(
          id: 'radius',
          label: 'Radius ×${_model.radiusScale.toStringAsFixed(1)}',
          value: _model.radiusScale,
          min: 0.5,
          max: 2,
          onChanged: (v) => setState(() => _model.setRadiusScale(v)),
        ),
        const SizedBox(height: 4),
        FilledButton.tonalIcon(
          key: const ValueKey('force.reheat'),
          onPressed: _model.reheat,
          icon: const Icon(Icons.local_fire_department_outlined),
          label: const Text('Reheat'),
        ),
      ],
    ),
  );
}

class const _SliderRow({
  required final String id,
  required final String label,
  required final double value,
  required final double min,
  required final double max,
  required final ValueChanged<double>? onChanged,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Row(
    children: [
      SizedBox(width: 92, child: Text(label)),
      Expanded(
        child: Slider(
          key: ValueKey('force.slider.$id'),
          value: value,
          min: min,
          max: max,
          onChanged: onChanged,
        ),
      ),
    ],
  );
}

/// A drag recognizer that takes a pointer only on a node, so that a drag on
/// an empty place of the canvas still scrolls the page.
final class _NodeDragRecognizer(final bool Function(Offset local) hits)
    extends ImmediateMultiDragGestureRecognizer {
  @override
  bool isPointerAllowed(PointerDownEvent event) =>
      super.isPointerAllowed(event) && hits(event.localPosition);
}

final class _PinDrag(
  final ForceDemoController model,
  final ForceDemoNode node,
  final double scale,
) implements Drag {
  @override
  void update(DragUpdateDetails details) =>
      model.movePin(node, details.delta.dx / scale, details.delta.dy / scale);

  @override
  void end(DragEndDetails details) => model.release(node);

  @override
  void cancel() => model.release(node);
}

/// Paints the links as one path and the nodes as one atlas draw of a
/// circle sprite, from buffers that change size only with the layout.
final class _ForcePainter(
  final ForceDemoController model,
  final ui.Image sprite,
) extends CustomPainter {
  this : super(repaint: model.frame);

  final Paint _linkPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1;
  final Paint _nodePaint = Paint()..filterQuality = FilterQuality.medium;
  final Path _path = Path();
  Float32List _transforms = Float32List(0);
  Float32List _rects = Float32List(0);
  Int32List _colors = Int32List(0);

  /// The color of the links.
  Color linkColor = const Color(0x73808080);

  /// The ARGB color of a pinned node.
  int pinColor = 0xFF000000;

  @override
  void paint(Canvas canvas, Size size) {
    final s = ForceDemoController.scaleFor(size);
    final cx = size.width / 2;
    final cy = size.height / 2;

    final links = model.links;
    if (links.isNotEmpty) {
      _path.reset();
      for (var i = 0; i < links.length; ++i) {
        final link = links[i];
        final a = link.source;
        final b = link.target;
        _path
          ..moveTo(cx + a.x * s, cy + a.y * s)
          ..lineTo(cx + b.x * s, cy + b.y * s);
      }
      _linkPaint.color = linkColor;
      canvas.drawPath(_path, _linkPaint);
    }

    final nodes = model.nodes;
    final n = nodes.length;
    if (n == 0) return;
    if (_colors.length != n) {
      _transforms = Float32List(4 * n);
      _colors = Int32List(n);
      _rects = Float32List(4 * n);
      for (var i = 0; i < n; ++i) {
        _rects
          ..[4 * i + 2] = 64
          ..[4 * i + 3] = 64;
      }
    }
    final transforms = _transforms;
    final colors = _colors;
    final base = model.colors;
    for (var i = 0; i < n; ++i) {
      final node = nodes[i];
      final r = node.radius * s;
      final k = r / 32;
      final o = 4 * i;
      transforms
        ..[o] = k
        ..[o + 1] = 0
        ..[o + 2] = cx + node.x * s - r
        ..[o + 3] = cy + node.y * s - r;
      colors[i] = node.fx == null ? base[i] : pinColor;
    }
    canvas.drawRawAtlas(
      sprite,
      transforms,
      _rects,
      colors,
      BlendMode.modulate,
      null,
      _nodePaint,
    );
  }

  @override
  bool shouldRepaint(_ForcePainter oldDelegate) =>
      !identical(oldDelegate.model, model);
}
