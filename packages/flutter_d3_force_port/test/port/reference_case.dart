// Original code, not ported from d3-force: the model of the reference cases.

import 'package:flutter_d3_force_port/d3_force.dart';

/// A value of a force option: a constant or one value for each item.
sealed class RefValue();

/// A constant option value.
final class RefConst(final double value) implements RefValue;

/// One option value for each node or link, by index.
final class RefValues(final List<double> values) implements RefValue;

/// The start values of a node; NaN and null are the upstream undefined.
final class RefNode(
  final double x,
  final double y,
  final double vx,
  final double vy,
  final double? fx,
  final double? fy,
);

/// The simulation settings of a case.
final class RefSimulation({
  final double? alpha,
  final double? alphaMin,
  final double? alphaDecay,
  final double? alphaTarget,
  final double? velocityDecay,
});

/// A force of a case.
sealed class RefForce();

/// A forceCenter.
final class RefCenter(final double x, final double y, {final double? strength})
    implements RefForce;

/// A forceCollide.
final class RefCollide(
  final RefValue radius, {
  final double? strength,
  final int? iterations,
}) implements RefForce;

/// A forceLink, by node or by the identifier `n<index>`.
final class RefLink(
  final List<(int, int)> links, {
  required final bool byId,
  final RefValue? distance,
  final RefValue? strength,
  final int? iterations,
}) implements RefForce;

/// A forceManyBody.
final class RefManyBody({
  final RefValue? strength,
  final double? theta,
  final double? distanceMin,
  final double? distanceMax,
}) implements RefForce;

/// A forceRadial.
final class RefRadial(
  final RefValue radius,
  final double x,
  final double y, {
  final RefValue? strength,
}) implements RefForce;

/// A forceX.
final class RefX(final RefValue? x, {final RefValue? strength})
    implements RefForce;

/// A forceY.
final class RefY(final RefValue? y, {final RefValue? strength})
    implements RefForce;

/// A step of a case.
sealed class RefStep();

/// Runs ticks, with one frame after each tick.
final class RefTick(final int count) implements RefStep;

/// Sets a constant radius of a collide force.
final class RefSetRadius(final String force, final double value)
    implements RefStep;

/// Sets a constant strength of a many-body force.
final class RefSetStrength(final String force, final double value)
    implements RefStep;

/// Sets the alpha target.
final class RefSetAlphaTarget(final double value) implements RefStep;

/// Sets a new seeded random source.
final class RefResetRandom() implements RefStep;

/// A reference case: the frames are alpha, then x, y, vx and vy of each
/// node, at the start and after each tick.
final class RefCase({
  required final String name,
  required final bool exact,
  required final List<RefNode> nodes,
  required final RefSimulation simulation,
  required final Map<String, RefForce> forces,
  required final List<RefStep> steps,
  required final List<List<double>> frames,
});

/// Parses the numbers of [text], separated by spaces: the shortest text of
/// each JavaScript number reads back to the same double.
List<double> parseDoubles(String text) => [
  for (final t in text.split(' '))
    if (t.isNotEmpty) double.parse(t),
];

/// Parses one frame for each line of [text].
List<List<double>> parseFrames(String text) => [
  for (final line in text.split('\n'))
    if (line.isNotEmpty) parseDoubles(line),
];

/// Parses one node for each line `x y vx vy fx fy` of [text], with `-` for a
/// null fx or fy.
List<RefNode> parseNodes(String text) => [
  for (final line in text.split('\n'))
    if (line.isNotEmpty)
      switch (line.split(' ')) {
        [final x, final y, final vx, final vy, final fx, final fy] => RefNode(
          double.parse(x),
          double.parse(y),
          double.parse(vx),
          double.parse(vy),
          fx == '-' ? null : double.parse(fx),
          fy == '-' ? null : double.parse(fy),
        ),
        _ => throw FormatException('bad node line', line),
      },
];

/// A link of the cases by node.
typedef RefNodeLink = SimulationLink<SimulationNode>;

/// A link of the cases by identifier.
typedef RefIdLink = SimulationLinkById<SimulationNode, String>;

/// Makes the nodes of [nodes].
List<SimulationNode> makeNodes(List<RefNode> nodes) => [
  for (final d in nodes)
    SimulationNode()
      ..x = d.x
      ..y = d.y
      ..vx = d.vx
      ..vy = d.vy
      ..fx = d.fx
      ..fy = d.fy,
];

NodeAccessor<SimulationNode> _node(RefValue v) => switch (v) {
  RefConst(:final value) => forceConstant(value),
  RefValues(:final values) => (_, i, _) => values[i],
};

