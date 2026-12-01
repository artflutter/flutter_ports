// Ported from d3-force v3.0.0 src/simulation.js (ISC, Mike Bostock).

/// Port of `src/simulation.js` of d3-force 3.0.0: [SimulationNode], [Force],
/// [ForceSimulation] and [forceSimulation].
library;

// The getter-setter methods return the simulation for chained calls, as
// upstream.
// ignore_for_file: avoid_returning_this

import 'dart:math' as math;

import 'package:flutter_d3_dispatch_port/d3_dispatch.dart';
import 'package:flutter_d3_force_port/src/lcg.dart';
import 'package:flutter_d3_timer_port/d3_timer.dart';

// DIVERGES(d3-force): adapt-force-typed-api, a typed node class in place of a
// JavaScript object with the properties index, x, y, vx, vy, fx and fy.
/// A node of a [ForceSimulation].
///
/// Use it as a base class (`class Person extends SimulationNode`) or as a
/// mixin (`class Person with SimulationNode`). A new node has NaN positions
/// and velocities: the simulation gives it a start position on the
/// phyllotaxis spiral and a zero velocity. A non-null [fx] or [fy] fixes the
/// node at that coordinate.
mixin class SimulationNode() {
  /// Creates a node with NaN positions and velocities.
  this;

  /// The position of the node in the node list of its simulation.
  int index = 0;

  /// The current x coordinate.
  double x = double.nan;

  /// The current y coordinate.
  double y = double.nan;

  /// The current velocity along x.
  double vx = double.nan;

  /// The current velocity along y.
  double vy = double.nan;

  /// The fixed x coordinate, or null for a node that moves along x.
  double? fx;

  /// The fixed y coordinate, or null for a node that moves along y.
  double? fy;
}

/// The random source of a simulation: values in `[0, 1)`.
typedef ForceRandom = double Function();

/// An accessor of a value of a node: `(node, index, nodes) => value`.
typedef NodeAccessor<N extends SimulationNode> = double Function(
  N node,
  int index,
  List<N> nodes,
);

/// A listener of the events `tick` and `end` of a [ForceSimulation].
typedef SimulationListener<N extends SimulationNode> = void Function(
  ForceSimulation<N> simulation,
);

// DIVERGES(d3-force): adapt-force-typed-api, a typed interface in place of a
// JavaScript function with an optional initialize property.
/// A force of a [ForceSimulation].
///
/// The simulation calls [initialize] when the force is added, and again when
/// the nodes or the random source change. Each tick calls [call] with the
/// current alpha. A force changes the velocities `vx` and `vy` of the nodes,
/// or their positions.
abstract interface class Force<N extends SimulationNode>() {
  /// Applies the force for one tick with the cooling parameter [alpha].
  void call(double alpha);

  /// Gives the force the [nodes] of the simulation and its [random] source.
  void initialize(List<N> nodes, ForceRandom random);
}

const double _initialRadius = 10;
final double _initialAngle = math.pi * (3 - math.sqrt(5));

/// Creates a new [ForceSimulation] of [nodes] and starts its timer.
///
/// Call [ForceSimulation.stop] to run the simulation by hand with
/// [ForceSimulation.tick].
ForceSimulation<N> forceSimulation<N extends SimulationNode>([
  List<N>? nodes,
]) => ForceSimulation<N>(nodes);

// DIVERGES(d3-force): adapt-force-typed-api, a class with getters and setters
// in place of an object of JavaScript getter-setter functions.
/// A force simulation of a list of nodes, with velocity Verlet integration.
///
/// The constructor starts a d3-timer `timer` that ticks the simulation once
/// on each frame of the installed timer clock, until alpha falls below
/// [alphaMin]. The properties are fields with setters: for example
/// `simulation..alpha = 1..restart()` reheats a simulation.
final class ForceSimulation<N extends SimulationNode>([List<N>? nodes]) {
  /// Creates a simulation of [nodes] (none by default) and starts its timer.
  this {
    _initializeNodes();
    _stepper = timer(_step);
  }

  List<N> _nodes = nodes ?? <N>[];

  /// The current alpha, in `[0, 1]` by default.
  double alpha = 1;

  /// The alpha below which the timer stops (0.001 by default).
  double alphaMin = 0.001;

  /// The rate at which alpha moves toward [alphaTarget] at each tick.
  ///
  /// The default is `1 - pow(0.001, 1 / 300)`, which takes 300 ticks.
  double alphaDecay = 1 - math.pow(0.001, 1 / 300).toDouble();

  /// The alpha that the simulation cools toward (0 by default).
  double alphaTarget = 0;

  double _velocityDecay = 0.6;
  final Map<String, Force<N>> _forces = <String, Force<N>>{};
  final List<Force<N>> _forceList = <Force<N>>[];
  late final D3Timer _stepper;
  final Dispatch<ForceSimulation<N>> _event = Dispatch<ForceSimulation<N>>(
    const ['tick', 'end'],
  );
  ForceRandom _random = forceLcg();

  void _step(double elapsed) {
    tick();
    _event.call('tick', this);
    if (alpha < alphaMin) {
      _stepper.stop();
      _event.call('end', this);
    }
  }

