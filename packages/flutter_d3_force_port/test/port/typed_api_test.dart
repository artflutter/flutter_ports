// Original code, not ported from d3-force: the typed API of D3 ADR 0034.

import 'package:flutter_d3_force_port/d3_force.dart';
import 'package:test/test.dart';

import '../support/clock_setup.dart';

/// A node class of an app, with the node fields by the mixin.
final class Person(final String name, final int group) with SimulationNode;

/// A link class of an app, with a weight.
final class Friendship(super.source, super.target, final double weight)
    extends SimulationLink<Person>;

/// A link by identifiers of an app.
typedef NamedLink = SimulationLinkById<Person, String>;

/// A force that records its calls.
final class _Recorder(final List<String> calls, final String name)
    implements Force<SimulationNode> {
  int initializations = 0;

  @override
  void call(double alpha) => calls.add(name);

  @override
  void initialize(List<SimulationNode> nodes, ForceRandom random) =>
      initializations++;
}

List<Person> _people() => [
  for (var i = 0; i < 6; ++i)
    Person('p$i', i % 2)
      ..x = i * 10.0
      ..y = 0,
];

void main() {
  setUpFakeClock();

  test('app node and link classes infer the generic forces', () {
    final people = _people();
    final edges = [
      for (var i = 1; i < people.length; ++i)
        Friendship(people[i - 1], people[i], i / 10),
    ];
    final link = forceLink<Person, Friendship>(edges)
      ..strength = ((e, _, _) => e.weight)
      ..distance = ((e, _, _) => 20 + e.source.group * 5.0);
    final sim = forceSimulation(people)
      ..stop()
      ..force('link', link)
      ..force('charge', forceManyBody())
      ..force('x', ForceX<Person>((p, _, _) => p.group * 100.0))
      ..tick(5);
    final found = sim.find(people[2].x, people[2].y);
    expect(found, same(people[2]));
    expect(edges.map((e) => e.index), [0, 1, 2, 3, 4]);
    expect(link.links, same(edges));
  });

  test('forceLinkById resolves string and index identifiers once', () {
    final people = _people();
    final byName = forceLinkById<Person, NamedLink, String>([
      NamedLink('p0', 'p1'),
      NamedLink('p1', 'p5'),
    ], id: (p, _, _) => p.name);
    final byIndex = forceLinkById<Person, SimulationLinkById<Person, int>, int>(
      [SimulationLinkById<Person, int>(2, 3)],
      id: forceNodeIndex,
    );
    forceSimulation(people)
      ..stop()
      ..force('names', byName)
      ..force('indexes', byIndex);
    expect(byName.links[1].source, same(people[1]));
    expect(byName.links[1].target, same(people[5]));
    expect(byName.links.every((l) => l.isResolved), isTrue);
    expect(byIndex.links.single.target, same(people[3]));

    // As upstream, a resolved end keeps its node when the nodes change.
    final others = _people();
    byName.initialize(others, forceLcg());
    expect(byName.links[1].source, same(people[1]));
  });

  test('an unknown identifier throws node not found', () {
    final link = forceLinkById<Person, NamedLink, String>([
      NamedLink('p0', 'nobody'),
    ], id: (p, _, _) => p.name);
    expect(
      () => forceSimulation(_people()).stop().force('link', link),
      throwsA(
        isA<StateError>().having(
          (e) => e.message,
          'message',
          'node not found: nobody',
        ),
      ),
    );
  });

  test('an unresolved link has no source', () {
    expect(() => NamedLink('a', 'b').source, throwsStateError);
    expect(NamedLink('a', 'b').isResolved, isFalse);
  });

  test('velocityDecay keeps 1 - value, as upstream', () {
    final sim = forceSimulation<SimulationNode>().stop();
    expect(sim.velocityDecay, 1 - 0.6);
    sim.velocityDecay = 0.1;
    expect(sim.velocityDecay, 1 - (1 - 0.1));
  });

  test('the forces run in the order of their names; a replacement keeps '
      'the position, null removes', () {
    final calls = <String>[];
    final a = _Recorder(calls, 'a');
    final b = _Recorder(calls, 'b');
    final c = _Recorder(calls, 'c');
    final sim = forceSimulation<SimulationNode>()
      ..stop()
      ..force('first', a)
      ..force('second', b)
      ..force('first', c)
      ..tick();
    expect(calls, ['c', 'b']);
    expect(sim.forceGet('first'), same(c));
    calls.clear();
    sim
      ..force('first', null)
      ..tick();
    expect(calls, ['b']);
    expect(sim.forceGet('first'), isNull);
  });

  test('new nodes and a new random source initialize each force again', () {
    final force = _Recorder([], 'a');
    final sim = forceSimulation<SimulationNode>()
      ..stop()
      ..force('a', force);
    expect(force.initializations, 1);
    sim.nodes = [SimulationNode()];
    expect(force.initializations, 2);
    sim.randomSource = () => 0.5;
    expect(force.initializations, 3);
  });

  test('forceLcg gives the upstream sequence from the seed 1', () {
    final random = forceLcg();
    // (1664525 * 1 + 1013904223) % 2^32 / 2^32, then the next value.
    expect(random(), 1015568748 / 4294967296);
    expect(random(), 1586005467 / 4294967296);
    expect(forceJiggle(() => 0.75), (0.75 - 0.5) * 1e-6);
  });

  test('the getters of the many-body force give the square roots', () {
    final force = forceManyBody<SimulationNode>()
      ..theta = 0.5
      ..distanceMin = 3
      ..distanceMax = 50;
    expect(force.theta, 0.5);
    expect(force.distanceMin, 3);
    expect(force.distanceMax, 50);
  });
}
