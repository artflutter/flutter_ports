// Ported from d3-force v3.0.0 src/link.js (ISC, Mike Bostock).

/// Port of `src/link.js` of d3-force 3.0.0: [SimulationLink],
/// [SimulationLinkById], [ForceLink] and [ForceLinkById].
library;

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_d3_force_port/src/constant.dart';
import 'package:flutter_d3_force_port/src/jiggle.dart';
import 'package:flutter_d3_force_port/src/simulation.dart';

/// An accessor of a value of a link: `(link, index, links) => value`.
typedef LinkAccessor<L> = double Function(L link, int index, List<L> links);

/// An accessor of the identifier of a node: `(node, index, nodes) => id`.
typedef NodeId<N extends SimulationNode, K> = K Function(
  N node,
  int index,
  List<N> nodes,
);

/// The identifier accessor of upstream's default: the index of the node.
///
/// Give it to [forceLinkById] for links whose ids are node indexes, the
/// upstream form `{source: 0, target: 1}`.
int forceNodeIndex(
  SimulationNode node,
  int index,
  List<SimulationNode> nodes,
) => node.index;

// DIVERGES(d3-force): adapt-force-typed-api, a typed link class in place of a
// JavaScript object whose source and target are a node or an identifier.
/// A link between two nodes of a [ForceLink].
///
/// Use it as it is or as a base class, for example
/// `class Edge extends SimulationLink<Person>` with a weight field.
class SimulationLink<N extends SimulationNode> {
  /// Creates a link from [source] to [target].
  new(N source, N target) : _source = source, _target = target;

  new _unresolved();

  N? _source;
  N? _target;

  /// The position of the link in the link list of its force.
  int index = 0;

  /// The source node.
  ///
  /// The getter throws a [StateError] for a [SimulationLinkById] that no
  /// force resolved yet.
  N get source => _source ?? (throw StateError('unresolved link source'));
  set source(N node) => _source = node;

  /// The target node.
  ///
  /// The getter throws a [StateError] for a [SimulationLinkById] that no
  /// force resolved yet.
  N get target => _target ?? (throw StateError('unresolved link target'));
  set target(N node) => _target = node;
}

// DIVERGES(d3-force): adapt-force-typed-api, typed identifier fields in place
// of a source and a target that the force replaces with nodes.
/// A link whose ends are node identifiers of type `K`.
///
/// A [ForceLinkById] resolves [sourceId] and [targetId] to the nodes with
/// those identifiers when it initializes. As upstream, it resolves each end
/// once: an end that has a node keeps it.
class SimulationLinkById<N extends SimulationNode, K>(
  /// The identifier of the source node.
  final K sourceId,

  /// The identifier of the target node.
  final K targetId,
) extends SimulationLink<N> {
  /// Creates a link from the node [sourceId] to the node [targetId].
  this : super._unresolved();

  /// Whether both ends have a node.
  bool get isResolved => _source != null && _target != null;
}

/// Creates a [ForceLink] of [links] whose ends are nodes.
ForceLink<N, L> forceLink<
  N extends SimulationNode,
  L extends SimulationLink<N>
>([List<L>? links]) => ForceLink<N, L>(links);

/// Creates a [ForceLinkById] of [links] whose ends are the identifiers that
/// [id] gives to the nodes.
ForceLinkById<N, L, K>
forceLinkById<N extends SimulationNode, L extends SimulationLinkById<N, K>, K>(
  List<L> links, {
  required NodeId<N, K> id,
}) => ForceLinkById<N, L, K>(links, id: id);

