// Original code, not ported from d3-force: the faster forms and their twins.

import 'package:flutter_d3_force_port/d3_force.dart' as opt;
import 'package:test/test.dart';

import '../support/baseline/baseline_force.dart' as base;
import '../support/clock_setup.dart';

/// The start of a node: x, y, vx, vy, fx and fy.
typedef _Start = (double, double, double, double, double?, double?);

/// The options of a scene. Each list holds one value for each node.
final class _Scene({
  required final String name,
  required final List<_Start> nodes,
  final List<(int, int)> links = const [],
  final List<double>? charge,
  final double? theta,
  final double? distanceMin,
  final double? distanceMax,
  final List<double>? radius,
  final int collideIterations = 1,
  final double collideStrength = 1,
  final bool center = false,
  final int ticks = 40,
  final int? nanAfter,
});

double Function() _seeded(int seed) {
  var s = seed;
  return () {
    s = (s * 1664525 + 1013904223) & 0xFFFFFFFF;
    return s / 4294967296;
  };
}

List<_Start> _random(int n, int seed, double spread) {
  final r = _seeded(seed);
  return [
    for (var i = 0; i < n; ++i)
      ((r() - 0.5) * spread, (r() - 0.5) * spread, 0, 0, null, null),
  ];
}

List<(int, int)> _tree(int n, int seed) {
  final r = _seeded(seed);
  return [for (var i = 1; i < n; ++i) ((r() * i).floor(), i)];
}

List<double> _values(int n, int seed, double lo, double hi) {
  final r = _seeded(seed);
  return [for (var i = 0; i < n; ++i) lo + r() * (hi - lo)];
}

/// The frames of [scene] on the optimized port.
List<double> _runOpt(_Scene scene) {
  final nodes = [
    for (final (x, y, vx, vy, fx, fy) in scene.nodes)
      opt.SimulationNode()
        ..x = x
        ..y = y
        ..vx = vx
        ..vy = vy
        ..fx = fx
        ..fy = fy,
  ];
  final sim = opt.forceSimulation<opt.SimulationNode>(nodes)..stop();
  if (scene.links.isNotEmpty) {
    sim.force(
      'link',
      opt.forceLink<opt.SimulationNode, opt.SimulationLink<opt.SimulationNode>>(
        [
          for (final (s, t) in scene.links)
            opt.SimulationLink(nodes[s], nodes[t]),
        ],
      ),
    );
  }
  if (scene.charge case final charge?) {
    final force = opt.ForceManyBody<opt.SimulationNode>()
      ..strength = (_, i, _) => charge[i];
    if (scene.theta case final v?) force.theta = v;
    if (scene.distanceMin case final v?) force.distanceMin = v;
    if (scene.distanceMax case final v?) force.distanceMax = v;
    sim.force('charge', force);
  }
  if (scene.radius case final radius?) {
    sim.force(
      'collide',
      opt.ForceCollide<opt.SimulationNode>((_, i, _) => radius[i])
        ..iterations = scene.collideIterations
        ..strength = scene.collideStrength,
    );
  }
  if (scene.center) sim.force('center', opt.forceCenter());
  final out = <double>[];
  for (var k = 0; k < scene.ticks; ++k) {
    if (k == scene.nanAfter) nodes[1].x = double.nan;
    sim.tick();
    for (final d in nodes) {
      out.addAll([d.x, d.y, d.vx, d.vy]);
    }
  }
  return out;
}

/// The frames of [scene] on the frozen first port.
List<double> _runBase(_Scene scene) {
  final nodes = [
    for (final (x, y, vx, vy, fx, fy) in scene.nodes)
      base.SimulationNode()
        ..x = x
        ..y = y
        ..vx = vx
        ..vy = vy
        ..fx = fx
        ..fy = fy,
  ];
  final sim = base.forceSimulation<base.SimulationNode>(nodes)..stop();
  if (scene.links.isNotEmpty) {
    sim.force(
      'link',
      base.forceLink<
        base.SimulationNode,
        base.SimulationLink<base.SimulationNode>
      >([
        for (final (s, t) in scene.links)
          base.SimulationLink(nodes[s], nodes[t]),
      ]),
    );
  }
  if (scene.charge case final charge?) {
    final force = base.ForceManyBody<base.SimulationNode>()
      ..strength = (_, i, _) => charge[i];
    if (scene.theta case final v?) force.theta = v;
    if (scene.distanceMin case final v?) force.distanceMin = v;
    if (scene.distanceMax case final v?) force.distanceMax = v;
    sim.force('charge', force);
  }
  if (scene.radius case final radius?) {
    sim.force(
      'collide',
      base.ForceCollide<base.SimulationNode>((_, i, _) => radius[i])
        ..iterations = scene.collideIterations
        ..strength = scene.collideStrength,
    );
  }
  if (scene.center) sim.force('center', base.forceCenter());
  final out = <double>[];
  for (var k = 0; k < scene.ticks; ++k) {
    if (k == scene.nanAfter) nodes[1].x = double.nan;
    sim.tick();
    for (final d in nodes) {
      out.addAll([d.x, d.y, d.vx, d.vy]);
    }
  }
  return out;
}

