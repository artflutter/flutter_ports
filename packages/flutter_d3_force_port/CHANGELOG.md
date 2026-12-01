# 0.1.0

- Port d3-force 3.0.0 with a fully typed API: `SimulationNode`, `Force<N>`,
  `ForceSimulation<N>`, typed links by node or by identifier, and the seven
  forces center, collide, link, many-body, radial, x and y.
- The many-body and collide forces build a flat Barnes-Hut quadtree in typed
  arrays, with the upstream insertion and visit order: the results equal
  upstream bit for bit, and a tick allocates nothing.
- Add `ForceSimulationNotifier`, a repaint notifier of the simulation events
  for Flutter painters.