  /// Runs [iterations] ticks by hand, with no events, and returns this.
  ///
  /// Each tick moves alpha toward [alphaTarget], applies each force in the
  /// order of insertion, and moves each node by its decayed velocity.
  ForceSimulation<N> tick([int iterations = 1]) {
    final nodes = _nodes;
    final n = nodes.length;
    final forces = _forceList;
    final decay = _velocityDecay;
    for (var k = 0; k < iterations; ++k) {
      final a = alpha += (alphaTarget - alpha) * alphaDecay;

      // DIVERGES(d3-force): adapt-force-tick-loop, the forces in a list in
      // the order of the map, so that a tick makes no iterator.
      for (var f = 0; f < forces.length; ++f) {
        forces[f](a);
      }

      for (var i = 0; i < n; ++i) {
        final node = nodes[i];
        final fx = node.fx;
        if (fx == null) {
          node.x += node.vx *= decay;
        } else {
          node
            ..x = fx
            ..vx = 0;
        }
        final fy = node.fy;
        if (fy == null) {
          node.y += node.vy *= decay;
        } else {
          node
            ..y = fy
            ..vy = 0;
        }
      }
    }
    return this;
  }

  void _initializeNodes() {
    final nodes = _nodes;
    for (var i = 0, n = nodes.length; i < n; ++i) {
      final node = nodes[i]..index = i;
      final fx = node.fx;
      if (fx != null) node.x = fx;
      final fy = node.fy;
      if (fy != null) node.y = fy;
      // DIVERGES(d3-force): platform-force-trig-last-bit, cos and sin of
      // dart:math, whose last bit can differ from V8 on the VM.
      if (node.x.isNaN || node.y.isNaN) {
        final radius = _initialRadius * math.sqrt(0.5 + i);
        final angle = i * _initialAngle;
        node
          ..x = radius * math.cos(angle)
          ..y = radius * math.sin(angle);
      }
      if (node.vx.isNaN || node.vy.isNaN) {
        node
          ..vx = 0
          ..vy = 0;
      }
    }
  }

  Force<N> _initializeForce(Force<N> force) {
    force.initialize(_nodes, _random);
    return force;
  }

  /// Restarts the timer of the simulation and returns this.
  ForceSimulation<N> restart() {
    _stepper.restart(_step);
    return this;
  }

  /// Stops the timer of the simulation and returns this.
  ForceSimulation<N> stop() {
    _stepper.stop();
    return this;
  }

  /// The nodes of the simulation.
  List<N> get nodes => _nodes;

  /// Sets the nodes, gives them their indexes and start positions, and
  /// initializes each force again.
  set nodes(List<N> nodes) {
    _nodes = nodes;
    _initializeNodes();
    _forces.values.forEach(_initializeForce);
  }

  /// The velocity decay (0.4 by default): the friction at each tick.
  ///
  /// The simulation keeps `1 - value`, as upstream, so the getter returns
  /// `1 - (1 - value)`.
  double get velocityDecay => 1 - _velocityDecay;
  set velocityDecay(double value) => _velocityDecay = 1 - value;

  /// The random source of the forces: a seeded [forceLcg] by default.
  ForceRandom get randomSource => _random;
  set randomSource(ForceRandom value) {
    _random = value;
    _forces.values.forEach(_initializeForce);
  }

  // DIVERGES(d3-force): adapt-force-typed-api, the getter of force(name)
  // is forceGet(name), as the dispatch port has on and onGet.
  /// Sets the force [name] to [force], or removes it when [force] is null,
  /// and returns this.
  ///
  /// A new force is initialized with the nodes and the random source. A force
  /// that replaces another one keeps the position of the name in the order.
  ForceSimulation<N> force(String name, Force<N>? force) {
    if (force == null) {
      _forces.remove(name);
    } else {
      _forces[name] = _initializeForce(force);
    }
    _forceList
      ..clear()
      ..addAll(_forces.values);
    return this;
  }

  /// Returns the force [name], or null.
  Force<N>? forceGet(String name) => _forces[name];

  /// Returns the node nearest to `(x, y)` within [radius], or null.
  ///
  /// A null [radius] means no limit.
  N? find(double x, double y, [double? radius]) {
    final nodes = _nodes;
    var r2 = radius == null ? double.infinity : radius * radius;
    N? closest;
    for (var i = 0, n = nodes.length; i < n; ++i) {
      final node = nodes[i];
      final dx = x - node.x;
      final dy = y - node.y;
      final d2 = dx * dx + dy * dy;
      if (d2 < r2) {
        closest = node;
        r2 = d2;
      }
    }
    return closest;
  }

  /// Sets the [listener] of the events [typenames] (`tick`, `end`, with an
  /// optional `.name`), or removes it when [listener] is null, and returns
  /// this.
  ForceSimulation<N> on(String typenames, [SimulationListener<N>? listener]) {
    _event.on(typenames, listener);
    return this;
  }

  /// Returns the listener of [typenames], or null.
  SimulationListener<N>? onGet(String typenames) => _event.onGet(typenames);

  /// Removes the listeners of [typenames] and returns this.
  ForceSimulation<N> onRemove(String typenames) {
    _event.onRemove(typenames);
    return this;
  }
}