// DIVERGES(d3-force): adapt-force-typed-api, a class with typed accessors in
// place of a JavaScript function with getter-setter properties.
/// The link force: it pushes the two ends of each link toward the link
/// distance, as a spring.
class ForceLink<N extends SimulationNode, L extends SimulationLink<N>>([
  List<L>? links,
]) implements Force<N> {
  /// Creates a link force of [links] (none by default).
  this {
    _strength = _defaultStrength;
  }

  List<L> _links = links ?? <L>[];
  late LinkAccessor<L> _strength;
  LinkAccessor<L> _distance = forceConstant<L>(30);
  Float64List _strengths = Float64List(0);
  Float64List _distances = Float64List(0);
  List<N>? _nodes;
  Int32List _count = Int32List(0);
  Float64List _bias = Float64List(0);
  ForceRandom _random = _noRandom;

  /// The number of iterations of each tick (1 by default).
  int iterations = 1;

  static double _noRandom() => 0.5;

  double _defaultStrength(L link, int index, List<L> links) =>
      1 /
      math.min(_count[link.source.index], _count[link.target.index]).toDouble();

  @override
  void call(double alpha) {
    final links = _links;
    final distances = _distances;
    final strengths = _strengths;
    final bias = _bias;
    final random = _random;
    for (var k = 0, n = links.length; k < iterations; ++k) {
      for (var i = 0; i < n; ++i) {
        final link = links[i];
        final source = link.source;
        final target = link.target;
        var x = target.x + target.vx - source.x - source.vx;
        if (x == 0 || x.isNaN) x = forceJiggle(random);
        var y = target.y + target.vy - source.y - source.vy;
        if (y == 0 || y.isNaN) y = forceJiggle(random);
        var l = math.sqrt(x * x + y * y);
        l = (l - distances[i]) / l * alpha * strengths[i];
        x *= l;
        y *= l;
        var b = bias[i];
        target
          ..vx -= x * b
          ..vy -= y * b;
        b = 1 - b;
        source
          ..vx += x * b
          ..vy += y * b;
      }
    }
  }

  void _resolve(L link, List<N> nodes) {}

  void _initialize() {
    final nodes = _nodes;
    if (nodes == null) return;

    final n = nodes.length;
    final links = _links;
    final m = links.length;
    _prepareResolve(nodes);

    final count = _count = Int32List(n);
    for (var i = 0; i < m; ++i) {
      final link = links[i]..index = i;
      _resolve(link, nodes);
      count[link.source.index] += 1;
      count[link.target.index] += 1;
    }

    final bias = _bias = Float64List(m);
    for (var i = 0; i < m; ++i) {
      final link = links[i];
      final s = count[link.source.index];
      bias[i] = s / (s + count[link.target.index]);
    }

    _strengths = Float64List(m);
    _initializeStrength();
    _distances = Float64List(m);
    _initializeDistance();
  }

  void _prepareResolve(List<N> nodes) {}

  void _initializeStrength() {
    if (_nodes == null) return;
    final links = _links;
    for (var i = 0, n = links.length; i < n; ++i) {
      _strengths[i] = _strength(links[i], i, links);
    }
  }

  void _initializeDistance() {
    if (_nodes == null) return;
    final links = _links;
    for (var i = 0, n = links.length; i < n; ++i) {
      _distances[i] = _distance(links[i], i, links);
    }
  }

  @override
  void initialize(List<N> nodes, ForceRandom random) {
    _nodes = nodes;
    _random = random;
    _initialize();
  }

  /// The links of the force.
  List<L> get links => _links;
  set links(List<L> value) {
    _links = value;
    _initialize();
  }

  /// The strength accessor.
  ///
  /// The default is `1 / min(count(source), count(target))`, where the count
  /// of a node is the number of its links.
  LinkAccessor<L> get strength => _strength;
  set strength(LinkAccessor<L> value) {
    _strength = value;
    _initializeStrength();
  }

  /// Sets a constant strength.
  void strengthConst(double value) => strength = forceConstant<L>(value);

  /// The distance accessor (30 by default).
  LinkAccessor<L> get distance => _distance;
  set distance(LinkAccessor<L> value) {
    _distance = value;
    _initializeDistance();
  }

  /// Sets a constant distance.
  void distanceConst(double value) => distance = forceConstant<L>(value);
}

// DIVERGES(d3-force): adapt-force-typed-api, typed identifiers that resolve
// into the node fields of a link, in place of JavaScript id replacement.
/// A [ForceLink] whose links name their ends by identifiers.
///
/// At each initialization, the force maps each node to `id(node, i, nodes)`.
/// It gives each unresolved end of a link the node of its identifier, and
/// throws a [StateError] `node not found: <id>` for an unknown identifier.
final class ForceLinkById<
  N extends SimulationNode,
  L extends SimulationLinkById<N, K>,
  K
>(
  List<L> super.links, {

  /// The identifier accessor of the nodes. A new accessor applies at the
  /// next initialization.
  required var NodeId<N, K> id,
}) extends ForceLink<N, L> {
  /// Creates a link force of [links] with the identifier accessor [id].
  this;

  Map<K, N> _nodeById = <K, N>{};

  @override
  void _prepareResolve(List<N> nodes) {
    _nodeById = <K, N>{
      for (var i = 0, n = nodes.length; i < n; ++i)
        id(nodes[i], i, nodes): nodes[i],
    };
  }

  @override
  void _resolve(L link, List<N> nodes) {
    if (link._source == null) link._source = _find(link.sourceId);
    if (link._target == null) link._target = _find(link.targetId);
  }

  N _find(K nodeId) {
    final node = _nodeById[nodeId];
    if (node == null) throw StateError('node not found: $nodeId');
    return node;
  }
}
