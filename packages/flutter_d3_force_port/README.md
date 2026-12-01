# flutter_d3_force_port

A fully typed native Dart port of **d3-force 3.0.0**: force simulations with
velocity Verlet integration, the seven d3 forces and a Flutter repaint bridge.
No JavaScript runtime. The results equal upstream d3-force bit for bit: the
tests compare the x, y, vx and vy of each node after each tick with the pinned
sources in Node.js.

```dart
import 'package:flutter_d3_force_port/d3_force.dart' as d3;

final class Person(final String name, final int group) with d3.SimulationNode;

void main() {
  final people = [for (var i = 0; i < 12; ++i) Person('p$i', i % 3)];
  final links = [
    for (var i = 1; i < people.length; ++i)
      d3.SimulationLink(people[(i - 1) ~/ 2], people[i]),
  ];
  final simulation = d3.forceSimulation(people)
    ..force('link', d3.forceLink(links)..distanceConst(40))
    ..force('charge', d3.forceManyBody()..strengthConst(-60))
    ..force('center', d3.forceCenter())
    ..force('collide', d3.forceCollide(8))
    ..stop()
    ..tick(300);
  print(simulation.find(0, 0)?.name);
}
```

## The typed API

- A node is the mixin class `SimulationNode`: `int index`, `double x`, `y`,
  `vx`, `vy`, and `double? fx`, `fy` for a fixed node. Extend it or mix it
  into your own class. A new node has NaN positions: the simulation puts it on
  the phyllotaxis spiral, as upstream.
- A force implements `Force<N>`: `call(double alpha)` and
  `initialize(List<N> nodes, ForceRandom random)`. The seven forces are
  `ForceCenter`, `ForceCollide`, `ForceLink`, `ForceManyBody`, `ForceRadial`,
  `ForceX` and `ForceY`, with the factories `forceCenter`, `forceCollide`,
  `forceLink`, `forceLinkById`, `forceManyBody`, `forceRadial`, `forceX` and
  `forceY`.
- An option that upstream takes as a number or a function is a typed accessor
  `(item, index, items) => double`, with a `...Const` setter for a constant:
  `manyBody.strength = (p, _, _) => p.group == 0 ? -80 : -20` or
  `manyBody.strengthConst(-30)`.
- `ForceSimulation<N>` has `tick([iterations])`, `restart()`, `stop()`, the
  fields `alpha`, `alphaMin`, `alphaDecay` and `alphaTarget`, the properties
  `nodes`, `velocityDecay` and `randomSource`, `force(name, force)` (null
  removes it), `forceGet(name)`, `find(x, y, [radius])`, and
  `on('tick' | 'end', listener)` with `onGet` and `onRemove`. Reheat a
  simulation with `simulation..alpha = 1..restart()`.
- A link is `SimulationLink<N>(source, target)`. A link by identifier is
  `SimulationLinkById<N, K>(sourceId, targetId)`: `forceLinkById(links, id:
  (node, i, nodes) => node.name)` gives each end its node, once, and throws
  `node not found: <id>` for an unknown identifier. `forceNodeIndex` is the
  upstream default identifier, the node index.
- `forceLcg()` is the seeded generator of upstream: a new simulation gives the
  same layout on each platform.

## Flutter

`package:flutter_d3_force_port/d3_force.dart` imports no Flutter library. The
library `flutter_d3_force_port.dart` adds `ForceSimulationNotifier`, a
`ChangeNotifier` of the tick and end events. Give it to
`CustomPainter(repaint: notifier)` to repaint at each tick with no widget
rebuild. The simulation ticks on a d3-timer timer: install
`FlutterTimerClock(vsync)` of `flutter_d3_timer_port` with `setTimerClock`, so
that the ticks follow the frames of the screen. Stop the simulation and
restore the previous clock when the page goes away.

## Performance

The many-body force and the collide force build a flat Barnes-Hut quadtree in
typed arrays at each tick. It repeats the insertion and visit order of
d3-quadtree, so each sum has the upstream order, and a tick allocates no
object, closure or list. The other forces keep the upstream loops with their
options in typed lists.

Milliseconds per tick (median of nine batches, one run of each cell),
2026-12-01. The baseline is the first port, on `flutter_d3_quadtree_port`
trees. Upstream is d3-force 3.0.0 in the same JavaScript engine.

| Target | `graph.2k` baseline | `graph.2k` optimized | `graph.2k` upstream | `manyBody.5k` optimized | `manyBody.5k` upstream |
|---|---:|---:|---:|---:|---:|
| macOS release | 11.16 | 3.15 | – | 5.36 | – |
| iOS release | 9.07 | 2.44 | – | 4.12 | – |
| Android release | 20.92 | 4.06 | – | 7.17 | – |
| Chrome JS | 10.84 | 2.55 | 6.10 | 4.62 | 11.64 |
| Chrome Wasm | 12.02 | 2.77 | 6.10 | 4.76 | 11.64 |
| Firefox JS | 26.30 | 3.30 | 7.60 | 6.20 | 12.60 |
| Firefox Wasm | 17.40 | 3.70 | 7.60 | 6.00 | 12.60 |
| Safari JS | 8.30 | 2.10 | 6.50 | 3.60 | 10.00 |
| Safari Wasm | 14.10 | 3.20 | 6.50 | 5.00 | 10.00 |
| Android Chrome JS | 18.66 | 5.88 | 13.35 | 11.10 | 24.90 |
| Android Chrome Wasm | 24.36 | 4.10 | 13.35 | 6.40 | 24.90 |
| Android Firefox JS | 24.20 | 4.90 | 15.00 | 8.80 | 24.40 |
| Android Firefox Wasm | 30.80 | 5.70 | 15.00 | 9.00 | 24.40 |

`graph.2k` is link, many-body, center and collide on 2,000 nodes;
`manyBody.5k` is the many-body force on 5,000 nodes. The Force tab of the D3
demo (120 nodes) draws each frame with a build p95 of 1.06 ms on macOS and
5.81 ms on a Pixel 8a: 0 of 642 and 1 of 661 frames take more than 8.3 ms.

The full figures, the method and each target are in
[doc/performance.md](https://github.com/artflutter/flutter_ports/blob/main/packages/flutter_d3_force_port/doc/performance.md).

## Differences from upstream

The typed classes replace the JavaScript objects, and the flat quadtree
replaces the quad objects of d3-quadtree. On the Dart VM, `cos` and `sin` of a
start position on the spiral can differ from V8 in the last bit.
[doc/differences.md](https://github.com/artflutter/flutter_ports/blob/main/packages/flutter_d3_force_port/doc/differences.md)
lists each difference.

## License

ISC, the license of d3-force. Copyright 2010-2021 Mike Bostock.