LinkAccessor<L> _link<L>(RefValue v) => switch (v) {
  RefConst(:final value) => forceConstant(value),
  RefValues(:final values) => (_, i, _) => values[i],
};

Force<SimulationNode> _force(RefForce f, List<SimulationNode> nodes) {
  switch (f) {
    case RefCenter(:final x, :final y, :final strength):
      final force = ForceCenter<SimulationNode>(x, y);
      if (strength != null) force.strength = strength;
      return force;
    case RefCollide(:final radius, :final strength, :final iterations):
      final force = ForceCollide<SimulationNode>(_node(radius));
      if (strength != null) force.strength = strength;
      if (iterations != null) force.iterations = iterations;
      return force;
    case RefLink(
      :final links,
      :final byId,
      :final distance,
      :final strength,
      :final iterations,
    ):
      if (byId) {
        final force = forceLinkById<SimulationNode, RefIdLink, String>([
          for (final (s, t) in links) RefIdLink('n$s', 'n$t'),
        ], id: (d, _, _) => 'n${d.index}');
        if (distance != null) force.distance = _link(distance);
        if (strength != null) force.strength = _link(strength);
        if (iterations != null) force.iterations = iterations;
        return force;
      }
      final force = forceLink<SimulationNode, RefNodeLink>([
        for (final (s, t) in links) RefNodeLink(nodes[s], nodes[t]),
      ]);
      if (distance != null) force.distance = _link(distance);
      if (strength != null) force.strength = _link(strength);
      if (iterations != null) force.iterations = iterations;
      return force;
    case RefManyBody(
      :final strength,
      :final theta,
      :final distanceMin,
      :final distanceMax,
    ):
      final force = ForceManyBody<SimulationNode>();
      if (strength != null) force.strength = _node(strength);
      if (theta != null) force.theta = theta;
      if (distanceMin != null) force.distanceMin = distanceMin;
      if (distanceMax != null) force.distanceMax = distanceMax;
      return force;
    case RefRadial(:final radius, :final x, :final y, :final strength):
      final force = ForceRadial<SimulationNode>(_node(radius), x, y);
      if (strength != null) force.strength = _node(strength);
      return force;
    case RefX(:final x, :final strength):
      final force = x == null
          ? forceX<SimulationNode>()
          : ForceX<SimulationNode>(_node(x));
      if (strength != null) force.strength = _node(strength);
      return force;
    case RefY(:final y, :final strength):
      final force = y == null
          ? forceY<SimulationNode>()
          : ForceY<SimulationNode>(_node(y));
      if (strength != null) force.strength = _node(strength);
      return force;
  }
}

/// Builds the stopped simulation of [c], as the generator does.
ForceSimulation<SimulationNode> buildCase(RefCase c) {
  final nodes = makeNodes(c.nodes);
  final sim = forceSimulation<SimulationNode>().stop();
  final s = c.simulation;
  if (s.alpha case final v?) sim.alpha = v;
  if (s.alphaMin case final v?) sim.alphaMin = v;
  if (s.alphaDecay case final v?) sim.alphaDecay = v;
  if (s.alphaTarget case final v?) sim.alphaTarget = v;
  if (s.velocityDecay case final v?) sim.velocityDecay = v;
  sim.nodes = nodes;
  for (final MapEntry(:key, :value) in c.forces.entries) {
    sim.force(key, _force(value, nodes));
  }
  return sim;
}

/// The frame of [sim]: alpha, then x, y, vx and vy of each node.
List<double> frameOf(ForceSimulation<SimulationNode> sim) => [
  sim.alpha,
  for (final d in sim.nodes) ...[d.x, d.y, d.vx, d.vy],
];

/// Runs the steps of [c] on [sim] and returns its frames.
List<List<double>> runCase(RefCase c, ForceSimulation<SimulationNode> sim) {
  final frames = [frameOf(sim)];
  for (final step in c.steps) {
    switch (step) {
      case RefTick(:final count):
        for (var k = 0; k < count; ++k) {
          frames.add(frameOf(sim.tick()));
        }
      case RefSetRadius(:final force, :final value):
        (sim.forceGet(force)! as ForceCollide<SimulationNode>).radiusConst(
          value,
        );
      case RefSetStrength(:final force, :final value):
        (sim.forceGet(force)! as ForceManyBody<SimulationNode>).strengthConst(
          value,
        );
      case RefSetAlphaTarget(:final value):
        sim.alphaTarget = value;
      case RefResetRandom():
        sim.randomSource = forceLcg();
    }
  }
  return frames;
}
