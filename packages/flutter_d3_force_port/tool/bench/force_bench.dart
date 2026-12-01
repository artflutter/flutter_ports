// Original code, not ported from d3-force: the benchmark of the port.
// The cases of force_bench.mjs. tool/bench/run_bench.dart makes the baseline
// variant of this file: it replaces the import of the library with the
// frozen first port of test/support/baseline/.
// ignore_for_file: avoid_print

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_d3_force_port/d3_force.dart';

/// The seeded generator of the start positions, as `seeded` of
/// force_bench.mjs: `Math.imul(s, 1664525) + 1013904223` modulo 2^32.
double Function() _seeded(int seed) {
  var s = seed;
  return () {
    s = (s * 1664525 + 1013904223) & 0xFFFFFFFF;
    return s / 4294967296;
  };
}

final class _Case(
  final String name,
  final int ticks,
  final ForceSimulation<SimulationNode> sim,
  final Float64List x0,
  final Float64List y0,
) {
  void reset() {
    final nodes = sim.nodes;
    for (var i = 0; i < nodes.length; ++i) {
      nodes[i]
        ..x = x0[i]
        ..y = y0[i]
        ..vx = 0
        ..vy = 0;
    }
    sim.alpha = 1;
  }

  double checksum() {
    var s = 0.0;
    for (final d in sim.nodes) {
      s += d.x + d.y;
    }
    return s;
  }
}

_Case _make(
  String name,
  int n,
  int ticks,
  int seed,
  double spread,
  void Function(ForceSimulation<SimulationNode> sim, List<SimulationNode> nodes)
  forces,
) {
  final random = _seeded(seed);
  final x0 = Float64List(n);
  final y0 = Float64List(n);
  final nodes = <SimulationNode>[];
  for (var i = 0; i < n; ++i) {
    x0[i] = (random() - 0.5) * spread;
    y0[i] = (random() - 0.5) * spread;
    nodes.add(
      SimulationNode()
        ..x = x0[i]
        ..y = y0[i],
    );
  }
  final sim = forceSimulation<SimulationNode>(nodes)..stop();
  forces(sim, nodes);
  return _Case(name, ticks, sim, x0, y0);
}

List<SimulationLink<SimulationNode>> _links(
  List<SimulationNode> nodes,
  int extra,
  int seed,
) {
  final random = _seeded(seed);
  final n = nodes.length;
  final links = <SimulationLink<SimulationNode>>[];
  for (var i = 1; i < n; ++i) {
    links.add(SimulationLink(nodes[(random() * i).floor()], nodes[i]));
  }
  for (var k = 0; k < extra; ++k) {
    final s = (random() * n).floor();
    var t = (random() * n).floor();
    if (t == s) t = (t + 1) % n;
    links.add(SimulationLink(nodes[s], nodes[t]));
  }
  return links;
}

List<_Case> _cases() => [
  _make('tick.10k', 10000, 20, 1, 1000, (sim, nodes) {}),
  _make('center.10k', 10000, 20, 2, 1000, (sim, nodes) {
    sim.force('center', forceCenter());
  }),
  _make('xy.10k', 10000, 20, 3, 1000, (sim, nodes) {
    sim
      ..force('x', forceX())
      ..force('y', forceY());
  }),
  _make('radial.10k', 10000, 20, 4, 1000, (sim, nodes) {
    sim.force('radial', forceRadial(200));
  }),
  _make('link.2k', 2000, 20, 5, 600, (sim, nodes) {
    sim.force('link', forceLink(_links(nodes, 1000, 6)));
  }),
  _make('manyBody.1k', 1000, 10, 7, 600, (sim, nodes) {
    sim.force('charge', forceManyBody());
  }),
  _make('manyBody.5k', 5000, 5, 8, 1400, (sim, nodes) {
    sim.force('charge', forceManyBody());
  }),
  _make('collide.1k', 1000, 10, 9, 300, (sim, nodes) {
    sim.force('collide', forceCollide(5));
  }),
  _make('collide.5k', 5000, 5, 10, 700, (sim, nodes) {
    sim.force('collide', forceCollide(5));
  }),
  _make('graph.2k', 2000, 10, 11, 800, (sim, nodes) {
    sim
      ..force('link', forceLink(_links(nodes, 1000, 12)))
      ..force('charge', forceManyBody())
      ..force('center', forceCenter())
      ..force('collide', forceCollide(3));
  }),
];

double _sink = 0;

/// Runs each case: two warmup batches, then nine timed batches of its ticks
/// from the same start. Each result is milliseconds per tick.
List<String> runBenchmarks() {
  final results = <String>[];
  for (final c in _cases()) {
    for (var w = 0; w < 2; ++w) {
      c.reset();
      c.sim.tick(c.ticks);
      _sink += c.checksum();
    }
    final samples = <double>[];
    for (var batch = 0; batch < 9; ++batch) {
      c.reset();
      final timer = Stopwatch()..start();
      c.sim.tick(c.ticks);
      timer.stop();
      samples.add(timer.elapsedMicroseconds / 1000 / c.ticks);
    }
    samples.sort();
    results.add(
      jsonEncode({
        'case': c.name,
        'ms': samples[4],
        'min': samples.first,
        'max': samples.last,
        'checksum': c.checksum(),
        'sink': _sink.isFinite ? 1 : 0,
      }),
    );
  }
  return results;
}

void main() {
  runBenchmarks().forEach(print);
}
