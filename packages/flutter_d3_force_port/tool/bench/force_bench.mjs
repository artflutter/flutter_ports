// Original code, not ported from d3-force: the benchmark of upstream.
// The cases of force_bench.dart on the pinned d3-force source. In Node.js,
// run it from the repo root:
//   node packages/flutter_d3_force_port/tool/bench/force_bench.mjs
// run_bench.dart also serves it to browsers with an import map.

import * as d3 from "d3-force";

function seeded(seed) {
  let s = seed >>> 0;
  return () => (s = (Math.imul(s, 1664525) + 1013904223) >>> 0) / 4294967296;
}

function make(name, n, ticks, seed, spread, forces) {
  const random = seeded(seed);
  const x0 = new Float64Array(n);
  const y0 = new Float64Array(n);
  const nodes = [];
  for (let i = 0; i < n; ++i) {
    x0[i] = (random() - 0.5) * spread;
    y0[i] = (random() - 0.5) * spread;
    nodes.push({x: x0[i], y: y0[i]});
  }
  const sim = d3.forceSimulation(nodes).stop();
  forces(sim, nodes);
  return {
    name,
    ticks,
    sim,
    reset() {
      for (let i = 0; i < n; ++i) {
        const d = nodes[i];
        (d.x = x0[i]), (d.y = y0[i]), (d.vx = 0), (d.vy = 0);
      }
      sim.alpha(1);
    },
    checksum() {
      let s = 0;
      for (const d of nodes) s += d.x + d.y;
      return s;
    },
  };
}

function links(nodes, extra, seed) {
  const random = seeded(seed);
  const n = nodes.length;
  const out = [];
  for (let i = 1; i < n; ++i) out.push({source: nodes[Math.floor(random() * i)], target: nodes[i]});
  for (let k = 0; k < extra; ++k) {
    const s = Math.floor(random() * n);
    let t = Math.floor(random() * n);
    if (t === s) t = (t + 1) % n;
    out.push({source: nodes[s], target: nodes[t]});
  }
  return out;
}

const cases = () => [
  make("tick.10k", 10000, 20, 1, 1000, () => {}),
  make("center.10k", 10000, 20, 2, 1000, (sim) => sim.force("center", d3.forceCenter())),
  make("xy.10k", 10000, 20, 3, 1000, (sim) => sim.force("x", d3.forceX()).force("y", d3.forceY())),
  make("radial.10k", 10000, 20, 4, 1000, (sim) => sim.force("radial", d3.forceRadial(200))),
  make("link.2k", 2000, 20, 5, 600, (sim, nodes) => sim.force("link", d3.forceLink(links(nodes, 1000, 6)))),
  make("manyBody.1k", 1000, 10, 7, 600, (sim) => sim.force("charge", d3.forceManyBody())),
  make("manyBody.5k", 5000, 5, 8, 1400, (sim) => sim.force("charge", d3.forceManyBody())),
  make("collide.1k", 1000, 10, 9, 300, (sim) => sim.force("collide", d3.forceCollide(5))),
  make("collide.5k", 5000, 5, 10, 700, (sim) => sim.force("collide", d3.forceCollide(5))),
  make("graph.2k", 2000, 10, 11, 800, (sim, nodes) =>
    sim
      .force("link", d3.forceLink(links(nodes, 1000, 12)))
      .force("charge", d3.forceManyBody())
      .force("center", d3.forceCenter())
      .force("collide", d3.forceCollide(3))),
];

let sink = 0;
for (const c of cases()) {
  for (let w = 0; w < 2; ++w) {
    c.reset();
    c.sim.tick(c.ticks);
    sink += c.checksum();
  }
  const samples = [];
  for (let batch = 0; batch < 9; ++batch) {
    c.reset();
    const start = performance.now();
    c.sim.tick(c.ticks);
    samples.push((performance.now() - start) / c.ticks);
  }
  samples.sort((a, b) => a - b);
  console.log(JSON.stringify({case: c.name, ms: samples[4], min: samples[0], max: samples[8], checksum: c.checksum(), sink: Number.isFinite(sink) ? 1 : 0}));
}
