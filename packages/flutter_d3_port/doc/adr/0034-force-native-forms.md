# D3 ADR 0034: Native forms of d3-force

- Status: accepted (2026-12-01): the VM, Chrome JS and Wasm tests pass.
- Date: 2026-12-01
- Related: [D3 ADR 0007](0007-native-dart-forms.md), [D3 ADR 0008](0008-module-packages.md), [D3 ADR 0009](0009-native-spec-harness.md), [D3 ADR 0019](0019-quadtree-native-forms.md), [D3 ADR 0029](0029-dispatch-native-forms.md), [D3 ADR 0030](0030-timer-native-forms.md)

## Context

d3-force 3.0.0 simulates nodes with velocity Verlet integration. Its nodes and
links are JavaScript objects. A link names its ends by node objects or by
identifiers, and the link force replaces each identifier with its node. A force
is a function with getter-setter properties. The many-body force and the
collide force add the properties `value`, `x`, `y` and `r` to the quad objects
of d3-quadtree. The simulation ticks on a d3-timer timer and sends its events
through d3-dispatch. The package of this port is `flutter_d3_force_port`
(D3 ADR 0008). D3 ADRs 0031, 0032, 0033 and 0035 are occupied by d3-ease,
d3-axis, d3-polygon and d3-zoom.

## Decision

1. The public API is statically typed, with no `dynamic`, no `Object?` in place
   of a generic and no JavaScript runtime. A node is the mixin class
   `SimulationNode` with `int index`, `double x`, `y`, `vx`, `vy` and
   `double? fx`, `fy`. A new node has NaN positions and velocities, as an
   upstream object with no such properties. An app extends it or mixes it in.
2. A force implements `Force<N extends SimulationNode>`: `call(double alpha)`
   and `initialize(List<N> nodes, ForceRandom random)`. The seven forces are
   `ForceCenter<N>`, `ForceCollide<N>`, `ForceLink<N, L>`, `ForceManyBody<N>`,
   `ForceRadial<N>`, `ForceX<N>` and `ForceY<N>`, with the upstream factories
   `forceCenter`, `forceCollide`, `forceLink`, `forceLinkById`,
   `forceManyBody`, `forceRadial`, `forceX` and `forceY`. A plain option is a
   field. An option that upstream takes as a number or a function is a typed
   accessor `NodeAccessor<N>` or `LinkAccessor<L>` of `(item, index, items)`,
   with a `...Const(double)` setter for a constant, as in the d3-shape port. A
   new accessor initializes the force again, as upstream.
3. `ForceSimulation<N>` keeps the upstream members: `tick([int iterations])`,
   `restart`, `stop`, `nodes`, `alpha`, `alphaMin`, `alphaDecay`,
   `alphaTarget`, `velocityDecay`, `randomSource`, `force(name, force)`,
   `find(x, y, [radius])` and `on(typenames, [listener])`. The getters of
   `force(name)` and `on(typenames)` are `forceGet` and `onGet`, as the
   dispatch port has `onGet`. A null force removes the force. The methods
   return the simulation for chained calls. `velocityDecay` keeps
   `1 - value`, as upstream. The events are a `Dispatch<ForceSimulation<N>>`
   of the dispatch port, and the timer is a `D3Timer` of the timer port: a test
   installs a fake `TimerClock`, and an app installs `FlutterTimerClock`.
4. A link is `SimulationLink<N>` with `N source`, `N target` and `int index`.
   A link by identifier is `SimulationLinkById<N, K>` with `K sourceId` and
   `K targetId`. `ForceLinkById<N, L, K>` maps each node to its identifier with
   a `NodeId<N, K>` at each initialization and gives each unresolved end its
   node. As upstream, an end that has a node keeps it, and an unknown
   identifier throws `node not found: <id>` (a `StateError`).
   `forceNodeIndex` is the upstream default identifier, the node index.
5. The many-body force and the collide force share a private flat quadtree in
   typed arrays (`force_tree.dart`; `collide.dart` and `manyBody.dart` are its
   parts). Its build repeats `quadtree(nodes, x, y)` of d3-quadtree 3.0.1: the
   extent of `addAll`, the integer cover, and the insertion of each node in
   order, with the coincident chains newest first. An internal node has an id
   that is larger than the id of its parent. Thus a loop from the last id is
   the post-order of `visitAfter`, for the Barnes-Hut accumulation of the
   strength and the centroid, and for the largest radius. A visit pops the
   quadrants in the upstream order from a typed stack. Each sum thus has the
   upstream order, and each result is the upstream double. A tick allocates no
   object, closure or list: the arrays grow only when the node count or the
   tree depth grows. The package depends on `flutter_d3_quadtree_port`: the
   frozen first port, which the twin tests and the benchmark compare, builds
   its trees with it.
6. The other forces keep the upstream loops on the node objects, with the
   options in `Float64List` arrays and the hot values in locals. The tick
   reads the forces from a list in the order of the map, with no iterator.
7. `forceLcg` is the upstream seeded generator: `(1664525 * s + 1013904223) %
   2^32 / 2^32` from the seed 1. The product stays below 2^53, so each target
   gives the same sequence. `forceJiggle` and the start positions on the
   phyllotaxis spiral are the upstream forms. `cos` and `sin` are `dart:math`
   (D3 ADR 0007): on the VM, the last bit of a start position can differ
   from V8.
8. The pure library `d3_force.dart` imports no Flutter library. The Flutter
   library `flutter_d3_force_port.dart` adds `ForceSimulationNotifier`, a
   `ChangeNotifier` of the tick and end events for `CustomPainter(repaint:)`.

## Tests and measurements

The five upstream spec files keep their 16 cases. A Node.js generator runs 19
cases of all seven forces on the pinned sources and writes alpha, x, y, vx and
vy of each node after each tick. The port gives each value exactly, except two
cases with a phyllotaxis start, which compare within 1e-9. Other tests cover
the queries of `find`, the run of the timer to its end event with a fake
clock, the typed API and the notifier. Twin tests compare the optimized forms
with the frozen first port, bit for bit, also with coincident chains, a deep
tree, fixed nodes and a NaN position. The figures of each target are in
`flutter_d3_force_port/doc/performance.md`.