void _expectTwins(_Scene scene) {
  final a = _runOpt(scene);
  final b = _runBase(scene);
  expect(a.length, b.length);
  for (var i = 0; i < a.length; ++i) {
    if (!(a[i] == b[i] || (a[i].isNaN && b[i].isNaN))) {
      final per = 4 * scene.nodes.length;
      fail(
        '${scene.name}: tick ${i ~/ per}, node ${i % per ~/ 4}: '
        '${a[i]} != ${b[i]}',
      );
    }
  }
}

void main() {
  setUpFakeClock();

  const n = 400;
  final spread = _random(n, 1, 600);
  // Clusters of coincident nodes: long chains of leaves in the quadtree.
  final clusters = [
    for (var i = 0; i < n; ++i)
      ((i % 7) * 3.0, (i % 5) * 2.0, 0.0, 0.0, null, null),
  ];
  // Nodes 1e-9 apart at a large offset: a deep quadtree and a long stack.
  final deep = [
    for (var i = 0; i < 64; ++i)
      (1e6 + i * 1e-9, -1e6 + (i % 3) * 1e-9, 0.0, 0.0, null, null),
  ];
  final fixed = [
    for (final (i, (x, y, vx, vy, _, _)) in _random(n, 2, 500).indexed)
      if (i % 9 == 0) (x, y, vx, vy, x, y) else (x, y, vx, vy, null, null),
  ];

  final scenes = [
    _Scene(name: 'many-body', nodes: spread, charge: _values(n, 3, -40, -10)),
    _Scene(
      name: 'many-body, mixed signs and limits',
      nodes: spread,
      charge: [
        for (final v in _values(n, 4, -50, 30))
          if (v.abs() < 3) 0 else v,
      ],
      theta: 0.4,
      distanceMin: 4,
      distanceMax: 120,
    ),
    _Scene(
      name: 'many-body, coarse theta',
      nodes: spread,
      charge: _values(n, 5, -30, -5),
      theta: 1.6,
    ),
    _Scene(
      name: 'many-body, coincident chains',
      nodes: clusters,
      charge: _values(n, 6, -30, 10),
      ticks: 25,
    ),
    _Scene(
      name: 'many-body, deep tree',
      nodes: deep,
      charge: _values(64, 7, -30, -1),
      ticks: 20,
    ),
    _Scene(
      name: 'many-body, NaN position',
      nodes: spread,
      charge: _values(n, 8, -30, -10),
      nanAfter: 10,
      ticks: 20,
    ),
    _Scene(
      name: 'collide',
      nodes: _random(n, 9, 250),
      radius: _values(n, 10, 1, 9),
    ),
    _Scene(
      name: 'collide, iterations and strength',
      nodes: _random(n, 11, 200),
      radius: _values(n, 12, 2, 6),
      collideIterations: 3,
      collideStrength: 0.6,
    ),
    _Scene(
      name: 'collide, coincident chains',
      nodes: clusters,
      radius: _values(n, 13, 0, 4),
      ticks: 25,
    ),
    _Scene(
      name: 'collide, deep tree',
      nodes: deep,
      radius: _values(64, 14, 1e-10, 1e-8),
      ticks: 20,
    ),
    _Scene(
      name: 'graph with fixed nodes',
      nodes: fixed,
      links: _tree(n, 15),
      charge: _values(n, 16, -40, -20),
      radius: _values(n, 17, 2, 5),
      center: true,
      ticks: 60,
    ),
  ];

  group('the optimized forms equal the first port bit for bit', () {
    for (final scene in scenes) {
      test(scene.name, () => _expectTwins(scene));
    }
  });

  test('a second run on the same force objects gives the same values', () {
    // The flat quadtree keeps its typed arrays: a second run of the same
    // scene, on the same force objects, gives the same values.
    final nodes = [
      for (final (x, y, _, _, _, _) in spread)
        opt.SimulationNode()
          ..x = x
          ..y = y,
    ];
    final charge = opt.forceManyBody<opt.SimulationNode>();
    final collide = opt.forceCollide<opt.SimulationNode>(3);
    final sim = opt.forceSimulation<opt.SimulationNode>(nodes)
      ..stop()
      ..force('charge', charge)
      ..force('collide', collide);
    List<double> run() {
      for (final (i, (x, y, _, _, _, _)) in spread.indexed) {
        nodes[i]
          ..x = x
          ..y = y
          ..vx = 0
          ..vy = 0;
      }
      sim
        ..alpha = 1
        ..tick(15);
      return [
        for (final d in nodes) ...[d.x, d.y, d.vx, d.vy],
      ];
    }

    expect(run(), run());
  });
}
